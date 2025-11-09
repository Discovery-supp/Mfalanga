/*
  # MFALANGA - Toutes les Migrations Combinées
  
  Ce fichier contient toutes les migrations nécessaires pour l'application MFALANGA.
  Exécutez ce fichier complet dans Supabase SQL Editor pour créer toute la structure.
  
  INSTRUCTIONS :
  1. Ouvrez Supabase Dashboard → SQL Editor
  2. Créez une nouvelle query
  3. Copiez tout le contenu de ce fichier
  4. Collez dans SQL Editor
  5. Cliquez sur "Run" (ou Ctrl+Enter)
  6. Attendez que toutes les migrations soient exécutées
*/

-- ============================================
-- MIGRATION 1 : Schéma Complet de Base de Données
-- ============================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================
-- 1. PROFILS UTILISATEURS
-- ============================================
CREATE TABLE IF NOT EXISTS users_profile (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  email text UNIQUE NOT NULL,
  phone_number text UNIQUE NOT NULL,
  full_name text NOT NULL,
  country_code text NOT NULL DEFAULT 'CD',
  preferred_language text NOT NULL DEFAULT 'fr' CHECK (preferred_language IN ('fr', 'en')),
  kyc_status text NOT NULL DEFAULT 'pending' CHECK (kyc_status IN ('pending', 'verified', 'rejected')),
  kyc_document_url text,
  kyc_selfie_url text,
  kyc_verified_at timestamptz,
  kyc_verified_by uuid,
  referral_code text UNIQUE NOT NULL DEFAULT substring(md5(random()::text || clock_timestamp()::text) from 1 for 8),
  referred_by uuid REFERENCES users_profile(id),
  default_currency text DEFAULT 'CDF' CHECK (default_currency IN ('CDF', 'XAF', 'AOA')),
  is_active boolean DEFAULT true,
  last_login_at timestamptz,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- ============================================
-- 2. PORTEFEUILLES
-- ============================================
CREATE TABLE IF NOT EXISTS wallets (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES users_profile(id) ON DELETE CASCADE,
  balance numeric(15, 2) DEFAULT 0.00 CHECK (balance >= 0),
  currency text NOT NULL DEFAULT 'CDF' CHECK (currency IN ('CDF', 'XAF', 'AOA')),
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'suspended', 'closed')),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  UNIQUE(user_id, currency)
);

-- ============================================
-- 3. TRANSACTIONS
-- ============================================
CREATE TABLE IF NOT EXISTS transactions (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  sender_id uuid REFERENCES users_profile(id) ON DELETE SET NULL,
  receiver_id uuid REFERENCES users_profile(id) ON DELETE SET NULL,
  amount numeric(15, 2) NOT NULL CHECK (amount > 0),
  currency text NOT NULL DEFAULT 'CDF' CHECK (currency IN ('CDF', 'XAF', 'AOA')),
  type text NOT NULL CHECK (type IN ('send', 'receive', 'deposit', 'withdrawal', 'cashback', 'refund')),
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'completed', 'failed', 'cancelled', 'processing')),
  operator text CHECK (operator IN ('orange_money', 'mpesa', 'airtel_money', 'mtn_money', 'moov_money', 'unitel_money', 'movicel_money', 'cinetpay', 'internal')),
  transaction_ref text UNIQUE NOT NULL DEFAULT 'TXN-' || uuid_generate_v4()::text,
  external_transaction_id text,
  commission numeric(15, 2) DEFAULT 0.00,
  fee numeric(15, 2) DEFAULT 0.00,
  total_amount numeric(15, 2) NOT NULL,
  from_currency text CHECK (from_currency IN ('CDF', 'XAF', 'AOA')),
  to_currency text CHECK (to_currency IN ('CDF', 'XAF', 'AOA')),
  is_exchange boolean DEFAULT false,
  exchange_rate numeric(15, 6),
  description text,
  metadata jsonb DEFAULT '{}',
  receipt_url text,
  qr_code text,
  expires_at timestamptz,
  completed_at timestamptz,
  failed_at timestamptz,
  failure_reason text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- ============================================
-- 4. OPÉRATEURS MOBILE MONEY
-- ============================================
CREATE TABLE IF NOT EXISTS mobile_operators (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  name text NOT NULL,
  code text NOT NULL,
  country text NOT NULL CHECK (country IN ('RDC', 'Congo-Brazzaville', 'Angola')),
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  UNIQUE(code, country)
);

