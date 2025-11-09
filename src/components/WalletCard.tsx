import { Wallet as WalletIcon, RefreshCw } from 'lucide-react';
import { useWallet } from '../hooks/useWallet';
import { useLanguage } from '../contexts/LanguageContext';

export const WalletCard = () => {
  const { wallet, loading, refreshWallet } = useWallet();
  const { t } = useLanguage();

  const formatCurrency = (amount: number, currency: string) => {
    return new Intl.NumberFormat('fr-FR', {
      style: 'decimal',
      minimumFractionDigits: 2,
      maximumFractionDigits: 2,
    }).format(amount) + ' ' + currency;
  };

  return (
    <div className="bg-gradient-to-br from-emerald-500 to-teal-600 dark:from-emerald-700 dark:to-teal-800 rounded-2xl p-6 text-white shadow-xl">
      <div className="flex items-center justify-between mb-4">
        <div className="flex items-center gap-2">
          <WalletIcon size={24} />
          <h2 className="text-lg font-semibold">{t('balance')}</h2>
        </div>
        <button
          onClick={refreshWallet}
          disabled={loading}
          className="p-2 hover:bg-white/10 rounded-lg transition disabled:opacity-50"
        >
          <RefreshCw size={20} className={loading ? 'animate-spin' : ''} />
        </button>
      </div>

      {loading && !wallet ? (
        <div className="animate-pulse">
          <div className="h-10 bg-white/20 rounded w-1/2 mb-2"></div>
          <div className="h-4 bg-white/10 rounded w-1/3"></div>
        </div>
      ) : (
        <>
          <div className="text-4xl font-bold mb-1">
            {wallet ? formatCurrency(wallet.balance, wallet.currency) : '0.00 XAF'}
          </div>
          <div className="text-emerald-100 text-sm">
            {wallet?.status === 'active' ? '✓ Active' : wallet?.status}
          </div>
        </>
      )}
    </div>
  );
};
