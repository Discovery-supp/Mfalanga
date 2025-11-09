import { useState, useEffect } from 'react';
import { useAdmin } from '../../contexts/AdminContext';
import { supabase } from '../../lib/supabase';
import { CheckCircle, XCircle, Eye, User } from 'lucide-react';

interface KYCUser {
  id: string;
  full_name: string;
  email: string;
  phone_number: string;
  kyc_status: 'pending' | 'verified' | 'rejected';
  kyc_document_url?: string;
  kyc_selfie_url?: string;
  created_at: string;
}

export const AdminKYC = () => {
  const { isAdmin, adminUser } = useAdmin();
  const [users, setUsers] = useState<KYCUser[]>([]);
  const [loading, setLoading] = useState(true);
  const [statusFilter, setStatusFilter] = useState<string>('pending');

  useEffect(() => {
    if (isAdmin) {
      loadUsers();
    }
  }, [isAdmin, statusFilter]);

  const loadUsers = async () => {
    try {
      let query = supabase
        .from('users_profile')
        .select('id, full_name, email, phone_number, kyc_status, kyc_document_url, kyc_selfie_url, created_at')
        .order('created_at', { ascending: false });

      if (statusFilter !== 'all') {
        query = query.eq('kyc_status', statusFilter);
      }

      const { data, error } = await query;

      if (error) throw error;
      setUsers(data || []);
    } catch (error) {
      console.error('Error loading users:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleVerify = async (userId: string) => {
    try {
      const { error } = await supabase
        .from('users_profile')
        .update({
          kyc_status: 'verified',
          kyc_verified_by: adminUser?.id,
          kyc_verified_at: new Date().toISOString(),
        })
        .eq('id', userId);

      if (error) throw error;
      loadUsers();
    } catch (error) {
      console.error('Error verifying KYC:', error);
      alert('Erreur lors de la vérification');
    }
  };

  const handleReject = async (userId: string) => {
    const reason = prompt('Raison du rejet:');
    if (!reason) return;

    try {
      const { error } = await supabase
        .from('users_profile')
        .update({
          kyc_status: 'rejected',
          kyc_verified_by: adminUser?.id,
          kyc_verified_at: new Date().toISOString(),
        })
        .eq('id', userId);

      if (error) throw error;
      loadUsers();
    } catch (error) {
      console.error('Error rejecting KYC:', error);
      alert('Erreur lors du rejet');
    }
  };

  if (!isAdmin) {
    return null;
  }

  return (
    <div className="p-8">
      <div className="mb-6">
        <h1 className="text-3xl font-bold text-gray-900 dark:text-white mb-2">
          Validation KYC
        </h1>
        <p className="text-gray-600 dark:text-gray-400">
          Validez ou rejetez les demandes de vérification d'identité
        </p>
      </div>

      {/* Filter */}
      <div className="bg-white dark:bg-gray-800 rounded-xl shadow-sm p-4 mb-6 border border-gray-200 dark:border-gray-700">
        <select
          value={statusFilter}
          onChange={(e) => setStatusFilter(e.target.value)}
          className="px-4 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-gray-900 dark:text-white"
        >
          <option value="all">Tous les statuts</option>
          <option value="pending">En attente</option>
          <option value="verified">Vérifiés</option>
          <option value="rejected">Rejetés</option>
        </select>
      </div>

      {/* Users List */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {loading ? (
          <div className="col-span-full text-center py-8">
            <div className="animate-spin rounded-full h-8 w-8 border-t-2 border-b-2 border-emerald-600 mx-auto"></div>
          </div>
        ) : (
          users.map((user) => (
            <div
              key={user.id}
              className="bg-white dark:bg-gray-800 rounded-xl shadow-sm p-6 border border-gray-200 dark:border-gray-700"
            >
              <div className="flex items-start justify-between mb-4">
                <div className="flex items-center gap-3">
                  <div className="w-12 h-12 bg-emerald-100 dark:bg-emerald-900 rounded-full flex items-center justify-center">
                    <User className="w-6 h-6 text-emerald-600 dark:text-emerald-400" />
                  </div>
                  <div>
                    <h3 className="font-semibold text-gray-900 dark:text-white">
                      {user.full_name}
                    </h3>
                    <p className="text-sm text-gray-500 dark:text-gray-400">
                      {user.email}
                    </p>
                  </div>
                </div>
                <span className={`px-2 py-1 text-xs font-medium rounded-full ${
                  user.kyc_status === 'verified'
                    ? 'bg-green-100 text-green-800 dark:bg-green-900 dark:text-green-200'
                    : user.kyc_status === 'pending'
                    ? 'bg-yellow-100 text-yellow-800 dark:bg-yellow-900 dark:text-yellow-200'
                    : 'bg-red-100 text-red-800 dark:bg-red-900 dark:text-red-200'
                }`}>
                  {user.kyc_status === 'verified' ? 'Vérifié' : user.kyc_status === 'pending' ? 'En attente' : 'Rejeté'}
                </span>
              </div>

              <div className="space-y-2 mb-4">
                <p className="text-sm text-gray-600 dark:text-gray-400">
                  <span className="font-medium">Téléphone:</span> {user.phone_number}
                </p>
                {user.kyc_document_url && (
                  <a
                    href={user.kyc_document_url}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="text-sm text-emerald-600 dark:text-emerald-400 hover:underline flex items-center gap-1"
                  >
                    <Eye className="w-4 h-4" />
                    Voir le document
                  </a>
                )}
                {user.kyc_selfie_url && (
                  <a
                    href={user.kyc_selfie_url}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="text-sm text-emerald-600 dark:text-emerald-400 hover:underline flex items-center gap-1"
                  >
                    <Eye className="w-4 h-4" />
                    Voir le selfie
                  </a>
                )}
              </div>

              {user.kyc_status === 'pending' && (
                <div className="flex gap-2">
                  <button
                    onClick={() => handleVerify(user.id)}
                    className="flex-1 px-4 py-2 bg-green-600 text-white rounded-lg hover:bg-green-700 flex items-center justify-center gap-2"
                  >
                    <CheckCircle className="w-4 h-4" />
                    Valider
                  </button>
                  <button
                    onClick={() => handleReject(user.id)}
                    className="flex-1 px-4 py-2 bg-red-600 text-white rounded-lg hover:bg-red-700 flex items-center justify-center gap-2"
                  >
                    <XCircle className="w-4 h-4" />
                    Rejeter
                  </button>
                </div>
              )}
            </div>
          ))
        )}
        {users.length === 0 && !loading && (
          <div className="col-span-full text-center py-8 text-gray-500 dark:text-gray-400">
            Aucun utilisateur trouvé
          </div>
        )}
      </div>
    </div>
  );
};

