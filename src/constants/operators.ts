/**
 * Opérateurs Mobile Money par pays
 */

export interface MobileOperator {
  id: string;
  name: string;
  icon: string;
  countries: string[];
  isActive: boolean;
}

// Opérateurs disponibles pour les 3 pays
export const MOBILE_OPERATORS: MobileOperator[] = [
  // RDC (République Démocratique du Congo)
  { id: 'orange_money_rdc', name: 'Orange Money (RDC)', icon: '🟠', countries: ['RDC'], isActive: true },
  { id: 'airtel_money_rdc', name: 'Airtel Money (RDC)', icon: '🔴', countries: ['RDC'], isActive: true },
  { id: 'mpesa_rdc', name: 'M-Pesa (RDC)', icon: '🟢', countries: ['RDC'], isActive: true },
  
  // Congo-Brazzaville
  { id: 'mtn_money_cg', name: 'MTN Mobile Money (Congo)', icon: '🟡', countries: ['Congo-Brazzaville'], isActive: true },
  { id: 'moov_money_cg', name: 'Moov Money (Congo)', icon: '🟣', countries: ['Congo-Brazzaville'], isActive: true },
  { id: 'airtel_money_cg', name: 'Airtel Money (Congo)', icon: '🔴', countries: ['Congo-Brazzaville'], isActive: true },
  { id: 'orange_money_cg', name: 'Orange Money (Congo)', icon: '🟠', countries: ['Congo-Brazzaville'], isActive: true },
  
  // Angola
  { id: 'unitel_money', name: 'Unitel Money', icon: '🔵', countries: ['Angola'], isActive: true },
  { id: 'movicel_money', name: 'Movicel Money', icon: '🟦', countries: ['Angola'], isActive: true },
];

// Opérateurs simplifiés pour l'affichage (regroupés par nom)
export const PAYMENT_METHODS = [
  // Opérateurs RDC
  { id: 'orange_money', name: 'Orange Money', icon: '🟠', countries: ['RDC', 'Congo-Brazzaville'] },
  { id: 'airtel_money', name: 'Airtel Money', icon: '🔴', countries: ['RDC', 'Congo-Brazzaville'] },
  { id: 'mpesa', name: 'M-Pesa', icon: '🟢', countries: ['RDC'] },
  
  // Opérateurs Congo-Brazzaville
  { id: 'mtn_money', name: 'MTN Mobile Money', icon: '🟡', countries: ['Congo-Brazzaville'] },
  { id: 'moov_money', name: 'Moov Money', icon: '🟣', countries: ['Congo-Brazzaville'] },
  
  // Opérateurs Angola
  { id: 'unitel_money', name: 'Unitel Money', icon: '🔵', countries: ['Angola'] },
  { id: 'movicel_money', name: 'Movicel Money', icon: '🟦', countries: ['Angola'] },
  
  // Service de paiement
  { id: 'cinetpay', name: 'CinetPay', icon: '💳', countries: ['RDC', 'Congo-Brazzaville', 'Angola'] },
];

// Fonction pour obtenir les opérateurs par pays
export function getOperatorsByCountry(country: string): MobileOperator[] {
  return MOBILE_OPERATORS.filter(op => op.countries.includes(country));
}

// Fonction pour obtenir les méthodes de paiement par pays
export function getPaymentMethodsByCountry(country: string) {
  return PAYMENT_METHODS.filter(method => 
    method.countries.includes(country) || method.id === 'cinetpay'
  );
}

// Liste des pays supportés
export const SUPPORTED_COUNTRIES = [
  { code: 'RDC', name: 'République Démocratique du Congo', currency: 'CDF' },
  { code: 'Congo-Brazzaville', name: 'Congo-Brazzaville', currency: 'XAF' },
  { code: 'Angola', name: 'Angola', currency: 'AOA' },
];

// Devises par pays
export const CURRENCIES_BY_COUNTRY: Record<string, string> = {
  'RDC': 'CDF',
  'Congo-Brazzaville': 'XAF',
  'Angola': 'AOA',
};

