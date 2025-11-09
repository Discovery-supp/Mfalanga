# 🔧 Solution Rapide - Erreur de Rechargement

## Problème
Vous voyez l'erreur "Erreur lors du rechargement" lors de la tentative de rechargement.

## Solution Immédiate

### Étape 1 : Vérifier les Migrations SQL

Les migrations SQL doivent être exécutées dans Supabase pour que l'application fonctionne.

1. **Ouvrez Supabase Dashboard**
   - Allez sur https://supabase.com/dashboard
   - Connectez-vous
   - Sélectionnez votre projet

2. **Allez dans SQL Editor**
   - Cliquez sur "SQL Editor" dans le menu de gauche
   - Cliquez sur "New query"

3. **Exécutez les Migrations (dans l'ordre)**
   
   **Migration 1 : Schéma Complet**
   - Ouvrez le fichier : `supabase/migrations/20250116000000_create_complete_schema.sql`
   - Copiez tout le contenu
   - Collez dans l'éditeur SQL
   - Cliquez sur "Run" (ou Ctrl+Enter)
   
   **Migration 2 : Fonctions et Vues**
   - Créez une nouvelle query
   - Ouvrez le fichier : `supabase/migrations/20250116000001_create_functions_and_views.sql`
   - Copiez tout le contenu
   - Collez dans l'éditeur SQL
   - Cliquez sur "Run"
   
   **Migration 3 : Correction RLS (IMPORTANT)**
   - Créez une nouvelle query
   - Ouvrez le fichier : `supabase/migrations/20250116000002_fix_transactions_rls_policies.sql`
   - Copiez tout le contenu
   - Collez dans l'éditeur SQL
   - Cliquez sur "Run"

### Étape 2 : Vérifier que l'Utilisateur Existe

Vérifiez que votre utilisateur existe dans la table `users_profile` :

```sql
-- Vérifier votre utilisateur
SELECT * FROM users_profile WHERE id = auth.uid();
```

Si aucun résultat, créez votre profil :

```sql
-- Créer votre profil (remplacez les valeurs)
INSERT INTO users_profile (id, email, phone_number, full_name)
VALUES (
  auth.uid(),
  'votre-email@example.com',
  '+243840975949',
  'Votre Nom'
);
```

### Étape 3 : Tester

1. Rafraîchissez la page de l'application
2. Essayez de recharger à nouveau
3. Si l'erreur persiste, vérifiez la console du navigateur (F12) pour plus de détails

## Erreurs Communes et Solutions

### "La table transactions n'existe pas"
→ Exécutez la migration `20250116000000_create_complete_schema.sql`

### "Permission refusée" ou "RLS policy"
→ Exécutez la migration `20250116000002_fix_transactions_rls_policies.sql`

### "Utilisateur non trouvé"
→ Créez votre profil dans la table `users_profile` (voir Étape 2)

## Vérification Rapide

Pour vérifier rapidement si tout est configuré :

```sql
-- Vérifier que la table transactions existe
SELECT EXISTS (
  SELECT FROM information_schema.tables 
  WHERE table_schema = 'public' 
  AND table_name = 'transactions'
);

-- Vérifier les politiques RLS
SELECT * FROM pg_policies WHERE tablename = 'transactions';

-- Vérifier votre utilisateur
SELECT * FROM users_profile WHERE id = auth.uid();
```

## Support

Si le problème persiste après avoir exécuté les migrations :
1. Vérifiez les logs dans Supabase Dashboard → Logs
2. Vérifiez la console du navigateur (F12)
3. Consultez `DEBUG_DEPOSIT_ERROR.md` pour plus de détails