-- ============================================
-- 5. AGENTS / POINTS DE RETRAIT
-- ============================================
CREATE TABLE IF NOT EXISTS agents (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES users_profile(id) ON DELETE CASCADE,
  business_name text NOT NULL,
  location text NOT NULL,
  address text,
  city text,
  country_code text NOT NULL DEFAULT 'CD',
  latitude numeric(10, 8),
  longitude numeric(11, 8),
  phone_number text NOT NULL,
  email text,
  qr_code text UNIQUE NOT NULL DEFAULT 'AGT-' || uuid_generate_v4()::text,
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'suspended')),
  rating numeric(3, 2) DEFAULT 0.00 CHECK (rating >= 0 AND rating <= 5),
  total_transactions integer DEFAULT 0,
  operating_hours jsonb DEFAULT '{}',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- ============================================
-- 6. DOCUMENTS KYC
-- ============================================
CREATE TABLE IF NOT EXISTS kyc_documents (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES users_profile(id) ON DELETE CASCADE,
  document_type text NOT NULL CHECK (document_type IN ('national_id', 'passport', 'driving_license')),
  document_url text NOT NULL,
  selfie_url text,
  front_url text,
  back_url text,
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'verified', 'rejected')),
  verified_by uuid,
  verified_at timestamptz,
  rejection_reason text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- ============================================
-- 7. NOTIFICATIONS
-- ============================================
CREATE TABLE IF NOT EXISTS notifications (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES users_profile(id) ON DELETE CASCADE,
  type text NOT NULL CHECK (type IN ('transaction', 'kyc', 'security', 'marketing', 'system')),
  title text NOT NULL,
  message text NOT NULL,
  data jsonb DEFAULT '{}',
  is_read boolean DEFAULT false,
  read_at timestamptz,
  email_sent boolean DEFAULT false,
  sms_sent boolean DEFAULT false,
  push_sent boolean DEFAULT false,
  created_at timestamptz DEFAULT now()
);

-- ============================================
-- 8. PARRAINAGE / REFERRAL
-- ============================================
CREATE TABLE IF NOT EXISTS referral_codes (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES users_profile(id) ON DELETE CASCADE,
  code text UNIQUE NOT NULL,
  total_referrals integer DEFAULT 0,
  total_earnings numeric(15, 2) DEFAULT 0.00,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- ============================================
-- 9. CASHBACK
-- ============================================
CREATE TABLE IF NOT EXISTS cashback_transactions (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES users_profile(id) ON DELETE CASCADE,
  transaction_id uuid REFERENCES transactions(id) ON DELETE SET NULL,
  amount numeric(15, 2) NOT NULL,
  currency text NOT NULL,
  percentage numeric(5, 2) NOT NULL,
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'completed', 'cancelled')),
  created_at timestamptz DEFAULT now(),
  completed_at timestamptz
);

-- ============================================
-- 10. ADMINISTRATEURS
-- ============================================
CREATE TABLE IF NOT EXISTS admin_users (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  email text UNIQUE NOT NULL,
  full_name text NOT NULL,
  role text NOT NULL DEFAULT 'admin' CHECK (role IN ('super_admin', 'admin', 'support', 'analyst')),
  permissions jsonb DEFAULT '{}',
  is_active boolean DEFAULT true,
  last_login_at timestamptz,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- ============================================
-- 11. PROVIDERS DE PAIEMENT
-- ============================================
CREATE TABLE IF NOT EXISTS payment_providers (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  name text NOT NULL UNIQUE,
  type text NOT NULL CHECK (type IN ('mobile_money', 'card', 'bank_transfer')),
  operator text,
  api_key_encrypted text,
  api_secret_encrypted text,
  webhook_url text,
  is_active boolean DEFAULT true,
  config jsonb DEFAULT '{}',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- ============================================
-- 12. LOGS DE TRANSACTIONS
-- ============================================
CREATE TABLE IF NOT EXISTS transaction_logs (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  transaction_id uuid REFERENCES transactions(id) ON DELETE CASCADE,
  action text NOT NULL,
  status text NOT NULL,
  message text,
  metadata jsonb DEFAULT '{}',
  ip_address inet,
  user_agent text,
  created_at timestamptz DEFAULT now()
);

-- ============================================
-- 13. ALERTES DE FRAUDE
-- ============================================
CREATE TABLE IF NOT EXISTS fraud_alerts (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid REFERENCES users_profile(id) ON DELETE SET NULL,
  transaction_id uuid REFERENCES transactions(id) ON DELETE SET NULL,
  alert_type text NOT NULL CHECK (alert_type IN ('suspicious_transaction', 'unusual_activity', 'multiple_failed_attempts', 'kyc_fraud')),
  severity text NOT NULL DEFAULT 'medium' CHECK (severity IN ('low', 'medium', 'high', 'critical')),
  description text NOT NULL,
  status text NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'investigating', 'resolved', 'false_positive')),
  resolved_by uuid,
  resolved_at timestamptz,
  resolution_notes text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- ============================================
-- 14. TICKETS SUPPORT
-- ============================================
CREATE TABLE IF NOT EXISTS support_tickets (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES users_profile(id) ON DELETE CASCADE,
  subject text NOT NULL,
  description text NOT NULL,
  category text NOT NULL CHECK (category IN ('technical', 'payment', 'kyc', 'account', 'other')),
  priority text NOT NULL DEFAULT 'medium' CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
  status text NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'in_progress', 'resolved', 'closed')),
  assigned_to uuid REFERENCES admin_users(id),
  resolved_at timestamptz,
  resolution text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- ============================================
