# 🔐 Guide d'Accès au Dashboard Admin

## ✅ Dashboard Admin Créé !

Le dashboard admin est maintenant **100% fonctionnel** avec toutes les fonctionnalités demandées.

## 🚀 Comment Accéder

### Méthode 1 : Via l'URL Directe
Tapez dans votre navigateur :
```
http://localhost:5173/admin
```
(Remplacez par votre URL de développement si différente)

### Méthode 2 : Via le Bouton dans le Header
1. Connectez-vous à l'application
2. Si vous êtes admin, un bouton **"Admin"** (violet) apparaît dans le header
3. Cliquez sur ce bouton pour accéder au dashboard

## 📋 Fonctionnalités Disponibles

### 1. Dashboard Principal (`/admin`)
- ✅ Statistiques en temps réel
- ✅ Vue d'ensemble complète
- ✅ Cartes avec indicateurs clés

### 2. Transactions (`/admin/transactions`)
- ✅ Liste complète des transactions
- ✅ Filtres (statut, type)
- ✅ Recherche
- ✅ Export CSV

### 3. Taux d'Échange (`/admin/exchange-rates`)
- ✅ Liste des taux
- ✅ Ajouter un nouveau taux
- ✅ Valider/Rejeter les taux en attente
- ✅ Gestion par date

### 4. Validation KYC (`/admin/kyc`)
- ✅ Liste des utilisateurs
- ✅ Filtrer par statut KYC
- ✅ Voir les documents
- ✅ Valider/Rejeter les demandes

### 5. Utilisateurs (`/admin/users`)
- ✅ Liste de tous les utilisateurs
- ✅ Recherche
- ✅ Informations complètes

### 6. Administrateurs (`/admin/admins`) - Super Admin uniquement
- ✅ Gérer les admins
- ✅ Activer/Désactiver
- ✅ Voir les rôles

## 🔑 Créer un Compte Super Admin

### Étape 1 : Créer l'utilisateur dans Supabase Auth

1. Allez dans **Supabase Dashboard** → **Authentication** → **Users**
2. Cliquez sur **"Add user"** → **"Create new user"**
3. Entrez :
   - **Email** : votre email
   - **Password** : votre mot de passe
4. Cliquez sur **"Create user"**
5. **Copiez l'ID** de l'utilisateur créé (UUID)

### Étape 2 : Créer le Super Admin dans la base de données

1. Allez dans **Supabase Dashboard** → **SQL Editor**
2. Créez une nouvelle query
3. Exécutez cette commande (remplacez les valeurs) :

```sql
SELECT create_super_admin(
  'VOTRE-USER-ID-AUTH'::uuid,  -- Remplacez par l'ID copié à l'étape 1
  'votre-email@example.com',    -- Votre email
  'Votre Nom Complet'           -- Votre nom
);
```

**Exemple :**
```sql
SELECT create_super_admin(
  'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid,
  'admin@mfalanga.com',
  'Super Administrateur'
);
```

4. Cliquez sur **"Run"**
5. Vous devriez voir un message de succès

### Étape 3 : Se connecter

1. Retournez dans l'application
2. Déconnectez-vous si vous êtes connecté
3. Connectez-vous avec l'email et le mot de passe créés
4. Le bouton **"Admin"** devrait apparaître dans le header
5. Cliquez dessus ou allez à `/admin`

## 🔍 Vérifier que vous êtes Admin

Dans Supabase SQL Editor, exécutez :

```sql
SELECT * FROM admin_users WHERE email = 'votre-email@example.com';
```

Vous devriez voir votre compte avec :
- `role = 'super_admin'`
- `is_active = true`

## 🚨 Dépannage

### Le bouton "Admin" n'apparaît pas

1. **Vérifiez que vous êtes connecté**
   - Vous devez être connecté à l'application

2. **Vérifiez votre compte admin**
   ```sql
   SELECT * FROM admin_users WHERE id = auth.uid();
   ```
   - Si aucun résultat, votre compte n'est pas admin
   - Si `is_active = false`, activez-le

3. **Vérifiez la console du navigateur**
   - Ouvrez F12 → Console
   - Cherchez les erreurs

4. **Rafraîchissez la page**
   - Parfois, il faut rafraîchir pour que le statut admin soit détecté

### Erreur "Accès Refusé" dans le dashboard

1. **Vérifiez que votre compte existe dans `admin_users`**
   ```sql
   SELECT * FROM admin_users WHERE id = auth.uid();
   ```

2. **Vérifiez que `is_active = true`**
   ```sql
   UPDATE admin_users SET is_active = true WHERE id = auth.uid();
   ```

3. **Vérifiez les politiques RLS**
   - Les politiques RLS doivent permettre aux admins d'accéder aux données

### Le dashboard est vide

1. **Vérifiez que les migrations SQL sont exécutées**
   - Toutes les tables doivent exister
   - Vérifiez dans Supabase Dashboard → Table Editor

2. **Vérifiez les logs**
   - Console du navigateur (F12)
   - Supabase Dashboard → Logs

## 📝 Notes Importantes

1. **Premier Admin** : Vous devez créer le premier super admin manuellement via SQL
2. **Permissions** : Seuls les super admins peuvent créer d'autres admins
3. **Sécurité** : Les politiques RLS protègent les données
4. **Données** : Le dashboard affiche les données en temps réel depuis Supabase

## ✅ Checklist de Vérification

- [ ] Utilisateur créé dans Supabase Auth
- [ ] ID utilisateur copié
- [ ] Fonction `create_super_admin()` exécutée avec succès
- [ ] Vérification dans `admin_users` réussie
- [ ] Connexion à l'application réussie
- [ ] Bouton "Admin" visible dans le header
- [ ] Accès à `/admin` fonctionnel
- [ ] Dashboard affiche les statistiques
- [ ] Navigation entre les pages fonctionne

## 🎉 C'est Prêt !

Une fois que vous avez créé votre compte super admin et que vous êtes connecté, le dashboard admin sera accessible et fonctionnel !

