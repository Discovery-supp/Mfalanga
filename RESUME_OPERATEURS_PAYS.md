# 📱 Opérateurs Mobile Money par Pays - MFALANGA

## 🎯 Objectif
Permettre l'envoi d'argent entre 3 pays : **RDC**, **Congo-Brazzaville** et **Angola**

## ✅ Opérateurs Disponibles

### 🇨🇩 RDC (République Démocratique du Congo)
- **Orange Money** 🟠
- **Airtel Money** 🔴
- **M-Pesa** 🟢
- **CinetPay** 💳 (service de paiement)

### 🇨🇬 Congo-Brazzaville
- **MTN Mobile Money** 🟡
- **Moov Money** 🟣
- **Airtel Money** 🔴
- **Orange Money** 🟠
- **CinetPay** 💳 (service de paiement)

### 🇦🇴 Angola
- **Unitel Money** 🔵
- **Movicel Money** 🟦
- **CinetPay** 💳 (service de paiement)

## ❌ Opérateurs Retirés
- ~~Flutterwave~~ (retiré)
- ~~Afrimoney~~ (retiré)

## 📋 Modifications Apportées

### 1. Fichiers Modifiés
- ✅ `src/components/DepositModal.tsx` - Opérateurs mis à jour
- ✅ `src/constants/operators.ts` - Nouveau fichier avec liste des opérateurs par pays
- ✅ `src/lib/supabase.ts` - Types TypeScript mis à jour
- ✅ `supabase/migrations/ALL_MIGRATIONS_COMBINED.sql` - Migration SQL mise à jour
- ✅ `supabase/migrations/20250116000000_create_complete_schema.sql` - Schéma mis à jour

### 2. Nouvelle Table : `mobile_operators`
- Table créée pour stocker les opérateurs par pays
- Permet de filtrer les opérateurs selon le pays de l'utilisateur
- Index sur `country` et `code` pour des requêtes rapides

### 3. Fonctionnalités
- ✅ Filtrage automatique des opérateurs selon le pays de l'utilisateur
- ✅ Support des 3 pays (RDC, Congo-Brazzaville, Angola)
- ✅ CinetPay disponible pour tous les pays
- ✅ Interface utilisateur adaptée selon le pays

## 🔧 Utilisation

### Pour l'Utilisateur
1. L'application détecte automatiquement le pays de l'utilisateur
2. Seuls les opérateurs disponibles pour ce pays sont affichés
3. CinetPay est toujours disponible pour tous les pays

### Pour le Développeur
```typescript
import { getPaymentMethodsByCountry, PAYMENT_METHODS } from '../constants/operators';

// Obtenir les opérateurs pour un pays spécifique
const operators = getPaymentMethodsByCountry('RDC');

// Liste complète des opérateurs
const allOperators = PAYMENT_METHODS;
```

## 📊 Base de Données

### Table `mobile_operators`
```sql
CREATE TABLE mobile_operators (
  id uuid PRIMARY KEY,
  name text NOT NULL,
  code text NOT NULL,
  country text NOT NULL,
  is_active boolean DEFAULT true,
  UNIQUE(code, country)
);
```

### Table `transactions`
- Champ `operator` mis à jour avec les nouveaux opérateurs
- Suppression de `flutterwave` et `afrimoney`
- Ajout de `mtn_money`, `moov_money`, `unitel_money`, `movicel_money`

## 🚀 Prochaines Étapes

1. **Exécuter les migrations SQL** dans Supabase
2. **Tester les opérateurs** pour chaque pays
3. **Intégrer les APIs** des opérateurs (si nécessaire)
4. **Configurer CinetPay** pour les paiements

## 📝 Notes

- Les opérateurs sont filtrés automatiquement selon le pays de l'utilisateur
- CinetPay est un service de paiement qui peut gérer plusieurs opérateurs
- Les opérateurs peuvent être activés/désactivés dans la base de données
- La table `mobile_operators` permet d'ajouter facilement de nouveaux opérateurs

## ✅ Checklist

- [x] Retirer Flutterwave et Afrimoney
- [x] Ajouter MTN Mobile Money (Congo-Brazzaville)
- [x] Ajouter Moov Money (Congo-Brazzaville)
- [x] Ajouter Unitel Money (Angola)
- [x] Ajouter Movicel Money (Angola)
- [x] Créer la table `mobile_operators`
- [x] Mettre à jour les types TypeScript
- [x] Mettre à jour les migrations SQL
- [x] Créer le fichier `operators.ts` avec les constantes
- [x] Mettre à jour `DepositModal` pour filtrer par pays
- [ ] Tester les opérateurs pour chaque pays
- [ ] Intégrer les APIs des opérateurs