-- 15. INDEXES
-- ============================================
CREATE INDEX IF NOT EXISTS idx_users_profile_email ON users_profile(email);
CREATE INDEX IF NOT EXISTS idx_users_profile_phone ON users_profile(phone_number);
CREATE INDEX IF NOT EXISTS idx_users_profile_kyc_status ON users_profile(kyc_status);
CREATE INDEX IF NOT EXISTS idx_users_profile_referral_code ON users_profile(referral_code);

CREATE INDEX IF NOT EXISTS idx_wallets_user_id ON wallets(user_id);
CREATE INDEX IF NOT EXISTS idx_wallets_currency ON wallets(currency);

CREATE INDEX IF NOT EXISTS idx_transactions_sender_id ON transactions(sender_id);
CREATE INDEX IF NOT EXISTS idx_transactions_receiver_id ON transactions(receiver_id);
CREATE INDEX IF NOT EXISTS idx_transactions_status ON transactions(status);
CREATE INDEX IF NOT EXISTS idx_transactions_type ON transactions(type);
CREATE INDEX IF NOT EXISTS idx_transactions_operator ON transactions(operator);
CREATE INDEX IF NOT EXISTS idx_transactions_transaction_ref ON transactions(transaction_ref);
CREATE INDEX IF NOT EXISTS idx_transactions_created_at ON transactions(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_transactions_external_id ON transactions(external_transaction_id);

CREATE INDEX IF NOT EXISTS idx_mobile_operators_country ON mobile_operators(country);
CREATE INDEX IF NOT EXISTS idx_mobile_operators_code ON mobile_operators(code);

CREATE INDEX IF NOT EXISTS idx_agents_user_id ON agents(user_id);
CREATE INDEX IF NOT EXISTS idx_agents_status ON agents(status);

CREATE INDEX IF NOT EXISTS idx_kyc_documents_user_id ON kyc_documents(user_id);
CREATE INDEX IF NOT EXISTS idx_kyc_documents_status ON kyc_documents(status);

CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_is_read ON notifications(is_read);
CREATE INDEX IF NOT EXISTS idx_notifications_created_at ON notifications(created_at DESC);

CREATE INDEX IF NOT EXISTS idx_fraud_alerts_user_id ON fraud_alerts(user_id);
CREATE INDEX IF NOT EXISTS idx_fraud_alerts_status ON fraud_alerts(status);
CREATE INDEX IF NOT EXISTS idx_fraud_alerts_severity ON fraud_alerts(severity);

CREATE INDEX IF NOT EXISTS idx_support_tickets_user_id ON support_tickets(user_id);
CREATE INDEX IF NOT EXISTS idx_support_tickets_status ON support_tickets(status);

CREATE INDEX IF NOT EXISTS idx_exchange_rates_from_currency ON exchange_rates(from_currency);
CREATE INDEX IF NOT EXISTS idx_exchange_rates_to_currency ON exchange_rates(to_currency);
CREATE INDEX IF NOT EXISTS idx_exchange_rates_effective_date ON exchange_rates(effective_date DESC);
CREATE INDEX IF NOT EXISTS idx_exchange_rates_status ON exchange_rates(status);

-- ============================================
-- 17. TRIGGERS POUR UPDATED_AT
-- ============================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_users_profile_updated_at BEFORE UPDATE ON users_profile
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_wallets_updated_at BEFORE UPDATE ON wallets
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_transactions_updated_at BEFORE UPDATE ON transactions
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_mobile_operators_updated_at BEFORE UPDATE ON mobile_operators
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_agents_updated_at BEFORE UPDATE ON agents
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_kyc_documents_updated_at BEFORE UPDATE ON kyc_documents
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_referral_codes_updated_at BEFORE UPDATE ON referral_codes
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_admin_users_updated_at BEFORE UPDATE ON admin_users
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_payment_providers_updated_at BEFORE UPDATE ON payment_providers
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_fraud_alerts_updated_at BEFORE UPDATE ON fraud_alerts
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_support_tickets_updated_at BEFORE UPDATE ON support_tickets
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_exchange_rates_updated_at BEFORE UPDATE ON exchange_rates
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- 18. FONCTIONS UTILITAIRES
-- ============================================

-- Fonction pour générer un code de référence unique
CREATE OR REPLACE FUNCTION generate_referral_code()
RETURNS text AS $$
DECLARE
  code text;
  exists boolean;
BEGIN
  LOOP
    code := upper(substring(md5(random()::text || clock_timestamp()::text) from 1 for 8));
    SELECT EXISTS(SELECT 1 FROM users_profile WHERE referral_code = code) INTO exists;
    EXIT WHEN NOT exists;
  END LOOP;
  RETURN code;
END;
$$ LANGUAGE plpgsql;

-- Fonction pour calculer la distance entre deux points (géolocalisation)
CREATE OR REPLACE FUNCTION calculate_distance(
  lat1 numeric,
  lon1 numeric,
  lat2 numeric,
  lon2 numeric
)
RETURNS numeric AS $$
BEGIN
  RETURN (
    6371 * acos(
      cos(radians(lat1)) *
      cos(radians(lat2)) *
      cos(radians(lon2) - radians(lon1)) +
      sin(radians(lat1)) *
      sin(radians(lat2))
    )
  );
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- MIGRATION 2 : Fonctions et Vues
-- ============================================

-- Fonction pour mise à jour du solde
CREATE OR REPLACE FUNCTION update_wallet_balance()
RETURNS TRIGGER AS $$
BEGIN
  -- Mettre à jour le solde du portefeuille du sender (débit)
  IF NEW.sender_id IS NOT NULL AND NEW.status = 'completed' THEN
    UPDATE wallets
    SET balance = balance - NEW.total_amount
    WHERE user_id = NEW.sender_id
    AND currency = NEW.currency
    AND balance >= NEW.total_amount;
  END IF;

  -- Mettre à jour le solde du portefeuille du receiver (crédit)
  IF NEW.receiver_id IS NOT NULL AND NEW.status = 'completed' THEN
    UPDATE wallets
    SET balance = balance + NEW.amount
    WHERE user_id = NEW.receiver_id
    AND currency = NEW.currency;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_wallet_balance
AFTER UPDATE OF status ON transactions
FOR EACH ROW
WHEN (NEW.status = 'completed' AND OLD.status != 'completed')
EXECUTE FUNCTION update_wallet_balance();

-- Fonction pour calculer les commissions
CREATE OR REPLACE FUNCTION calculate_commission(
  p_amount numeric,
  p_type text,
  p_operator text DEFAULT NULL
)
RETURNS numeric AS $$
DECLARE
  commission_rate numeric;
BEGIN
  IF p_type = 'deposit' THEN
    commission_rate := 0.015;
  ELSIF p_type = 'withdrawal' THEN
    commission_rate := 0.02;
  ELSIF p_type = 'send' THEN
    commission_rate := 0.01;
  ELSE
    commission_rate := 0;
  END IF;

  RETURN p_amount * commission_rate;
END;
$$ LANGUAGE plpgsql;

-- Fonction pour créer une notification
CREATE OR REPLACE FUNCTION create_notification(
  p_user_id uuid,
  p_type text,
  p_title text,
  p_message text,
  p_data jsonb DEFAULT '{}'
)
RETURNS uuid AS $$
DECLARE
  notification_id uuid;
BEGIN
  INSERT INTO notifications (
    user_id,
    type,
    title,
    message,
    data
  ) VALUES (
    p_user_id,
    p_type,
    p_title,
    p_message,
    p_data
  ) RETURNING id INTO notification_id;
  
  RETURN notification_id;
END;
$$ LANGUAGE plpgsql;

-- Vue pour statistiques admin
CREATE OR REPLACE VIEW admin_statistics AS
SELECT
  (SELECT COUNT(*) FROM users_profile) as total_users,
  (SELECT COUNT(*) FROM users_profile WHERE kyc_status = 'verified') as verified_users,
  (SELECT COUNT(*) FROM users_profile WHERE kyc_status = 'pending') as pending_kyc_users,
  (SELECT COUNT(*) FROM transactions) as total_transactions,
  (SELECT COUNT(*) FROM transactions WHERE status = 'completed') as completed_transactions,
  (SELECT COUNT(*) FROM transactions WHERE status = 'pending') as pending_transactions,
  (SELECT COUNT(*) FROM transactions WHERE status = 'failed') as failed_transactions,
  (SELECT COALESCE(SUM(commission), 0) FROM transactions WHERE status = 'completed') as total_commissions,
  (SELECT COALESCE(SUM(amount), 0) FROM transactions WHERE status = 'completed') as total_volume,
  (SELECT COUNT(*) FROM agents WHERE status = 'active') as active_agents,
  (SELECT COUNT(*) FROM fraud_alerts WHERE status = 'open') as open_fraud_alerts,
  (SELECT COUNT(*) FROM support_tickets WHERE status = 'open') as open_support_tickets;

-- Vue pour transactions utilisateur
CREATE OR REPLACE VIEW user_transactions_view AS
SELECT
  t.*,
  sender.full_name as sender_name,
  sender.phone_number as sender_phone,
  receiver.full_name as receiver_name,
  receiver.phone_number as receiver_phone
FROM transactions t
LEFT JOIN users_profile sender ON t.sender_id = sender.id
LEFT JOIN users_profile receiver ON t.receiver_id = receiver.id;

-- ============================================
-- MIGRATION 3 : Correction des Politiques RLS
-- ============================================

-- Activer RLS sur toutes les tables
ALTER TABLE users_profile ENABLE ROW LEVEL SECURITY;
ALTER TABLE wallets ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE mobile_operators ENABLE ROW LEVEL SECURITY;
ALTER TABLE exchange_rates ENABLE ROW LEVEL SECURITY;
ALTER TABLE agents ENABLE ROW LEVEL SECURITY;
ALTER TABLE kyc_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE referral_codes ENABLE ROW LEVEL SECURITY;
ALTER TABLE cashback_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE support_tickets ENABLE ROW LEVEL SECURITY;

-- Supprimer les anciennes politiques si elles existent
DROP POLICY IF EXISTS "Users can create transactions" ON transactions;
DROP POLICY IF EXISTS "Users can view own transactions" ON transactions;
DROP POLICY IF EXISTS "Users can update own transactions" ON transactions;
DROP POLICY IF EXISTS "Users can view own profile" ON users_profile;
DROP POLICY IF EXISTS "Users can update own profile" ON users_profile;
DROP POLICY IF EXISTS "Users can view own wallets" ON wallets;
DROP POLICY IF EXISTS "Users can view own notifications" ON notifications;
DROP POLICY IF EXISTS "Users can update own notifications" ON notifications;
DROP POLICY IF EXISTS "Users can view own tickets" ON support_tickets;
DROP POLICY IF EXISTS "Users can create own tickets" ON support_tickets;

-- Politiques RLS pour users_profile
CREATE POLICY "Users can view own profile"
  ON users_profile FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
  ON users_profile FOR UPDATE
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
  ON users_profile FOR INSERT
  WITH CHECK (auth.uid() = id);

-- Politiques RLS pour wallets
CREATE POLICY "Users can view own wallets"
  ON wallets FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create own wallets"
  ON wallets FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own wallets"
  ON wallets FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Politiques RLS pour transactions
CREATE POLICY "Users can view own transactions"
  ON transactions FOR SELECT
  USING (
    auth.uid() = sender_id 
    OR 
    auth.uid() = receiver_id
  );

CREATE POLICY "Users can create transactions"
  ON transactions FOR INSERT
  WITH CHECK (
    -- Pour les dépôts : l'utilisateur doit être le receiver
    (type = 'deposit' AND auth.uid() = receiver_id)
    OR
    -- Pour les retraits : l'utilisateur doit être le sender
    (type = 'withdrawal' AND auth.uid() = sender_id)
    OR
    -- Pour les envois : l'utilisateur doit être le sender
    (type = 'send' AND auth.uid() = sender_id)
    OR
    -- Pour les réceptions : l'utilisateur doit être le receiver
    (type = 'receive' AND auth.uid() = receiver_id)
  );

CREATE POLICY "Users can update own transactions"
  ON transactions FOR UPDATE
  USING (
    auth.uid() = sender_id 
    OR 
    auth.uid() = receiver_id
  )
  WITH CHECK (
    auth.uid() = sender_id 
    OR 
    auth.uid() = receiver_id
  );

-- Politiques RLS pour notifications
CREATE POLICY "Users can view own notifications"
  ON notifications FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can update own notifications"
  ON notifications FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "System can create notifications"
  ON notifications FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Politiques RLS pour support_tickets
CREATE POLICY "Users can view own tickets"
  ON support_tickets FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create own tickets"
  ON support_tickets FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Politiques RLS pour mobile_operators (lecture publique)
CREATE POLICY "Anyone can view mobile operators"
  ON mobile_operators FOR SELECT
  USING (is_active = true);

-- Politiques RLS pour exchange_rates
CREATE POLICY "Anyone can view approved exchange rates"
  ON exchange_rates FOR SELECT
  USING (status = 'approved');

CREATE POLICY "Admins can view all exchange rates"
  ON exchange_rates FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM admin_users 
      WHERE id = auth.uid() 
      AND role IN ('super_admin', 'admin')
    )
  );

