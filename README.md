# 💰 MFALANGA - Application Fintech Multi-Pays

Application fintech pour l'envoi d'argent entre la RDC, le Congo-Brazzaville et l'Angola.

## 🌍 Pays Supportés

- 🇨🇩 **RDC** (République Démocratique du Congo) - Franc Congolais (CDF)
- 🇨🇬 **Congo-Brazzaville** - Franc CFA (XAF)
- 🇦🇴 **Angola** - Kwanza (AOA)

## 📱 Opérateurs Mobile Money

### RDC
- Orange Money
- Airtel Money
- M-Pesa

### Congo-Brazzaville
- MTN Mobile Money
- Moov Money
- Airtel Money
- Orange Money

### Angola
- Unitel Money
- Movicel Money

## 💳 Commissions

- **Envoi/Retrait** : 1.6% par opération
- **Échange de monnaie** : 1.2% par opération
- **Dépôt** : 1.5%

## 🚀 Installation

### Prérequis

- Node.js 18+
- npm ou yarn
- Compte Supabase

### Installation des dépendances

```bash
npm install
```

### Configuration

1. Créez un fichier `.env` à la racine du projet :

```env
VITE_SUPABASE_URL=votre_url_supabase
VITE_SUPABASE_ANON_KEY=votre_cle_anon
```

2. Exécutez les migrations SQL dans Supabase Dashboard :
   - `supabase/migrations/ALL_MIGRATIONS_COMBINED.sql`
   - `supabase/migrations/20250117000000_update_currencies_and_exchange_rates.sql`
   - `supabase/migrations/20250117000001_create_super_admin.sql`
   - `supabase/migrations/20250117000002_update_commissions_and_transactions.sql`

### Lancer l'application

```bash
npm run dev
```

## 🔐 Créer un Compte Admin

Voir `CREER_COMPTE_ADMIN.md` pour les instructions détaillées.

## 📚 Documentation

- `GUIDE_ACCES_ADMIN.md` - Guide d'accès au dashboard admin
- `GUIDE_MIGRATIONS_SUPABASE.md` - Guide des migrations SQL
- `RESUME_MODIFICATIONS_COMPLET.md` - Résumé des modifications
- `CREER_COMPTE_ADMIN.md` - Créer un compte admin

## 🛠️ Technologies

- **Frontend** : React + TypeScript + Vite
- **Backend** : Node.js + Express + TypeScript
- **Base de données** : Supabase (PostgreSQL)
- **Authentification** : Supabase Auth
- **Styling** : Tailwind CSS

## 📝 Licence

Propriétaire - Discovery-supp

