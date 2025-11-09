import { ArrowUpRight, ArrowDownLeft, Clock } from 'lucide-react';
import { useTransactions } from '../hooks/useTransactions';
import { useLanguage } from '../contexts/LanguageContext';
import { useAuth } from '../contexts/AuthContext';

export const TransactionList = ({ limit }: { limit?: number }) => {
  const { transactions, loading } = useTransactions(limit);
  const { t } = useLanguage();
  const { user } = useAuth();

  const formatDate = (dateString: string) => {
    const date = new Date(dateString);
    return new Intl.DateTimeFormat('fr-FR', {
      day: '2-digit',
      month: 'short',
      hour: '2-digit',
      minute: '2-digit',
    }).format(date);
  };

  const formatAmount = (amount: number, currency: string) => {
    return new Intl.NumberFormat('fr-FR', {
      style: 'decimal',
      minimumFractionDigits: 2,
    }).format(amount) + ' ' + currency;
  };

  const getTransactionIcon = (type: string, senderId?: string) => {
    if (!user) return Clock;
    if (senderId === user.id) return ArrowUpRight;
    return ArrowDownLeft;
  };

  const getTransactionColor = (type: string, senderId?: string) => {
    if (!user) return 'text-gray-500';
    if (senderId === user.id) return 'text-red-500';
    return 'text-green-500';
  };

  const getStatusColor = (status: string) => {
    switch (status) {
      case 'completed':
        return 'bg-green-100 text-green-700 dark:bg-green-900/30 dark:text-green-400';
      case 'pending':
        return 'bg-yellow-100 text-yellow-700 dark:bg-yellow-900/30 dark:text-yellow-400';
      case 'failed':
        return 'bg-red-100 text-red-700 dark:bg-red-900/30 dark:text-red-400';
      default:
        return 'bg-gray-100 text-gray-700 dark:bg-gray-900/30 dark:text-gray-400';
    }
  };

  if (loading) {
    return (
      <div className="space-y-4">
        {[...Array(limit || 5)].map((_, i) => (
          <div
            key={i}
            className="bg-white dark:bg-gray-800 p-4 rounded-xl animate-pulse"
          >
            <div className="flex items-center gap-4">
              <div className="w-10 h-10 bg-gray-200 dark:bg-gray-700 rounded-full"></div>
              <div className="flex-1">
                <div className="h-4 bg-gray-200 dark:bg-gray-700 rounded w-1/2 mb-2"></div>
                <div className="h-3 bg-gray-200 dark:bg-gray-700 rounded w-1/3"></div>
              </div>
              <div className="h-4 bg-gray-200 dark:bg-gray-700 rounded w-20"></div>
            </div>
          </div>
        ))}
      </div>
    );
  }

  if (transactions.length === 0) {
    return (
      <div className="text-center py-12 bg-white dark:bg-gray-800 rounded-xl">
        <Clock size={48} className="mx-auto text-gray-400 mb-3" />
        <p className="text-gray-600 dark:text-gray-400">
          Aucune transaction
        </p>
      </div>
    );
  }

  return (
    <div className="space-y-3">
      {transactions.map((transaction) => {
        const Icon = getTransactionIcon(transaction.type, transaction.sender_id);
        const colorClass = getTransactionColor(transaction.type, transaction.sender_id);
        const isOutgoing = transaction.sender_id === user?.id;

        return (
          <div
            key={transaction.id}
            className="bg-white dark:bg-gray-800 p-4 rounded-xl shadow-sm hover:shadow-md transition"
          >
            <div className="flex items-center gap-4">
              <div className={`p-2 rounded-full ${colorClass} bg-opacity-10`}>
                <Icon size={20} className={colorClass} />
              </div>

              <div className="flex-1 min-w-0">
                <div className="flex items-center gap-2 mb-1">
                  <p className="font-medium text-gray-900 dark:text-white truncate">
                    {transaction.description || t(transaction.type)}
                  </p>
                  <span
                    className={`text-xs px-2 py-1 rounded-full ${getStatusColor(
                      transaction.status
                    )}`}
                  >
                    {t(transaction.status)}
                  </span>
                </div>
                <p className="text-sm text-gray-500 dark:text-gray-400">
                  {formatDate(transaction.created_at)}
                </p>
              </div>

              <div className="text-right">
                <p
                  className={`font-semibold ${
                    isOutgoing ? 'text-red-600 dark:text-red-400' : 'text-green-600 dark:text-green-400'
                  }`}
                >
                  {isOutgoing ? '-' : '+'}
                  {formatAmount(transaction.amount, transaction.currency)}
                </p>
                {transaction.commission > 0 && (
                  <p className="text-xs text-gray-500 dark:text-gray-400">
                    Frais: {formatAmount(transaction.commission, transaction.currency)}
                  </p>
                )}
              </div>
            </div>
          </div>
        );
      })}
    </div>
  );
};