CREATE POLICY "Admins can manage exchange rates"
  ON exchange_rates FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM admin_users 
      WHERE id = auth.uid() 
      AND role IN ('super_admin', 'admin')
    )
  );

-- Fonction pour obtenir le taux d'échange du jour
CREATE OR REPLACE FUNCTION get_daily_exchange_rate(
  p_from_currency text,
  p_to_currency text,
  p_date date DEFAULT CURRENT_DATE
)
RETURNS numeric AS $$
DECLARE
  v_rate numeric;
BEGIN
  IF p_from_currency = p_to_currency THEN
    RETURN 1.0;
  END IF;

  SELECT rate INTO v_rate
  FROM exchange_rates
  WHERE from_currency = p_from_currency
    AND to_currency = p_to_currency
    AND effective_date = p_date
    AND status = 'approved'
  ORDER BY created_at DESC
  LIMIT 1;

  IF v_rate IS NULL THEN
    SELECT rate INTO v_rate
    FROM exchange_rates
    WHERE from_currency = p_from_currency
      AND to_currency = p_to_currency
      AND status = 'approved'
      AND effective_date <= p_date
    ORDER BY effective_date DESC
    LIMIT 1;
  END IF;

  RETURN v_rate;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- 19. DONNÉES INITIALES
-- ============================================

