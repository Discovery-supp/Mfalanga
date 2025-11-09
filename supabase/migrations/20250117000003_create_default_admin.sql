/*
  # Créer un Compte Admin par Défaut
  
  Ce script crée un compte admin par défaut pour l'application MFALANGA.
  
  IMPORTANT: 
  1. Vous devez d'abord créer l'utilisateur dans Supabase Auth
  2. Puis exécuter ce script avec l'ID de l'utilisateur créé
  
  OU utilisez la méthode automatique ci-dessous (nécessite les permissions)
*/

-- ============================================
-- MÉTHODE 1 : Création Manuelle (Recommandée)
-- ============================================

/*
ÉTAPE 1 : Créer l'utilisateur dans Supabase Auth

1. Allez dans Supabase Dashboard → Authentication → Users
2. Cliquez sur "Add user" → "Create new user"
3. Entrez :
   - Email: admin@mfalanga.com (ou votre email)
   - Password: Admin123!@# (ou votre mot de passe)
4. Cliquez sur "Create user"
5. COPIEZ L'ID de l'utilisateur créé (UUID)

ÉTAPE 2 : Exécuter cette commande (remplacez VOTRE-USER-ID)

SELECT create_super_admin(
  'VOTRE-USER-ID'::uuid,
  'admin@mfalanga.com',
  'Administrateur Principal'
);
*/

-- ============================================
-- MÉTHODE 2 : Script Automatique (Si vous avez les permissions)
-- ============================================

-- Créer l'utilisateur dans auth.users (nécessite les permissions)
-- Note: Cette méthode peut ne pas fonctionner selon vos permissions Supabase

DO $$
DECLARE
  v_user_id uuid;
  v_email text := 'admin@mfalanga.com';
  v_password text := 'Admin123!@#';
  v_encrypted_password text;
BEGIN
  -- Générer un ID utilisateur
  v_user_id := gen_random_uuid();
  
  -- Hasher le mot de passe (nécessite l'extension pgcrypto)
  v_encrypted_password := crypt(v_password, gen_salt('bf'));
  
  -- Insérer dans auth.users (peut échouer si vous n'avez pas les permissions)
  BEGIN
    INSERT INTO auth.users (
      instance_id,
      id,
      aud,
      role,
      email,
      encrypted_password,
      email_confirmed_at,
      created_at,
      updated_at,
      raw_app_meta_data,
      raw_user_meta_data,
      is_super_admin,
      confirmation_token,
      recovery_token
    ) VALUES (
      '00000000-0000-0000-0000-000000000000',
      v_user_id,
      'authenticated',
      'authenticated',
      v_email,
      v_encrypted_password,
      now(),
      now(),
      now(),
      '{"provider":"email","providers":["email"]}',
      '{}',
      false,
      '',
      ''
    );
    
    RAISE NOTICE 'Utilisateur créé dans auth.users avec ID: %', v_user_id;
  EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Impossible de créer l''utilisateur dans auth.users. Utilisez la méthode manuelle.';
    RAISE NOTICE 'Erreur: %', SQLERRM;
    RETURN;
  END;
  
  -- Créer le super admin dans admin_users
  INSERT INTO admin_users (
    id,
    email,
    full_name,
    role,
    permissions,
    is_active
  ) VALUES (
    v_user_id,
    v_email,
    'Administrateur Principal',
    'super_admin',
    '{"all": true}'::jsonb,
    true
  )
  ON CONFLICT (id) DO UPDATE
  SET 
    role = 'super_admin',
    is_active = true,
    permissions = '{"all": true}'::jsonb;
  
  RAISE NOTICE '✅ Super admin créé avec succès !';
  RAISE NOTICE 'Email: %', v_email;
  RAISE NOTICE 'Password: %', v_password;
  RAISE NOTICE 'ID: %', v_user_id;
  RAISE NOTICE '';
  RAISE NOTICE 'Vous pouvez maintenant vous connecter avec ces identifiants.';
  
END $$;

-- ============================================
-- MÉTHODE 3 : Création Simple (Si l'utilisateur existe déjà)
-- ============================================

-- Si vous avez déjà créé l'utilisateur dans Auth, utilisez cette fonction :
-- Remplacez 'VOTRE-USER-ID' par l'ID de l'utilisateur

/*
SELECT create_super_admin(
  'VOTRE-USER-ID'::uuid,
  'admin@mfalanga.com',
  'Administrateur Principal'
);
*/

-- ============================================
-- VÉRIFICATION
-- ============================================

-- Vérifier que le super admin existe
SELECT 
  id,
  email,
  full_name,
  role,
  is_active,
  created_at
FROM admin_users
WHERE role = 'super_admin'
ORDER BY created_at DESC;

