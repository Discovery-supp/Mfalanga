# 🚀 Instructions Simples - Exécuter les Migrations SQL

## ⚠️ Erreur Actuelle
```
La table "transactions" n'existe pas dans la base de données
```

## ✅ Solution en 3 Étapes (5 minutes)

### Étape 1 : Ouvrir Supabase Dashboard

1. Allez sur **https://supabase.com/dashboard**
2. **Connectez-vous** avec votre compte
3. **Sélectionnez votre projet** MFALANGA

### Étape 2 : Ouvrir SQL Editor

1. Dans le **menu de gauche**, cliquez sur **"SQL Editor"**
2. Cliquez sur **"New query"** (bouton "+" ou "New query")

### Étape 3 : Exécuter la Migration Complète

**Option A : Migration Combinée (Recommandé - Plus Simple)**

1. **Ouvrez le fichier** : `supabase/migrations/ALL_MIGRATIONS_COMBINED.sql`
2. **Sélectionnez tout** le contenu (Ctrl+A)
3. **Copiez** (Ctrl+C)
4. **Dans Supabase SQL Editor**, collez le contenu (Ctrl+V)
5. **Cliquez sur "Run"** (ou appuyez sur Ctrl+Enter)
6. **Attendez** que l'exécution se termine (quelques secondes)
7. **Vérifiez** : Vous devriez voir "Success" et un message de confirmation

**Option B : Migrations Séparées (Si Option A ne fonctionne pas)**

Si vous préférez exécuter les migrations une par une :

1. **Migration 1** : Exécutez `20250116000000_create_complete_schema.sql`
2. **Migration 2** : Exécutez `20250116000001_create_functions_and_views.sql`
3. **Migration 3** : Exécutez `20250116000002_fix_transactions_rls_policies.sql`

Pour chaque migration :
- Ouvrez le fichier
- Copiez tout le contenu
- Collez dans SQL Editor
- Cliquez sur "Run"

## ✅ Vérification

Après l'exécution, vérifiez que tout fonctionne :

### 1. Vérifier que la table existe

Dans SQL Editor, exécutez :

```sql
SELECT EXISTS (
  SELECT FROM information_schema.tables 
  WHERE table_schema = 'public' 
  AND table_name = 'transactions'
);
```

**Résultat attendu :** `true`

### 2. Vérifier les politiques RLS

```sql
SELECT * FROM pg_policies WHERE tablename = 'transactions';
```

**Résultat attendu :** Au moins 3 politiques (SELECT, INSERT, UPDATE)

## 🎉 Après l'Exécution

1. **Rafraîchissez l'application** dans votre navigateur (F5)
2. **Essayez de recharger** votre portefeuille
3. **L'erreur devrait disparaître** ✅

## ❌ Si Vous Avez une Erreur

### Erreur : "relation already exists"
→ **C'est normal !** La migration utilise `IF NOT EXISTS`, donc elle ignore les tables existantes. Vous pouvez continuer.

### Erreur : "permission denied"
→ Assurez-vous d'être connecté en tant qu'**administrateur** du projet Supabase

### Erreur : "syntax error"
→ Vérifiez que vous avez **copié tout le contenu** du fichier SQL sans modification

## 📝 Fichiers de Migration

Les fichiers se trouvent dans :
```
supabase/migrations/
├── ALL_MIGRATIONS_COMBINED.sql          ← Utilisez ce fichier (RECOMMANDÉ)
├── 20250116000000_create_complete_schema.sql
├── 20250116000001_create_functions_and_views.sql
└── 20250116000002_fix_transactions_rls_policies.sql
```

## 🆘 Besoin d'Aide ?

Si vous rencontrez des problèmes :

1. Vérifiez les **logs dans Supabase Dashboard → Logs**
2. Vérifiez la **console du navigateur** (F12)
3. Consultez **`GUIDE_MIGRATIONS_SUPABASE.md`** pour plus de détails

## ✅ Checklist

- [ ] Supabase Dashboard ouvert
- [ ] SQL Editor ouvert
- [ ] Fichier `ALL_MIGRATIONS_COMBINED.sql` copié
- [ ] Migration exécutée avec succès
- [ ] Vérification que la table `transactions` existe
- [ ] Application rafraîchie
- [ ] Test de rechargement réussi

Une fois toutes les cases cochées, l'erreur devrait être résolue ! 🎉

