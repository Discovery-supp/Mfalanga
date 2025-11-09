/**
 * Monnaies supportées dans l'application MFALANGA
 */

export interface Currency {
  code: string;
  name: string;
  symbol: string;
  country: string;
  countryCode: string;
}

// Monnaies supportées
export const CURRENCIES: Currency[] = [
  {
    code: 'CDF',
    name: 'Franc Congolais',
    symbol: 'FC',
    country: 'RDC',
    countryCode: 'CD',
  },
  {
    code: 'XAF',
    name: 'Franc CFA (BEAC)',
    symbol: 'FCFA',
    country: 'Congo-Brazzaville',
    countryCode: 'CG',
  },
  {
    code: 'AOA',
    name: 'Kwanza',
    symbol: 'Kz',
    country: 'Angola',
    countryCode: 'AO',
  },
];

// Mapping pays -> monnaie
export const CURRENCY_BY_COUNTRY: Record<string, string> = {
  'RDC': 'CDF',
  'Congo-Brazzaville': 'XAF',
  'Angola': 'AOA',
  'CD': 'CDF',
  'CG': 'XAF',
  'AO': 'AOA',
};

// Mapping monnaie -> pays
export const COUNTRY_BY_CURRENCY: Record<string, string> = {
  'CDF': 'RDC',
  'XAF': 'Congo-Brazzaville',
  'AOA': 'Angola',
};

// Obtenir la monnaie par pays
export function getCurrencyByCountry(country: string): string {
  return CURRENCY_BY_COUNTRY[country] || 'CDF';
}

// Obtenir les informations d'une monnaie
export function getCurrencyInfo(code: string): Currency | undefined {
  return CURRENCIES.find(c => c.code === code);
}

// Liste des codes de monnaies
export const CURRENCY_CODES = CURRENCIES.map(c => c.code);

