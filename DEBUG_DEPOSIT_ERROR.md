# 🔧 Débogage de l'Erreur de Rechargement

## Problème
Erreur "Erreur lors du rechargement" lors de la tentative de rechargement du portefeuille.

## Causes Possibles

### 1. Migrations SQL Non Exécutées
La table `transactions` ou `users_profile` n'existe pas encore dans Supabase.

**Solution :**
- Exécutez les migrations SQL dans Supabase Dashboard → SQL Editor :
  1. `20250116000000_create_complete_schema.sql`
  2. `20250116000001_create_functions_and_views.sql`
  3. `20250116000002_fix_transactions_rls_policies.sql`

### 2. Politiques RLS Bloquantes
Les politiques RLS (Row Level Security) empêchent l'insertion de transactions.

**Solution :**
- Exécutez la migration `20250116000002_fix_transactions_rls_policies.sql`
- Vérifiez que les politiques RLS sont correctement configurées

### 3. Structure de Table Incompatible
La structure de la table `transactions` ne correspond pas à ce que le code attend.

**Vérification :**
```sql
-- Vérifier la structure de la table
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'transactions';
```

### 4. Utilisateur Non Lié à auth.users
L'utilisateur dans `users_profile` n'est pas lié à `auth.users`.

**Vérification :**
```sql
-- Vérifier si l'utilisateur existe dans users_profile
SELECT * FROM users_profile WHERE id = auth.uid();
```

### 5. Colonnes Manquantes
Certaines colonnes requises n'existent pas dans la table.

**Vérification :**
- `receiver_id` doit exister et être de type `uuid`
- `amount` doit exister et être de type `numeric`
- `type` doit exister et être de type `text`
- `status` doit exister et être de type `text`
- `transaction_ref` doit exister et être de type `text` avec contrainte UNIQUE

## Solutions

### Solution 1 : Exécuter les Migrations
1. Ouvrez Supabase Dashboard
2. Allez dans SQL Editor
3. Exécutez les migrations dans l'ordre :
   - `20250116000000_create_complete_schema.sql`
   - `20250116000001_create_functions_and_views.sql`
   - `20250116000002_fix_transactions_rls_policies.sql`

### Solution 2 : Vérifier les Politiques RLS
```sql
-- Vérifier les politiques RLS sur transactions
SELECT * FROM pg_policies WHERE tablename = 'transactions';

-- Si aucune politique INSERT n'existe, exécutez :
-- (Voir migration 20250116000002_fix_transactions_rls_policies.sql)
```

### Solution 3 : Vérifier la Structure de la Table
```sql
-- Vérifier que la table transactions existe
SELECT EXISTS (
  SELECT FROM information_schema.tables 
  WHERE table_schema = 'public' 
  AND table_name = 'transactions'
);

-- Vérifier les colonnes
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'transactions'
ORDER BY ordinal_position;
```

### Solution 4 : Vérifier l'Utilisateur
```sql
-- Vérifier que l'utilisateur connecté existe dans users_profile
SELECT * FROM users_profile WHERE id = auth.uid();

-- Si l'utilisateur n'existe pas, créez-le :
INSERT INTO users_profile (id, email, phone_number, full_name)
VALUES (auth.uid(), 'user@example.com', '+243840975949', 'User Name');
```

### Solution 5 : Tester l'Insertion Manuellement
```sql
-- Tester l'insertion d'une transaction de test
INSERT INTO transactions (
  receiver_id,
  amount,
  currency,
  type,
  status,
  transaction_ref,
  commission,
  fee,
  total_amount,
  description
) VALUES (
  auth.uid(),
  1000,
  'XAF',
  'deposit',
  'pending',
  'TEST-' || now()::text,
  0,
  15,
  1015,
  'Test deposit'
);
```

## Messages d'Erreur Communs

### "column does not exist"
**Cause :** La colonne n'existe pas dans la table.
**Solution :** Exécutez la migration `20250116000000_create_complete_schema.sql`

### "permission denied for table transactions"
**Cause :** Les politiques RLS bloquent l'insertion.
**Solution :** Exécutez la migration `20250116000002_fix_transactions_rls_policies.sql`

### "new row violates row-level security policy"
**Cause :** La politique RLS ne permet pas cette insertion.
**Solution :** Vérifiez que `receiver_id = auth.uid()` pour les dépôts

### "duplicate key value violates unique constraint"
**Cause :** La référence de transaction existe déjà.
**Solution :** Le code génère automatiquement une nouvelle référence, cela ne devrait pas arriver.

## Vérifications dans le Code

### Console du Navigateur
Ouvrez la console du navigateur (F12) et vérifiez les erreurs détaillées :
- Code d'erreur Supabase
- Message d'erreur
- Détails de l'erreur

### Logs Supabase
Vérifiez les logs dans Supabase Dashboard → Logs pour voir les erreurs côté serveur.

## Test Rapide

Pour tester rapidement si tout fonctionne :

1. **Vérifier la connexion :**
   ```javascript
   const { data: { user } } = await supabase.auth.getUser();
   console.log('User:', user);
   ```

2. **Vérifier le profil :**
   ```javascript
   const { data: profile } = await supabase
     .from('users_profile')
     .select('*')
     .eq('id', user.id)
     .single();
   console.log('Profile:', profile);
   ```

3. **Tester l'insertion :**
   ```javascript
   const { data, error } = await supabase
     .from('transactions')
     .insert({
       receiver_id: user.id,
       amount: 1000,
       currency: 'XAF',
       type: 'deposit',
       status: 'pending',
       transaction_ref: 'TEST-' + Date.now(),
       fee: 15,
       total_amount: 1015,
       description: 'Test'
     });
   console.log('Result:', data, error);
   ```

## Prochaines Étapes

1. Exécutez les migrations SQL
2. Vérifiez les politiques RLS
3. Testez l'insertion manuellement
4. Vérifiez les logs dans la console du navigateur
5. Vérifiez les logs dans Supabase Dashboard

Si le problème persiste, vérifiez :
- Les variables d'environnement Supabase
- La connexion à Supabase
- Les permissions de l'utilisateur
- La structure de la base de données

