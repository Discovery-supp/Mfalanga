# ⚠️ IMPORTANT : Migrations SQL Requises

## Erreur Actuelle
```
Could not find the table 'public.transactions' in the schema cache
```

## ✅ Solution Rapide

**Les migrations SQL doivent être exécutées dans Supabase pour que l'application fonctionne.**

### Étapes Rapides (5 minutes)

1. **Ouvrez Supabase Dashboard**
   - https://supabase.com/dashboard
   - Sélectionnez votre projet

2. **Allez dans SQL Editor**
   - Menu de gauche → SQL Editor
   - Cliquez sur "New query"

3. **Exécutez les 3 migrations** (dans l'ordre) :
   - `supabase/migrations/20250116000000_create_complete_schema.sql`
   - `supabase/migrations/20250116000001_create_functions_and_views.sql`
   - `supabase/migrations/20250116000002_fix_transactions_rls_policies.sql`

4. **Pour chaque migration :**
   - Ouvrez le fichier SQL
   - Copiez tout le contenu (Ctrl+A, Ctrl+C)
   - Collez dans SQL Editor (Ctrl+V)
   - Cliquez sur "Run" (ou Ctrl+Enter)

### Guide Complet

Consultez **`GUIDE_MIGRATIONS_SUPABASE.md`** pour :
- Instructions détaillées pas à pas
- Vérifications à effectuer
- Résolution des erreurs courantes
- Checklist complète

### Fichiers de Migration

Les fichiers de migration se trouvent dans :
```
supabase/migrations/
├── 20250116000000_create_complete_schema.sql
├── 20250116000001_create_functions_and_views.sql
└── 20250116000002_fix_transactions_rls_policies.sql
```

### Après l'Exécution

Une fois les migrations exécutées :
1. ✅ Rafraîchissez l'application
2. ✅ L'erreur devrait disparaître
3. ✅ Les fonctionnalités (rechargement, envoi, etc.) devraient fonctionner

### 🆘 Besoin d'Aide ?

- Consultez `GUIDE_MIGRATIONS_SUPABASE.md` pour le guide complet
- Consultez `DEBUG_DEPOSIT_ERROR.md` pour le débogage
- Consultez `SOLUTION_ERREUR_RECHARGEMENT.md` pour les solutions rapides

## ⚡ Quick Start

```sql
-- 1. Exécutez cette migration
-- Fichier: 20250116000000_create_complete_schema.sql

-- 2. Exécutez cette migration
-- Fichier: 20250116000001_create_functions_and_views.sql

-- 3. Exécutez cette migration
-- Fichier: 20250116000002_fix_transactions_rls_policies.sql
```

C'est tout ! 🚀

