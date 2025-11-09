-- ============================================
-- SCRIPT RAPIDE : Créer un Compte Super Admin
-- ============================================
-- 
-- INSTRUCTIONS :
-- 1. Créez d'abord l'utilisateur dans Supabase Auth (Dashboard → Authentication → Users)
-- 2. Copiez l'ID de l'utilisateur créé
-- 3. Remplacez 'VOTRE-USER-ID' ci-dessous par cet ID
-- 4. Exécutez ce script dans SQL Editor
-- ============================================

-- ⚠️ REMPLACEZ 'VOTRE-USER-ID' PAR L'ID DE L'UTILISATEUR CRÉÉ DANS AUTH
-- Exemple : 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'

SELECT create_super_admin(
  'VOTRE-USER-ID'::uuid,        -- ⚠️ À REMPLACER
  'admin@mfalanga.com',         -- Votre email
  'Administrateur Principal'    -- Votre nom
);

-- ============================================
-- VÉRIFICATION
-- ============================================

-- Vérifier que le super admin a été créé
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

-- ============================================
-- INFORMATIONS DE CONNEXION
-- ============================================
-- 
-- Email : admin@mfalanga.com (ou celui que vous avez utilisé)
-- Password : Celui que vous avez défini lors de la création dans Auth
-- 
-- Après connexion, le bouton "Admin" apparaîtra dans le header
-- Accédez au dashboard via : http://localhost:5173/admin
-- ============================================

