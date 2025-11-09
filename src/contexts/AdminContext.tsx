import { createContext, useContext, useEffect, useState, ReactNode } from 'react';
import { User } from '@supabase/supabase-js';
import { supabase } from '../lib/supabase';

interface AdminUser {
  id: string;
  email: string;
  full_name: string;
  role: 'super_admin' | 'admin' | 'support' | 'analyst';
  permissions: Record<string, any>;
  is_active: boolean;
}

interface AdminContextType {
  adminUser: AdminUser | null;
  loading: boolean;
  isAdmin: boolean;
  isSuperAdmin: boolean;
  checkAdminStatus: () => Promise<void>;
}

const AdminContext = createContext<AdminContextType | undefined>(undefined);

export const useAdmin = () => {
  const context = useContext(AdminContext);
  if (!context) {
    throw new Error('useAdmin must be used within AdminProvider');
  }
  return context;
};

export const AdminProvider = ({ children }: { children: ReactNode }) => {
  const [adminUser, setAdminUser] = useState<AdminUser | null>(null);
  const [loading, setLoading] = useState(true);

  const checkAdminStatus = async () => {
    try {
      const { data: { user } } = await supabase.auth.getUser();
      
      if (!user) {
        setAdminUser(null);
        setLoading(false);
        return;
      }

      // Vérifier si l'utilisateur est un admin
      const { data, error } = await supabase
        .from('admin_users')
        .select('*')
        .eq('id', user.id)
        .eq('is_active', true)
        .maybeSingle();

      if (error) {
        console.error('Error checking admin status:', error);
        setAdminUser(null);
      } else if (data) {
        setAdminUser(data);
      } else {
        setAdminUser(null);
      }
    } catch (err) {
      console.error('Error in checkAdminStatus:', err);
      setAdminUser(null);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    checkAdminStatus();

    // Écouter les changements d'authentification
    const { data: { subscription } } = supabase.auth.onAuthStateChange(() => {
      checkAdminStatus();
    });

    return () => subscription.unsubscribe();
  }, []);

  const isAdmin = adminUser !== null;
  const isSuperAdmin = adminUser?.role === 'super_admin';

  return (
    <AdminContext.Provider
      value={{
        adminUser,
        loading,
        isAdmin,
        isSuperAdmin,
        checkAdminStatus,
      }}
    >
      {children}
    </AdminContext.Provider>
  );
};

