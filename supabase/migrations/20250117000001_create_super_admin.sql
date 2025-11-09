/*
  # Création du Compte Super Admin
  
  Cette migration crée un compte super admin pour l'application MFALANGA.
  
  IMPORTANT: Remplacez les valeurs suivantes par vos propres identifiants :
  - email: votre email
  - password: votre mot de passe (sera hashé automatiquement)
  - full_name: votre nom complet
*/

-- ============================================
-- 1. Créer l'utilisateur dans auth.users
-- ============================================

-- Note: Cette partie doit être exécutée manuellement dans Supabase Auth
-- ou via l'API Supabase car on ne peut pas créer directement dans auth.users via SQL

-- Pour créer le super admin, utilisez l'une des méthodes suivantes :

-- MÉTHODE 1: Via Supabase Dashboard
-- 1. Allez dans Authentication > Users
-- 2. Cliquez sur "Add user" > "Create new user"
-- 3. Entrez l'email et le mot de passe
-- 4. Notez l'ID de l'utilisateur créé

-- MÉTHODE 2: Via SQL (après création dans Auth)
-- Remplacez 'VOTRE-USER-ID-AUTH' par l'ID de l'utilisateur créé dans auth.users

-- ============================================
-- 2. Insérer dans admin_users
-- ============================================

-- IMPORTANT: Remplacez 'VOTRE-USER-ID-AUTH' par l'ID de l'utilisateur créé dans auth.users
-- Vous pouvez obtenir cet ID depuis Supabase Dashboard > Authentication > Users

DO $$
DECLARE
  v_admin_id uuid;
  v_auth_user_id uuid := 'VOTRE-USER-ID-AUTH'::uuid; -- ⚠️ À REMPLACER
BEGIN
  -- Vérifier si l'utilisateur existe déjà
  SELECT id INTO v_admin_id
  FROM admin_users
  WHERE email = 'admin@mfalanga.com'; -- ⚠️ À REMPLACER avec votre email

  IF v_admin_id IS NULL THEN
    -- Créer le super admin
    INSERT INTO admin_users (
      id,
      email,
      full_name,
      role,
      permissions,
      is_active
    ) VALUES (
      v_auth_user_id, -- L'ID de l'utilisateur dans auth.users
      'admin@mfalanga.com', -- ⚠️ À REMPLACER avec votre email
      'Super Administrateur', -- ⚠️ À REMPLACER avec votre nom
      'super_admin',
      '{"all": true}'::jsonb, -- Permissions complètes
      true
    );
    
    RAISE NOTICE '✅ Super admin créé avec succès !';
    RAISE NOTICE 'Email: admin@mfalanga.com';
    RAISE NOTICE 'Role: super_admin';
  ELSE
    RAISE NOTICE '⚠️ Le super admin existe déjà.';
  END IF;
END $$;

-- ============================================
-- 3. Fonction helper pour créer un super admin
-- ============================================

CREATE OR REPLACE FUNCTION create_super_admin(
  p_auth_user_id uuid,
  p_email text,
  p_full_name text
)
RETURNS uuid AS $$
DECLARE
  v_admin_id uuid;
BEGIN
  -- Vérifier si l'admin existe déjà
  SELECT id INTO v_admin_id
  FROM admin_users
  WHERE email = p_email;

  IF v_admin_id IS NULL THEN
    INSERT INTO admin_users (
      id,
      email,
      full_name,
      role,
      permissions,
      is_active
    ) VALUES (
      p_auth_user_id,
      p_email,
      p_full_name,
      'super_admin',
      '{"all": true}'::jsonb,
      true
    )
    RETURNING id INTO v_admin_id;
    
    RAISE NOTICE 'Super admin créé: %', p_email;
  ELSE
    RAISE NOTICE 'Super admin existe déjà: %', p_email;
  END IF;

  RETURN v_admin_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================
-- 4. Instructions pour créer le super admin
-- ============================================

COMMENT ON FUNCTION create_super_admin IS 
'Fonction pour créer un super admin. Utilisation: SELECT create_super_admin(''auth-user-id'', ''email@example.com'', ''Nom Complet'');';

-- ============================================
-- INSTRUCTIONS D'UTILISATION
-- ============================================

/*
ÉTAPE 1: Créer l'utilisateur dans Supabase Auth

Option A - Via Dashboard:
1. Allez dans Supabase Dashboard > Authentication > Users
2. Cliquez sur "Add user" > "Create new user"
3. Entrez:
   - Email: votre-email@example.com
   - Password: votre-mot-de-passe-securise
4. Cliquez sur "Create user"
5. Copiez l'ID de l'utilisateur (UUID)

Option B - Via SQL (si vous avez les permissions):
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
  gen_random_uuid(),
  'authenticated',
  'authenticated',
  'admin@mfalanga.com',
  crypt('VotreMotDePasse', gen_salt('bf')),
  now(),
  now(),
  now(),
  '{"provider":"email","providers":["email"]}',
  '{}',
  false,
  '',
  ''
);

ÉTAPE 2: Créer le super admin dans admin_users

Remplacez 'VOTRE-USER-ID-AUTH' dans le script ci-dessus par l'ID obtenu à l'étape 1,
puis exécutez le script.

OU utilisez la fonction:
SELECT create_super_admin(
  'VOTRE-USER-ID-AUTH'::uuid,
  'admin@mfalanga.com',
  'Super Administrateur'
);

ÉTAPE 3: Vérifier

SELECT * FROM admin_users WHERE role = 'super_admin';
*/

