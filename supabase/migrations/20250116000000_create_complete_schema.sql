/*
  # MFALANGA - Schéma Complet de Base de Données
  
  Cette migration crée toutes les tables nécessaires pour l'application MFALANGA
  conforme au cahier des charges.
  
  Tables créées:
  - users_profile (profils utilisateurs)
  - wallets (portefeuilles)
  - transactions (transactions)
  - agents (agents/points de retrait)
  - kyc_documents (documents KYC)
  - notifications (notifications)
  - referral_codes (codes de parrainage)
  - cashback_transactions (cashback)
  - admin_users (administrateurs)
  - payment_providers (providers de paiement)
  - transaction_logs (logs de transactions)
  - fraud_alerts (alertes de fraude)
  - support_tickets (tickets support)
*/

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
  currency text NOT NULL DEFAULT 'XAF' CHECK (currency IN ('XAF', 'CDF', 'USD', 'EUR')),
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
  currency text NOT NULL DEFAULT 'XAF' CHECK (currency IN ('XAF', 'CDF', 'USD', 'EUR')),
  type text NOT NULL CHECK (type IN ('send', 'receive', 'deposit', 'withdrawal', 'cashback', 'refund')),
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'completed', 'failed', 'cancelled', 'processing')),
  operator text CHECK (operator IN ('orange_money', 'mpesa', 'airtel_money', 'mtn_money', 'moov_money', 'unitel_money', 'movicel_money', 'cinetpay', 'internal')),
  transaction_ref text UNIQUE NOT NULL DEFAULT 'TXN-' || uuid_generate_v4()::text,
  external_transaction_id text,
  commission numeric(15, 2) DEFAULT 0.00,
  fee numeric(15, 2) DEFAULT 0.00,
  total_amount numeric(15, 2) NOT NULL,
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
-- 4. AGENTS / POINTS DE RETRAIT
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
-- 5. DOCUMENTS KYC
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
-- 6. NOTIFICATIONS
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
-- 7. PARRAINAGE / REFERRAL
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
-- 8. CASHBACK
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
-- 9. ADMINISTRATEURS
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
-- 10. PROVIDERS DE PAIEMENT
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
-- 11. LOGS DE TRANSACTIONS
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
-- 12. ALERTES DE FRAUDE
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
-- 13. TICKETS SUPPORT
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
-- 14. INDEXES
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

CREATE INDEX IF NOT EXISTS idx_agents_user_id ON agents(user_id);
CREATE INDEX IF NOT EXISTS idx_agents_status ON agents(status);
CREATE INDEX IF NOT EXISTS idx_agents_location ON agents USING GIST (ll_to_earth(latitude, longitude));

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

-- ============================================
-- 15. TRIGGERS POUR UPDATED_AT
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

-- ============================================
-- 16. FONCTIONS UTILITAIRES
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
-- 17. ROW LEVEL SECURITY (RLS)
-- ============================================

-- Activer RLS sur toutes les tables
ALTER TABLE users_profile ENABLE ROW LEVEL SECURITY;
ALTER TABLE wallets ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE agents ENABLE ROW LEVEL SECURITY;
ALTER TABLE kyc_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE referral_codes ENABLE ROW LEVEL SECURITY;
ALTER TABLE cashback_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE support_tickets ENABLE ROW LEVEL SECURITY;

-- Politiques RLS pour users_profile
CREATE POLICY "Users can view own profile"
  ON users_profile FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
  ON users_profile FOR UPDATE
  USING (auth.uid() = id);

-- Politiques RLS pour wallets
CREATE POLICY "Users can view own wallets"
  ON wallets FOR SELECT
  USING (auth.uid() = user_id);

-- Politiques RLS pour transactions
CREATE POLICY "Users can view own transactions"
  ON transactions FOR SELECT
  USING (auth.uid() = sender_id OR auth.uid() = receiver_id);

-- Politiques RLS pour notifications
CREATE POLICY "Users can view own notifications"
  ON notifications FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can update own notifications"
  ON notifications FOR UPDATE
  USING (auth.uid() = user_id);

-- Politiques RLS pour support_tickets
CREATE POLICY "Users can view own tickets"
  ON support_tickets FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create own tickets"
  ON support_tickets FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- ============================================
-- 18. DONNÉES INITIALES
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

COMMENT ON TABLE users_profile IS 'Profils utilisateurs avec informations KYC et parrainage';
COMMENT ON TABLE wallets IS 'Portefeuilles utilisateurs par devise';
COMMENT ON TABLE transactions IS 'Toutes les transactions (envoi, réception, dépôt, retrait)';
COMMENT ON TABLE agents IS 'Agents et points de retrait avec géolocalisation';
COMMENT ON TABLE kyc_documents IS 'Documents KYC uploadés par les utilisateurs';
COMMENT ON TABLE notifications IS 'Notifications utilisateurs (email, SMS, push, in-app)';
COMMENT ON TABLE referral_codes IS 'Codes de parrainage et statistiques';
COMMENT ON TABLE cashback_transactions IS 'Transactions de cashback';
COMMENT ON TABLE admin_users IS 'Utilisateurs administrateurs';
COMMENT ON TABLE payment_providers IS 'Providers de paiement (CinetPay, Flutterwave, etc.)';
COMMENT ON TABLE transaction_logs IS 'Logs détaillés de toutes les transactions';
COMMENT ON TABLE fraud_alerts IS 'Alertes de fraude et sécurité';
COMMENT ON TABLE support_tickets IS 'Tickets de support client';

