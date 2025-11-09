import { createContext, useContext, useState, ReactNode, useEffect } from 'react';

type Language = 'fr' | 'en';

interface Translations {
  [key: string]: {
    fr: string;
    en: string;
  };
}

const translations: Translations = {
  appName: { fr: 'MFALANGA', en: 'MFALANGA' },
  welcome: { fr: 'Bienvenue', en: 'Welcome' },
  login: { fr: 'Connexion', en: 'Login' },
  register: { fr: 'S\'inscrire', en: 'Register' },
  email: { fr: 'Email', en: 'Email' },
  password: { fr: 'Mot de passe', en: 'Password' },
  phone: { fr: 'Téléphone', en: 'Phone' },
  fullName: { fr: 'Nom complet', en: 'Full Name' },
  balance: { fr: 'Solde', en: 'Balance' },
  send: { fr: 'Envoyer', en: 'Send' },
  receive: { fr: 'Recevoir', en: 'Receive' },
  deposit: { fr: 'Recharger', en: 'Deposit' },
  withdraw: { fr: 'Retirer', en: 'Withdraw' },
  transactions: { fr: 'Transactions', en: 'Transactions' },
  agents: { fr: 'Agents', en: 'Agents' },
  profile: { fr: 'Profil', en: 'Profile' },
  logout: { fr: 'Déconnexion', en: 'Logout' },
  amount: { fr: 'Montant', en: 'Amount' },
  recipient: { fr: 'Destinataire', en: 'Recipient' },
  description: { fr: 'Description', en: 'Description' },
  confirm: { fr: 'Confirmer', en: 'Confirm' },
  cancel: { fr: 'Annuler', en: 'Cancel' },
  pending: { fr: 'En attente', en: 'Pending' },
  completed: { fr: 'Terminé', en: 'Completed' },
  failed: { fr: 'Échoué', en: 'Failed' },
  kycPending: { fr: 'KYC en attente', en: 'KYC Pending' },
  kycVerified: { fr: 'KYC vérifié', en: 'KYC Verified' },
  recentTransactions: { fr: 'Transactions récentes', en: 'Recent Transactions' },
  viewAll: { fr: 'Voir tout', en: 'View All' },
  searchAgents: { fr: 'Rechercher des agents', en: 'Search Agents' },
  nearby: { fr: 'À proximité', en: 'Nearby' },
  darkMode: { fr: 'Mode sombre', en: 'Dark Mode' },
  lightMode: { fr: 'Mode clair', en: 'Light Mode' },
  language: { fr: 'Langue', en: 'Language' },
  settings: { fr: 'Paramètres', en: 'Settings' },
  close: { fr: 'Fermer', en: 'Close' },
  loading: { fr: 'Chargement...', en: 'Loading...' },
  success: { fr: 'Succès', en: 'Success' },
  generateQRCode: { fr: 'Générer QR Code', en: 'Generate QR Code' },
  receiveInstructions: { fr: 'Partagez votre numéro de téléphone ou scannez le QR Code pour recevoir de l\'argent.', en: 'Share your phone number or scan the QR Code to receive money.' },
  paymentMethod: { fr: 'Méthode de paiement', en: 'Payment Method' },
  depositSuccess: { fr: 'Votre demande de rechargement a été enregistrée. Vous serez redirigé vers la page de paiement.', en: 'Your deposit request has been recorded. You will be redirected to the payment page.' },
  noAgentsFound: { fr: 'Aucun agent trouvé', en: 'No agents found' },
  scanToReceive: { fr: 'Scannez ce QR Code pour recevoir de l\'argent', en: 'Scan this QR Code to receive money' },
};

interface LanguageContextType {
  language: Language;
  setLanguage: (lang: Language) => void;
  t: (key: string) => string;
}

const LanguageContext = createContext<LanguageContextType | undefined>(undefined);

export const useLanguage = () => {
  const context = useContext(LanguageContext);
  if (!context) {
    throw new Error('useLanguage must be used within LanguageProvider');
  }
  return context;
};

export const LanguageProvider = ({ children }: { children: ReactNode }) => {
  const [language, setLanguage] = useState<Language>('fr');

  useEffect(() => {
    const savedLang = localStorage.getItem('mfalanga_language') as Language;
    if (savedLang && (savedLang === 'fr' || savedLang === 'en')) {
      setLanguage(savedLang);
    }
  }, []);

  const handleSetLanguage = (lang: Language) => {
    setLanguage(lang);
    localStorage.setItem('mfalanga_language', lang);
  };

  const t = (key: string): string => {
    return translations[key]?.[language] || key;
  };

  return (
    <LanguageContext.Provider value={{ language, setLanguage: handleSetLanguage, t }}>
      {children}
    </LanguageContext.Provider>
  );
};
