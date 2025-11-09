import { useState, useEffect } from 'react';
import { X, QrCode, Copy, Check } from 'lucide-react';
import { useAuth } from '../contexts/AuthContext';
import { useLanguage } from '../contexts/LanguageContext';
import { supabase } from '../lib/supabase';

interface ReceiveMoneyModalProps {
  onClose: () => void;
}

export const ReceiveMoneyModal = ({ onClose }: ReceiveMoneyModalProps) => {
  const { t } = useLanguage();
  const { user, profile } = useAuth();
  const [copied, setCopied] = useState(false);
  const [qrCode, setQrCode] = useState<string | null>(null);

  const generateQRCode = async () => {
    if (!user || !profile) return;

    try {
      // Créer un lien de paiement unique
      const paymentLink = `mfalanga://receive/${user.id}?phone=${profile.phone_number}`;
      
      // Générer le QR code (nécessite une librairie QR code)
      // Pour l'instant, on utilise un service en ligne
      const qrUrl = `https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=${encodeURIComponent(paymentLink)}`;
      setQrCode(qrUrl);
    } catch (error) {
      console.error('Error generating QR code:', error);
    }
  };

  // Générer un QR code pour recevoir de l'argent
  useEffect(() => {
    if (user && profile) {
      generateQRCode();
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [user, profile]);

  const copyToClipboard = async (text: string) => {
    try {
      await navigator.clipboard.writeText(text);
      setCopied(true);
      setTimeout(() => setCopied(false), 2000);
    } catch (error) {
      console.error('Error copying to clipboard:', error);
    }
  };

  return (
    <div className="fixed inset-0 bg-black/50 flex items-center justify-center p-4 z-50">
      <div className="bg-white dark:bg-gray-800 rounded-2xl p-6 max-w-md w-full shadow-xl">
        <div className="flex items-center justify-between mb-6">
          <h2 className="text-2xl font-bold text-gray-900 dark:text-white">
            {t('receive')} {t('amount')}
          </h2>
          <button
            onClick={onClose}
            className="p-2 hover:bg-gray-100 dark:hover:bg-gray-700 rounded-lg transition"
          >
            <X size={24} className="text-gray-500" />
          </button>
        </div>

        <div className="space-y-6">
          {/* Numéro de téléphone */}
          <div>
            <label className="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
              {t('phone')}
            </label>
            <div className="flex items-center gap-2">
              <input
                type="text"
                value={profile?.phone_number || ''}
                readOnly
                className="flex-1 px-4 py-3 rounded-lg border border-gray-300 dark:border-gray-600 bg-gray-50 dark:bg-gray-700 text-gray-900 dark:text-white"
              />
              <button
                onClick={() => copyToClipboard(profile?.phone_number || '')}
                className="p-3 bg-emerald-500 hover:bg-emerald-600 text-white rounded-lg transition"
              >
                {copied ? <Check size={20} /> : <Copy size={20} />}
              </button>
            </div>
          </div>

          {/* QR Code */}
          <div className="flex flex-col items-center gap-4">
            {qrCode ? (
              <div className="p-4 bg-white dark:bg-gray-700 rounded-lg border-2 border-gray-200 dark:border-gray-600">
                <img src={qrCode} alt="QR Code" className="w-48 h-48" />
                <p className="text-xs text-center text-gray-600 dark:text-gray-400 mt-2">
                  {t('scanToReceive')}
                </p>
              </div>
            ) : (
              <button
                onClick={generateQRCode}
                className="flex items-center gap-2 px-4 py-2 bg-purple-500 hover:bg-purple-600 text-white rounded-lg transition"
              >
                <QrCode size={20} />
                {t('generateQRCode')}
              </button>
            )}
          </div>

          {/* Instructions */}
          <div className="bg-blue-50 dark:bg-blue-900/20 p-4 rounded-lg">
            <p className="text-sm text-blue-800 dark:text-blue-200">
              {t('receiveInstructions')}
            </p>
          </div>

          {/* Bouton de fermeture */}
          <button
            onClick={onClose}
            className="w-full px-4 py-3 bg-gray-200 dark:bg-gray-700 hover:bg-gray-300 dark:hover:bg-gray-600 text-gray-900 dark:text-white rounded-lg transition font-medium"
          >
            {t('close')}
          </button>
        </div>
      </div>
    </div>
  );
};

