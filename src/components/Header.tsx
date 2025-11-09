import { Moon, Sun, Globe, LogOut, User, Menu, Shield } from 'lucide-react';
import { useTheme } from '../contexts/ThemeContext';
import { useLanguage } from '../contexts/LanguageContext';
import { useAuth } from '../contexts/AuthContext';
import { useAdmin } from '../contexts/AdminContext';
import { useState } from 'react';

export const Header = () => {
  const { theme, toggleTheme } = useTheme();
  const { language, setLanguage, t } = useLanguage();
  const { signOut, profile } = useAuth();
  const { isAdmin } = useAdmin();
  const [menuOpen, setMenuOpen] = useState(false);

  const navigateToAdmin = () => {
    window.location.href = '/admin';
  };

  return (
    <header className="bg-white dark:bg-gray-800 shadow-sm sticky top-0 z-50">
      <div className="max-w-7xl mx-auto px-4 py-4">
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 bg-gradient-to-br from-emerald-500 to-teal-600 rounded-full flex items-center justify-center">
              <span className="text-white font-bold text-lg">M</span>
            </div>
            <div>
              <h1 className="text-xl font-bold text-gray-900 dark:text-white">
                {t('appName')}
              </h1>
              {profile?.kyc_status && (
                <p className="text-xs text-gray-500 dark:text-gray-400">
                  {t(`kyc${profile.kyc_status.charAt(0).toUpperCase() + profile.kyc_status.slice(1)}`)}
                </p>
              )}
            </div>
          </div>

          <div className="hidden md:flex items-center gap-2">
            {isAdmin && (
              <button
                onClick={navigateToAdmin}
                className="flex items-center gap-2 px-4 py-2 bg-purple-500 hover:bg-purple-600 text-white rounded-lg transition"
                title="Dashboard Admin"
              >
                <Shield size={20} />
                <span className="text-sm font-medium">Admin</span>
              </button>
            )}
            <button
              onClick={() => setLanguage(language === 'fr' ? 'en' : 'fr')}
              className="p-2 hover:bg-gray-100 dark:hover:bg-gray-700 rounded-lg transition flex items-center gap-2"
              title={t('language')}
            >
              <Globe size={20} />
              <span className="text-sm font-medium text-gray-700 dark:text-gray-300">
                {language.toUpperCase()}
              </span>
            </button>

            <button
              onClick={toggleTheme}
              className="p-2 hover:bg-gray-100 dark:hover:bg-gray-700 rounded-lg transition"
              title={theme === 'dark' ? t('lightMode') : t('darkMode')}
            >
              {theme === 'dark' ? <Sun size={20} /> : <Moon size={20} />}
            </button>

            <button
              onClick={() => signOut()}
              className="flex items-center gap-2 px-4 py-2 bg-red-500 hover:bg-red-600 text-white rounded-lg transition"
            >
              <LogOut size={20} />
              <span className="text-sm font-medium">{t('logout')}</span>
            </button>
          </div>

          <button
            onClick={() => setMenuOpen(!menuOpen)}
            className="md:hidden p-2 hover:bg-gray-100 dark:hover:bg-gray-700 rounded-lg transition"
          >
            <Menu size={24} />
          </button>
        </div>

        {menuOpen && (
          <div className="md:hidden mt-4 pt-4 border-t border-gray-200 dark:border-gray-700 space-y-2">
            {isAdmin && (
              <button
                onClick={() => {
                  navigateToAdmin();
                  setMenuOpen(false);
                }}
                className="w-full flex items-center gap-2 p-2 bg-purple-500 hover:bg-purple-600 text-white rounded-lg transition"
              >
                <Shield size={20} />
                <span className="text-sm">Dashboard Admin</span>
              </button>
            )}
            <button
              onClick={() => {
                setLanguage(language === 'fr' ? 'en' : 'fr');
                setMenuOpen(false);
              }}
              className="w-full flex items-center gap-2 p-2 hover:bg-gray-100 dark:hover:bg-gray-700 rounded-lg transition"
            >
              <Globe size={20} />
              <span className="text-sm">{language === 'fr' ? 'English' : 'Français'}</span>
            </button>

            <button
              onClick={() => {
                toggleTheme();
                setMenuOpen(false);
              }}
              className="w-full flex items-center gap-2 p-2 hover:bg-gray-100 dark:hover:bg-gray-700 rounded-lg transition"
            >
              {theme === 'dark' ? <Sun size={20} /> : <Moon size={20} />}
              <span className="text-sm">{theme === 'dark' ? t('lightMode') : t('darkMode')}</span>
            </button>

            <button
              onClick={() => {
                signOut();
                setMenuOpen(false);
              }}
              className="w-full flex items-center gap-2 p-2 bg-red-500 hover:bg-red-600 text-white rounded-lg transition"
            >
              <LogOut size={20} />
              <span className="text-sm">{t('logout')}</span>
            </button>
          </div>
        )}
      </div>
    </header>
  );
};