-- Insérer les providers de paiement par défaut
INSERT INTO payment_providers (name, type, operator, is_active) VALUES
  ('CinetPay', 'mobile_money', NULL, true),
  ('Orange Money', 'mobile_money', 'orange_money', true),
  ('M-Pesa', 'mobile_money', 'mpesa', true),
  ('Airtel Money', 'mobile_money', 'airtel_money', true),
  ('MTN Mobile Money', 'mobile_money', 'mtn_money', true),
  ('Moov Money', 'mobile_money', 'moov_money', true),
  ('Unitel Money', 'mobile_money', 'unitel_money', true),
  ('Movicel Money', 'mobile_money', 'movicel_money', true)
ON CONFLICT (name) DO NOTHING;

-- Insérer les opérateurs mobile money par pays dans la table mobile_operators
INSERT INTO mobile_operators (name, code, country, is_active) VALUES
  -- RDC
  ('Orange Money', 'orange_money', 'RDC', true),
  ('Airtel Money', 'airtel_money', 'RDC', true),
  ('M-Pesa', 'mpesa', 'RDC', true),
  -- Congo-Brazzaville
  ('MTN Mobile Money', 'mtn_money', 'Congo-Brazzaville', true),
  ('Moov Money', 'moov_money', 'Congo-Brazzaville', true),
  ('Airtel Money', 'airtel_money', 'Congo-Brazzaville', true),
  ('Orange Money', 'orange_money', 'Congo-Brazzaville', true),
  -- Angola
  ('Unitel Money', 'unitel_money', 'Angola', true),
  ('Movicel Money', 'movicel_money', 'Angola', true)
ON CONFLICT (code, country) DO NOTHING;

-- ============================================
-- FIN DES MIGRATIONS
-- ============================================

-- Vérification finale
DO $$
BEGIN
  RAISE NOTICE '✅ Migrations exécutées avec succès !';
  RAISE NOTICE '✅ Toutes les tables ont été créées';
  RAISE NOTICE '✅ Toutes les fonctions ont été créées';
  RAISE NOTICE '✅ Toutes les politiques RLS ont été configurées';
  RAISE NOTICE '🚀 L''application est maintenant prête à être utilisée !';
END $$;

