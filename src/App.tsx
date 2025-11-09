import { useState, useEffect } from 'react';
import { AuthProvider, useAuth } from './contexts/AuthContext';
import { AdminProvider, useAdmin } from './contexts/AdminContext';
import { LanguageProvider } from './contexts/LanguageContext';
import { ThemeProvider } from './contexts/ThemeContext';
import { AuthForm } from './components/AuthForm';
import { Dashboard } from './components/Dashboard';
import { AdminLayout } from './pages/admin/AdminLayout';
import { AdminDashboard } from './pages/admin/AdminDashboard';
import { AdminTransactions } from './pages/admin/AdminTransactions';
import { AdminExchangeRates } from './pages/admin/AdminExchangeRates';
import { AdminKYC } from './pages/admin/AdminKYC';
import { AdminUsers } from './pages/admin/AdminUsers';
import { AdminAdmins } from './pages/admin/AdminAdmins';

const AppContent = () => {
  const { user, loading: authLoading } = useAuth();
  const { isAdmin, loading: adminLoading } = useAdmin();
  const [currentRoute, setCurrentRoute] = useState<string>('');

  useEffect(() => {
    // Gérer le routing basé sur l'URL
    const path = window.location.pathname;
    setCurrentRoute(path);
    
    // Écouter les changements d'URL
    const handlePopState = () => {
      setCurrentRoute(window.location.pathname);
    };
    window.addEventListener('popstate', handlePopState);
    
    return () => window.removeEventListener('popstate', handlePopState);
  }, []);

  const navigate = (path: string) => {
    window.history.pushState({}, '', path);
    setCurrentRoute(path);
  };

  if (authLoading || adminLoading) {
    return (
      <div className="min-h-screen bg-gray-100 dark:bg-gray-900 flex items-center justify-center">
        <div className="animate-spin rounded-full h-16 w-16 border-t-4 border-b-4 border-emerald-600"></div>
      </div>
    );
  }

  // Routes admin
  if (currentRoute.startsWith('/admin')) {
    if (!user) {
      return <AuthForm />;
    }

    return (
      <AdminLayout>
        {currentRoute === '/admin' || currentRoute === '/admin/' ? (
          <AdminDashboard />
        ) : currentRoute === '/admin/transactions' ? (
          <AdminTransactions />
        ) : currentRoute === '/admin/exchange-rates' ? (
          <AdminExchangeRates />
        ) : currentRoute === '/admin/kyc' ? (
          <AdminKYC />
        ) : currentRoute === '/admin/users' ? (
          <AdminUsers />
        ) : currentRoute === '/admin/admins' ? (
          <AdminAdmins />
        ) : (
          <AdminDashboard />
        )}
      </AdminLayout>
    );
  }

  // Route principale
  return user ? <Dashboard /> : <AuthForm />;
};

function App() {
  return (
    <ThemeProvider>
      <LanguageProvider>
        <AuthProvider>
          <AdminProvider>
            <AppContent />
          </AdminProvider>
        </AuthProvider>
      </LanguageProvider>
    </ThemeProvider>
  );
}

export default App;
