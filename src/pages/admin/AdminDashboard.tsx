import { useState, useEffect } from 'react';
import { useAdmin } from '../../contexts/AdminContext';
import { supabase } from '../../lib/supabase';
import { 
  TrendingUp, 
  Users, 
  DollarSign, 
  Activity,
  ArrowUpRight,
  ArrowDownRight,
  AlertCircle,
  CheckCircle
} from 'lucide-react';

interface Statistics {
  totalUsers: number;
  verifiedUsers: number;
  totalTransactions: number;
  completedTransactions: number;
  pendingTransactions: number;
  totalCommissions: number;
  totalVolume: number;
  activeAgents: number;
  pendingKYC: number;
}

export const AdminDashboard = () => {
  const { adminUser, isAdmin } = useAdmin();
  const [stats, setStats] = useState<Statistics>({
    totalUsers: 0,
    verifiedUsers: 0,
    totalTransactions: 0,
    completedTransactions: 0,
    pendingTransactions: 0,
    totalCommissions: 0,
    totalVolume: 0,
    activeAgents: 0,
    pendingKYC: 0,
  });
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (isAdmin) {
      loadStatistics();
    }
  }, [isAdmin]);

  const loadStatistics = async () => {
    try {
      // Charger les statistiques
      const [usersResult, transactionsResult, agentsResult, kycResult] = await Promise.all([
        supabase.from('users_profile').select('id, kyc_status', { count: 'exact' }),
        supabase.from('transactions').select('id, status, commission, amount', { count: 'exact' }),
        supabase.from('agents').select('id', { count: 'exact' }).eq('status', 'active'),
        supabase.from('users_profile').select('id', { count: 'exact' }).eq('kyc_status', 'pending'),
      ]);

      const users = usersResult.data || [];
      const transactions = transactionsResult.data || [];
      const agents = agentsResult.data || [];
      const pendingKYC = kycResult.data || [];

      const totalUsers = usersResult.count || 0;
      const verifiedUsers = users.filter(u => u.kyc_status === 'verified').length;
      const totalTransactions = transactionsResult.count || 0;
      const completedTransactions = transactions.filter(t => t.status === 'completed').length;
      const pendingTransactions = transactions.filter(t => t.status === 'pending').length;
      const totalCommissions = transactions
        .filter(t => t.status === 'completed')
        .reduce((sum, t) => sum + (Number(t.commission) || 0), 0);
      const totalVolume = transactions
        .filter(t => t.status === 'completed')
        .reduce((sum, t) => sum + (Number(t.amount) || 0), 0);
      const activeAgents = agentsResult.count || 0;

      setStats({
        totalUsers,
        verifiedUsers,
        totalTransactions,
        completedTransactions,
        pendingTransactions,
        totalCommissions,
        totalVolume,
        activeAgents,
        pendingKYC: pendingKYC.length,
      });
    } catch (error) {
      console.error('Error loading statistics:', error);
    } finally {
      setLoading(false);
    }
  };

  if (!isAdmin) {
    return (
      <div className="min-h-screen bg-gray-50 dark:bg-gray-900 flex items-center justify-center">
        <div className="text-center">
          <AlertCircle className="w-16 h-16 text-red-500 mx-auto mb-4" />
          <h2 className="text-2xl font-bold text-gray-900 dark:text-white mb-2">
            Accès Refusé
          </h2>
          <p className="text-gray-600 dark:text-gray-400">
            Vous n'avez pas les permissions pour accéder au dashboard admin.
          </p>
        </div>
      </div>
    );
  }

  if (loading) {
    return (
      <div className="min-h-screen bg-gray-50 dark:bg-gray-900 flex items-center justify-center">
        <div className="animate-spin rounded-full h-16 w-16 border-t-4 border-b-4 border-emerald-600"></div>
      </div>
    );
  }

  const statCards = [
    {
      title: 'Utilisateurs Totaux',
      value: stats.totalUsers,
      change: `${stats.verifiedUsers} vérifiés`,
      icon: Users,
      color: 'blue',
    },
    {
      title: 'Transactions Totales',
      value: stats.totalTransactions,
      change: `${stats.completedTransactions} complétées`,
      icon: Activity,
      color: 'green',
    },
    {
      title: 'Volume Total',
      value: new Intl.NumberFormat('fr-FR', { 
        style: 'currency', 
        currency: 'XAF',
        minimumFractionDigits: 0 
      }).format(stats.totalVolume),
      change: `${stats.pendingTransactions} en attente`,
      icon: DollarSign,
      color: 'emerald',
    },
    {
      title: 'Commissions Totales',
      value: new Intl.NumberFormat('fr-FR', { 
        style: 'currency', 
        currency: 'XAF',
        minimumFractionDigits: 0 
      }).format(stats.totalCommissions),
      change: 'Revenus générés',
      icon: TrendingUp,
      color: 'purple',
    },
    {
      title: 'Agents Actifs',
      value: stats.activeAgents,
      change: 'Points de retrait',
      icon: CheckCircle,
      color: 'indigo',
    },
    {
      title: 'KYC en Attente',
      value: stats.pendingKYC,
      change: 'À valider',
      icon: AlertCircle,
      color: 'yellow',
    },
  ];

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900">
      {/* Header */}
      <div className="bg-white dark:bg-gray-800 shadow">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-6">
          <div className="flex items-center justify-between">
            <div>
              <h1 className="text-3xl font-bold text-gray-900 dark:text-white">
                Dashboard Administrateur
              </h1>
              <p className="mt-1 text-sm text-gray-500 dark:text-gray-400">
                Bienvenue, {adminUser?.full_name}
              </p>
            </div>
            <div className="flex items-center gap-2">
              <span className={`px-3 py-1 rounded-full text-xs font-medium ${
                adminUser?.role === 'super_admin' 
                  ? 'bg-purple-100 text-purple-800 dark:bg-purple-900 dark:text-purple-200'
                  : 'bg-blue-100 text-blue-800 dark:bg-blue-900 dark:text-blue-200'
              }`}>
                {adminUser?.role === 'super_admin' ? 'Super Admin' : 'Admin'}
              </span>
            </div>
          </div>
        </div>
      </div>

      {/* Main Content */}
      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        {/* Statistics Grid */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6 mb-8">
          {statCards.map((stat, index) => {
            const Icon = stat.icon;
            const colorClasses = {
              blue: 'bg-blue-500',
              green: 'bg-green-500',
              emerald: 'bg-emerald-500',
              purple: 'bg-purple-500',
              indigo: 'bg-indigo-500',
              yellow: 'bg-yellow-500',
            };

            return (
              <div
                key={index}
                className="bg-white dark:bg-gray-800 rounded-xl shadow-sm p-6 border border-gray-200 dark:border-gray-700"
              >
                <div className="flex items-center justify-between">
                  <div className="flex-1">
                    <p className="text-sm font-medium text-gray-600 dark:text-gray-400">
                      {stat.title}
                    </p>
                    <p className="mt-2 text-3xl font-bold text-gray-900 dark:text-white">
                      {stat.value}
                    </p>
                    <p className="mt-1 text-sm text-gray-500 dark:text-gray-500">
                      {stat.change}
                    </p>
                  </div>
                  <div className={`${colorClasses[stat.color as keyof typeof colorClasses]} p-3 rounded-lg`}>
                    <Icon className="w-6 h-6 text-white" />
                  </div>
                </div>
              </div>
            );
          })}
        </div>

        {/* Quick Actions */}
        <div className="bg-white dark:bg-gray-800 rounded-xl shadow-sm p-6 border border-gray-200 dark:border-gray-700">
          <h2 className="text-xl font-bold text-gray-900 dark:text-white mb-4">
            Actions Rapides
          </h2>
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
            <a
              href="/admin/transactions"
              className="p-4 border border-gray-200 dark:border-gray-700 rounded-lg hover:bg-gray-50 dark:hover:bg-gray-700 transition"
            >
              <Activity className="w-6 h-6 text-emerald-600 mb-2" />
              <h3 className="font-semibold text-gray-900 dark:text-white">Transactions</h3>
              <p className="text-sm text-gray-500 dark:text-gray-400">Voir toutes les transactions</p>
            </a>
            <a
              href="/admin/exchange-rates"
              className="p-4 border border-gray-200 dark:border-gray-700 rounded-lg hover:bg-gray-50 dark:hover:bg-gray-700 transition"
            >
              <TrendingUp className="w-6 h-6 text-blue-600 mb-2" />
              <h3 className="font-semibold text-gray-900 dark:text-white">Taux d'Échange</h3>
              <p className="text-sm text-gray-500 dark:text-gray-400">Gérer les taux</p>
            </a>
            <a
              href="/admin/kyc"
              className="p-4 border border-gray-200 dark:border-gray-700 rounded-lg hover:bg-gray-50 dark:hover:bg-gray-700 transition"
            >
              <CheckCircle className="w-6 h-6 text-purple-600 mb-2" />
              <h3 className="font-semibold text-gray-900 dark:text-white">Validation KYC</h3>
              <p className="text-sm text-gray-500 dark:text-gray-400">{stats.pendingKYC} en attente</p>
            </a>
            <a
              href="/admin/users"
              className="p-4 border border-gray-200 dark:border-gray-700 rounded-lg hover:bg-gray-50 dark:hover:bg-gray-700 transition"
            >
              <Users className="w-6 h-6 text-indigo-600 mb-2" />
              <h3 className="font-semibold text-gray-900 dark:text-white">Utilisateurs</h3>
              <p className="text-sm text-gray-500 dark:text-gray-400">Gérer les utilisateurs</p>
            </a>
          </div>
        </div>
      </main>
    </div>
  );
};

