# 📚 Guide Complet - Exécution des Migrations dans Supabase

## ⚠️ Erreur Actuelle
```
Could not find the table 'public.transactions' in the schema cache
```

Cette erreur indique que les migrations SQL n'ont pas été exécutées dans votre base de données Supabase.

## ✅ Solution : Exécuter les Migrations

### Étape 1 : Accéder à Supabase Dashboard

1. Allez sur https://supabase.com/dashboard
2. Connectez-vous avec votre compte
3. Sélectionnez votre projet MFALANGA

### Étape 2 : Ouvrir SQL Editor

1. Dans le menu de gauche, cliquez sur **"SQL Editor"**
2. Cliquez sur **"New query"** (ou le bouton "+" pour créer une nouvelle requête)

### Étape 3 : Exécuter les Migrations (dans l'ordre)

#### Migration 1 : Schéma Complet de Base de Données

1. **Ouvrir le fichier** : `supabase/migrations/20250116000000_create_complete_schema.sql`
2. **Sélectionner tout le contenu** (Ctrl+A)
3. **Copier** (Ctrl+C)
4. **Dans Supabase SQL Editor**, coller le contenu (Ctrl+V)
5. **Cliquer sur "Run"** (ou appuyer sur Ctrl+Enter)
6. **Vérifier** : Vous devriez voir "Success. No rows returned" ou un message similaire

**Cette migration crée :**
- Table `users_profile` (profils utilisateurs)
- Table `wallets` (portefeuilles)
- Table `transactions` (transactions) ⚠️ **IMPORTANT**
- Table `agents` (agents/points de retrait)
- Table `kyc_documents` (documents KYC)
- Table `notifications` (notifications)
- Table `referral_codes` (codes de parrainage)
- Table `cashback_transactions` (cashback)
- Table `admin_users` (administrateurs)
- Table `payment_providers` (providers de paiement)
- Table `transaction_logs` (logs)
- Table `fraud_alerts` (alertes de fraude)
- Table `support_tickets` (tickets support)
- Tous les indexes nécessaires
- Tous les triggers
- Les politiques RLS de base

#### Migration 2 : Fonctions et Vues

1. **Créer une nouvelle query** dans SQL Editor
2. **Ouvrir le fichier** : `supabase/migrations/20250116000001_create_functions_and_views.sql`
3. **Copier tout le contenu** et coller dans la nouvelle query
4. **Exécuter** (Run ou Ctrl+Enter)

**Cette migration crée :**
- Fonction `update_wallet_balance()` - Mise à jour automatique des soldes
- Fonction `calculate_commission()` - Calcul des commissions
- Fonction `detect_fraud()` - Détection de fraude
- Fonction `calculate_cashback()` - Calcul du cashback
- Fonction `get_nearby_agents()` - Géolocalisation
- Fonction `create_notification()` - Création de notifications
- Fonction `verify_kyc()` - Validation KYC
- Vue `admin_statistics` - Statistiques admin
- Vue `user_transactions_view` - Vue transactions utilisateur

#### Migration 3 : Correction des Politiques RLS ⚠️ **CRITIQUE**

1. **Créer une nouvelle query** dans SQL Editor
2. **Ouvrir le fichier** : `supabase/migrations/20250116000002_fix_transactions_rls_policies.sql`
3. **Copier tout le contenu** et coller dans la nouvelle query
4. **Exécuter** (Run ou Ctrl+Enter)

**Cette migration corrige :**
- ✅ Politique INSERT pour permettre les dépôts
- ✅ Politique INSERT pour permettre les retraits
- ✅ Politique INSERT pour permettre les envois
- ✅ Politiques SELECT et UPDATE pour les transactions

**Sans cette migration, vous ne pourrez PAS créer de transactions !**

## 🔍 Vérification

Après avoir exécuté les trois migrations, vérifiez que tout fonctionne :

### 1. Vérifier que les tables existent

```sql
-- Vérifier la table transactions
SELECT EXISTS (
  SELECT FROM information_schema.tables 
  WHERE table_schema = 'public' 
  AND table_name = 'transactions'
);
```

**Résultat attendu :** `true`

### 2. Vérifier les politiques RLS

```sql
-- Vérifier les politiques sur transactions
SELECT * FROM pg_policies WHERE tablename = 'transactions';
```

**Résultat attendu :** Au moins 3 politiques (SELECT, INSERT, UPDATE)

### 3. Tester une insertion

```sql
-- Tester l'insertion d'une transaction de test
-- Remplacez 'VOTRE-USER-ID' par votre ID utilisateur
INSERT INTO transactions (
  receiver_id,
  amount,
  currency,
  type,
  status,
  transaction_ref,
  fee,
  total_amount,
  description
) VALUES (
  'VOTRE-USER-ID'::uuid,
  1000,
  'XAF',
  'deposit',
  'pending',
  'TEST-' || now()::text,
  15,
  1015,
  'Test deposit'
);
```

**Résultat attendu :** La transaction est créée sans erreur

## ❌ Erreurs Courantes

### Erreur : "relation already exists"
**Cause :** La table existe déjà
**Solution :** C'est normal, la migration utilise `CREATE TABLE IF NOT EXISTS`, donc elle ignore les tables existantes. Vous pouvez continuer.

### Erreur : "permission denied"
**Cause :** Vous n'avez pas les permissions nécessaires
**Solution :** Assurez-vous d'être connecté en tant qu'administrateur du projet Supabase

### Erreur : "syntax error"
**Cause :** Erreur de copier-coller ou de formatage
**Solution :** Vérifiez que vous avez copié tout le contenu du fichier SQL sans modification

### Erreur : "function already exists"
**Cause :** La fonction existe déjà
**Solution :** C'est normal, la migration utilise `CREATE OR REPLACE FUNCTION`, donc elle remplace les fonctions existantes.

## 📝 Notes Importantes

1. **Ordre d'exécution** : Les migrations doivent être exécutées dans l'ordre (1, 2, 3)
2. **Ne pas modifier** : Ne modifiez pas le contenu des fichiers SQL avant de les exécuter
3. **Sauvegarde** : Il est recommandé de faire une sauvegarde de votre base de données avant d'exécuter les migrations
4. **Environnement** : Assurez-vous d'exécuter les migrations sur le bon environnement (dev/staging/prod)

## 🚀 Après l'Exécution

Une fois les migrations exécutées :

1. **Rafraîchissez l'application** dans votre navigateur
2. **Essayez de recharger** votre portefeuille
3. **Vérifiez les logs** dans la console du navigateur (F12) pour voir si les erreurs ont disparu

## 🆘 Support

Si vous rencontrez des problèmes :

1. Vérifiez les logs dans Supabase Dashboard → Logs
2. Vérifiez la console du navigateur (F12)
3. Consultez `DEBUG_DEPOSIT_ERROR.md` pour plus de détails
4. Vérifiez que toutes les migrations ont été exécutées avec succès

## ✅ Checklist

- [ ] Migration 1 exécutée (`20250116000000_create_complete_schema.sql`)
- [ ] Migration 2 exécutée (`20250116000001_create_functions_and_views.sql`)
- [ ] Migration 3 exécutée (`20250116000002_fix_transactions_rls_policies.sql`)
- [ ] Vérification que la table `transactions` existe
- [ ] Vérification des politiques RLS
- [ ] Test d'insertion réussi
- [ ] Application rafraîchie
- [ ] Test de rechargement réussi

Une fois toutes les cases cochées, l'erreur devrait être résolue ! 🎉

