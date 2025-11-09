import { useState } from 'react';
import { Header } from './Header';
import { WalletCard } from './WalletCard';
import { QuickActions } from './QuickActions';
import { TransactionList } from './TransactionList';
import { SendMoneyModal } from './SendMoneyModal';
import { ReceiveMoneyModal } from './ReceiveMoneyModal';
import { DepositModal } from './DepositModal';
import { AgentsModal } from './AgentsModal';
import { useLanguage } from '../contexts/LanguageContext';

export const Dashboard = () => {
  const { t } = useLanguage();
  const [currentAction, setCurrentAction] = useState<'send' | 'receive' | 'deposit' | 'agents' | null>(null);

  const handleAction = (action: 'send' | 'receive' | 'deposit' | 'agents') => {
    setCurrentAction(action);
  };

  const closeModal = () => {
    setCurrentAction(null);
  };

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900">
      <Header />

      <main className="max-w-7xl mx-auto px-4 py-6 space-y-6">
        <WalletCard />

        <QuickActions onAction={handleAction} />

        <div className="bg-white dark:bg-gray-800 rounded-2xl p-6 shadow-lg">
          <div className="flex items-center justify-between mb-4">
            <h2 className="text-xl font-bold text-gray-900 dark:text-white">
              {t('recentTransactions')}
            </h2>
            <button className="text-emerald-600 dark:text-emerald-400 hover:underline text-sm font-medium">
              {t('viewAll')}
            </button>
          </div>
          <TransactionList limit={10} />
        </div>
      </main>

      {/* Modals */}
      {currentAction === 'send' && (
        <SendMoneyModal onClose={closeModal} />
      )}
      {currentAction === 'receive' && (
        <ReceiveMoneyModal onClose={closeModal} />
      )}
      {currentAction === 'deposit' && (
        <DepositModal onClose={closeModal} />
      )}
      {currentAction === 'agents' && (
        <AgentsModal onClose={closeModal} />
      )}
    </div>
  );
};
