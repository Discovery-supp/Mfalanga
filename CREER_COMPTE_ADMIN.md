# 🔐 Créer un Compte Admin - Guide Rapide

## 🚀 Méthode la Plus Simple

### Étape 1 : Créer l'utilisateur dans Supabase Auth

1. **Ouvrez Supabase Dashboard**
   - Allez sur https://supabase.com/dashboard
   - Sélectionnez votre projet MFALANGA

2. **Allez dans Authentication**
   - Menu de gauche → **Authentication** → **Users**

3. **Créez un nouvel utilisateur**
   - Cliquez sur **"Add user"** → **"Create new user"**
   - **Email** : `admin@mfalanga.com` (ou votre email)
   - **Password** : `Admin123!@#` (ou votre mot de passe sécurisé)
   - Cliquez sur **"Create user"**

4. **Copiez l'ID de l'utilisateur**
   - L'ID est affiché (format UUID, ex: `a1b2c3d4-e5f6-7890-abcd-ef1234567890`)
   - **Copiez cet ID**, vous en aurez besoin

### Étape 2 : Créer le Super Admin dans la base de données

1. **Ouvrez SQL Editor**
   - Menu de gauche → **SQL Editor**
   - Cliquez sur **"New query"**

2. **Exécutez cette commande** (remplacez `VOTRE-USER-ID` par l'ID copié) :

```sql
SELECT create_super_admin(
  'VOTRE-USER-ID'::uuid,
  'admin@mfalanga.com',
  'Administrateur Principal'
);
```

**Exemple complet :**
```sql
SELECT create_super_admin(
  'a1b2c3d4-e5f6-7890-abcd-ef1234567890'::uuid,
  'admin@mfalanga.com',
  'Administrateur Principal'
);
```

3. **Cliquez sur "Run"**
   - Vous devriez voir un message de succès

### Étape 3 : Se connecter

1. **Retournez dans l'application**
   - Allez sur http://localhost:5173 (ou votre URL)

2. **Connectez-vous**
   - Email : `admin@mfalanga.com`
   - Password : `Admin123!@#` (ou celui que vous avez choisi)

3. **Accédez au dashboard admin**
   - Le bouton **"Admin"** (violet) apparaît dans le header
   - Cliquez dessus ou allez à `/admin`

## ✅ Vérification

Pour vérifier que le compte admin a été créé :

```sql
SELECT * FROM admin_users WHERE email = 'admin@mfalanga.com';
```

Vous devriez voir :
- `role = 'super_admin'`
- `is_active = true`
- Votre email et nom

## 🔑 Identifiants par Défaut

Si vous utilisez les identifiants par défaut :
- **Email** : `admin@mfalanga.com`
- **Password** : `Admin123!@#`

⚠️ **Important** : Changez le mot de passe après la première connexion !

## 🆘 Si ça ne fonctionne pas

### Erreur : "function create_super_admin does not exist"
→ Exécutez d'abord la migration `20250117000001_create_super_admin.sql`

### Erreur : "duplicate key value violates unique constraint"
→ Le compte admin existe déjà. Vérifiez avec :
```sql
SELECT * FROM admin_users WHERE email = 'admin@mfalanga.com';
```

### Le bouton "Admin" n'apparaît pas
1. Vérifiez que vous êtes connecté
2. Vérifiez que votre compte existe dans `admin_users`
3. Rafraîchissez la page
4. Vérifiez la console du navigateur (F12)

## 📝 Script Complet (Copier-Coller)

Si vous préférez, voici un script complet à exécuter :

```sql
-- 1. Créez d'abord l'utilisateur dans Supabase Auth (via Dashboard)
-- 2. Remplacez 'VOTRE-USER-ID' par l'ID de l'utilisateur créé
-- 3. Exécutez ce script

SELECT create_super_admin(
  'VOTRE-USER-ID'::uuid,  -- ⚠️ À REMPLACER
  'admin@mfalanga.com',   -- ⚠️ Changez si vous voulez un autre email
  'Administrateur Principal'
);

-- Vérification
SELECT * FROM admin_users WHERE role = 'super_admin';
```

## 🎉 C'est Tout !

Une fois ces étapes terminées, vous aurez un compte super admin fonctionnel et pourrez accéder au dashboard admin !

