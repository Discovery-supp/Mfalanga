import { useState, useEffect } from 'react';
import { X, CreditCard, Smartphone, AlertCircle } from 'lucide-react';
import { useAuth } from '../contexts/AuthContext';
import { useLanguage } from '../contexts/LanguageContext';
import { supabase } from '../lib/supabase';
import { getErrorMessage, logError } from '../utils/errorHandler';
import { checkDatabaseStatus, getDatabaseSetupInstructions } from '../utils/checkDatabase';
import { PAYMENT_METHODS, getPaymentMethodsByCountry } from '../constants/operators';

interface DepositModalProps {
  onClose: () => void;
}

export const DepositModal = ({ onClose }: DepositModalProps) => {
  const { t } = useLanguage();
  const { user, profile } = useAuth();
  const [amount, setAmount] = useState('');
  const [paymentMethod, setPaymentMethod] = useState('');
  const [phoneNumber, setPhoneNumber] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState(false);
  const [dbChecked, setDbChecked] = useState(false);
  const [dbStatus, setDbStatus] = useState<string | null>(null);
  
  // Obtenir les méthodes de paiement selon le pays de l'utilisateur
  const getUserCountry = () => {
    if (!profile?.country_code) return 'RDC'; // Par défaut
    const countryMap: Record<string, string> = {
      'CD': 'RDC',
      'CG': 'Congo-Brazzaville',
      'AO': 'Angola',
    };
    return countryMap[profile.country_code] || 'RDC';
  };
  
  const userCountry = getUserCountry();
  const paymentMethods = getPaymentMethodsByCountry(userCountry);

  // Vérifier l'état de la base de données au chargement
  useEffect(() => {
    const checkDb = async () => {
      try {
        const status = await checkDatabaseStatus();
        if (!status.tablesExist) {
          const instructions = getDatabaseSetupInstructions(status.missingTables);
          setDbStatus(instructions);
        } else {
          setDbStatus(null);
        }
      } catch (err) {
        console.error('Error checking database:', err);
      } finally {
        setDbChecked(true);
      }
    };

    checkDb();
  }, []);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!user) return;

    setError('');
    setLoading(true);

    try {
      const amountNum = parseFloat(amount);
      if (isNaN(amountNum) || amountNum <= 0) {
        throw new Error('Montant invalide');
      }

      if (amountNum < 100) {
        throw new Error('Le montant minimum est de 100 XAF');
      }

      if (!paymentMethod) {
        throw new Error('Veuillez sélectionner une méthode de paiement');
      }

      const fee = amountNum * 0.015; // 1.5% de commission
      const totalAmount = amountNum + fee;

      // Vérifier d'abord que la table existe et que l'utilisateur a les permissions
      // Créer une transaction de dépôt
      const transactionData: any = {
        receiver_id: user.id,
        amount: amountNum,
        currency: 'XAF',
        type: 'deposit',
        status: 'pending',
        transaction_ref: `DEP-${Date.now()}-${Math.random().toString(36).substr(2, 9).toUpperCase()}`,
        fee: fee,
        total_amount: totalAmount,
        description: `Rechargement via ${paymentMethods.find(m => m.id === paymentMethod)?.name}`,
      };

      // Ajouter les champs optionnels seulement s'ils existent dans la table
      if (paymentMethod) {
        transactionData.operator = paymentMethod;
      }

      // Commission peut être 0 ou null selon la structure de la table
      transactionData.commission = 0;

      // Metadata si supporté
      if (phoneNumber) {
        transactionData.metadata = {
          phone_number: phoneNumber,
        };
      }

      const { data: transaction, error: txError } = await supabase
        .from('transactions')
        .insert(transactionData)
        .select()
        .single();

      if (txError) {
        // Détecter spécifiquement l'erreur "table does not exist"
        if (txError.code === '42P01' || 
            txError.message?.includes('does not exist') || 
            txError.message?.includes('schema cache') ||
            txError.message?.includes('Could not find the table')) {
          throw new Error(
            'La table "transactions" n\'existe pas dans la base de données.\n\n' +
            'SOLUTION : Exécutez les migrations SQL dans Supabase Dashboard.\n\n' +
            '1. Ouvrez Supabase Dashboard → SQL Editor\n' +
            '2. Exécutez les migrations dans l\'ordre :\n' +
            '   - 20250116000000_create_complete_schema.sql\n' +
            '   - 20250116000001_create_functions_and_views.sql\n' +
            '   - 20250116000002_fix_transactions_rls_policies.sql\n\n' +
            'Consultez GUIDE_MIGRATIONS_SUPABASE.md pour les instructions détaillées.'
          );
        }
        throw txError;
      }

      // Ici, vous devrez intégrer avec le service de paiement (CinetPay, etc.)
      // Pour l'instant, on marque la transaction comme completed après création
      // Dans une vraie implémentation, vous redirigeriez vers la page de paiement
      // ou initieriez le processus de paiement avec le provider sélectionné
      
      // Simuler un délai avant le succès (dans la vraie app, ce serait après confirmation du paiement)
      setTimeout(() => {
        setSuccess(true);
      }, 1000);
      
    } catch (err: any) {
      const errorMessage = logError(err, 'Deposit');
      setError(errorMessage);
    } finally {
      setLoading(false);
    }
  };

  if (success) {
    return (
      <div className="fixed inset-0 bg-black/50 flex items-center justify-center p-4 z-50">
        <div className="bg-white dark:bg-gray-800 rounded-2xl p-6 max-w-md w-full shadow-xl">
          <div className="text-center">
            <div className="w-16 h-16 bg-green-100 dark:bg-green-900 rounded-full flex items-center justify-center mx-auto mb-4">
              <Check size={32} className="text-green-600 dark:text-green-400" />
            </div>
            <h2 className="text-2xl font-bold text-gray-900 dark:text-white mb-2">
              {t('success')}
            </h2>
            <p className="text-gray-600 dark:text-gray-400 mb-6">
              {t('depositSuccess')}
            </p>
            <button
              onClick={onClose}
              className="w-full px-4 py-3 bg-emerald-500 hover:bg-emerald-600 text-white rounded-lg transition font-medium"
            >
              {t('close')}
            </button>
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className="fixed inset-0 bg-black/50 flex items-center justify-center p-4 z-50">
      <div className="bg-white dark:bg-gray-800 rounded-2xl p-6 max-w-md w-full shadow-xl max-h-[90vh] overflow-y-auto">
        <div className="flex items-center justify-between mb-6">
          <h2 className="text-2xl font-bold text-gray-900 dark:text-white">
            {t('deposit')}
          </h2>
          <button
            onClick={onClose}
            className="p-2 hover:bg-gray-100 dark:hover:bg-gray-700 rounded-lg transition"
          >
            <X size={24} className="text-gray-500" />
          </button>
        </div>

        {/* Avertissement si la base de données n'est pas configurée */}
        {dbChecked && dbStatus && (
          <div className="mb-6 p-4 bg-yellow-50 dark:bg-yellow-900/20 border border-yellow-200 dark:border-yellow-800 rounded-lg">
            <div className="flex items-start gap-3">
              <AlertCircle className="text-yellow-600 dark:text-yellow-400 mt-0.5" size={20} />
              <div className="flex-1">
                <h3 className="text-sm font-medium text-yellow-800 dark:text-yellow-200 mb-2">
                  Configuration de la base de données requise
                </h3>
                <p className="text-xs text-yellow-700 dark:text-yellow-300 whitespace-pre-line">
                  {dbStatus}
                </p>
              </div>
            </div>
          </div>
        )}

        <form onSubmit={handleSubmit} className="space-y-4">
          {/* Montant */}
          <div>
            <label className="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
              {t('amount')} (XAF)
            </label>
            <input
              type="number"
              value={amount}
              onChange={(e) => setAmount(e.target.value)}
              required
              min="100"
              step="100"
              placeholder="1000"
              className="w-full px-4 py-3 rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 text-gray-900 dark:text-white focus:ring-2 focus:ring-emerald-500 focus:border-transparent transition"
            />
            {amount && parseFloat(amount) > 0 && (
              <p className="text-xs text-gray-500 dark:text-gray-400 mt-1">
                Frais: {(parseFloat(amount) * 0.015).toFixed(2)} XAF
              </p>
            )}
          </div>

          {/* Méthode de paiement */}
          <div>
            <label className="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
              {t('paymentMethod')}
            </label>
            <div className="grid grid-cols-2 gap-2">
              {paymentMethods.map((method) => (
                <button
                  key={method.id}
                  type="button"
                  onClick={() => setPaymentMethod(method.id)}
                  className={`p-3 rounded-lg border-2 transition ${
                    paymentMethod === method.id
                      ? 'border-emerald-500 bg-emerald-50 dark:bg-emerald-900/20'
                      : 'border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 hover:border-emerald-300'
                  }`}
                >
                  <div className="flex flex-col items-center gap-1">
                    <span className="text-2xl">{method.icon}</span>
                    <span className="text-xs font-medium text-gray-700 dark:text-gray-300">
                      {method.name}
                    </span>
                  </div>
                </button>
              ))}
            </div>
          </div>

          {/* Numéro de téléphone (pour Mobile Money) */}
          {paymentMethod && !['cinetpay'].includes(paymentMethod) && (
            <div>
              <label className="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                {t('phone')}
              </label>
              <input
                type="tel"
                value={phoneNumber}
                onChange={(e) => setPhoneNumber(e.target.value)}
                required
                placeholder="+243 900 000 000"
                className="w-full px-4 py-3 rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 text-gray-900 dark:text-white focus:ring-2 focus:ring-emerald-500 focus:border-transparent transition"
              />
            </div>
          )}

          {error && (
            <div className="p-4 bg-red-50 dark:bg-red-900/20 border border-red-200 dark:border-red-800 rounded-lg">
              <p className="text-sm font-medium text-red-800 dark:text-red-200 mb-2">
                {error}
              </p>
              {(error.includes('migration') || error.includes('RLS') || error.includes('politique')) && (
                <div className="text-xs text-red-600 dark:text-red-300 mt-2 space-y-1">
                  <p>Solutions possibles :</p>
                  <ul className="list-disc list-inside space-y-1 ml-2">
                    <li>Exécutez les migrations SQL dans Supabase Dashboard</li>
                    <li>Vérifiez les politiques RLS dans Supabase</li>
                    <li>Consultez DEBUG_DEPOSIT_ERROR.md pour plus d'aide</li>
                  </ul>
                </div>
              )}
            </div>
          )}

          {/* Boutons */}
          <div className="flex gap-3">
            <button
              type="button"
              onClick={onClose}
              className="flex-1 px-4 py-3 bg-gray-200 dark:bg-gray-700 hover:bg-gray-300 dark:hover:bg-gray-600 text-gray-900 dark:text-white rounded-lg transition font-medium"
            >
              {t('cancel')}
            </button>
            <button
              type="submit"
              disabled={loading || (dbChecked && !!dbStatus)}
              className="flex-1 px-4 py-3 bg-emerald-500 hover:bg-emerald-600 disabled:opacity-50 disabled:cursor-not-allowed text-white rounded-lg transition font-medium"
              title={dbStatus ? 'Veuillez d\'abord configurer la base de données' : ''}
            >
              {loading ? t('loading') : t('confirm')}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};

function Check({ size, className }: { size: number; className?: string }) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      className={className}
    >
      <polyline points="20 6 9 17 4 12"></polyline>
    </svg>
  );
}

