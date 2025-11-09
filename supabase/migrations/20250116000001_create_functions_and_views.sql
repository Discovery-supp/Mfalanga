/*
  # MFALANGA - Fonctions et Vues
  
  Cette migration crée les fonctions SQL et vues nécessaires pour l'application.
*/

-- ============================================
-- 1. FONCTION POUR MISE À JOUR DU SOLDE
-- ============================================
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

-- ============================================
-- 2. FONCTION POUR CALCULER LES COMMISSIONS
-- ============================================
CREATE OR REPLACE FUNCTION calculate_commission(
  p_amount numeric,
  p_type text,
  p_operator text DEFAULT NULL
)
RETURNS numeric AS $$
DECLARE
  commission_rate numeric;
BEGIN
  -- Taux de commission par type de transaction
  IF p_type = 'deposit' THEN
    commission_rate := 0.015; -- 1.5%
  ELSIF p_type = 'withdrawal' THEN
    commission_rate := 0.02; -- 2%
  ELSIF p_type = 'send' THEN
    commission_rate := 0.01; -- 1%
  ELSE
    commission_rate := 0;
  END IF;

  RETURN p_amount * commission_rate;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- 3. FONCTION POUR GÉNÉRER UN REÇU PDF
-- ============================================
CREATE OR REPLACE FUNCTION generate_transaction_receipt(p_transaction_id uuid)
RETURNS text AS $$
DECLARE
  receipt_url text;
BEGIN
  -- Cette fonction sera appelée par le backend pour générer le PDF
  -- Pour l'instant, on retourne un URL de placeholder
  receipt_url := 'https://mfalanga.com/receipts/' || p_transaction_id::text || '.pdf';
  
  UPDATE transactions
  SET receipt_url = receipt_url
  WHERE id = p_transaction_id;
  
  RETURN receipt_url;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- 4. FONCTION POUR DÉTECTER LES TRANSACTIONS SUSPECTES
-- ============================================
CREATE OR REPLACE FUNCTION detect_fraud(
  p_user_id uuid,
  p_amount numeric,
  p_transaction_id uuid
)
RETURNS boolean AS $$
DECLARE
  recent_transactions_count integer;
  total_amount_24h numeric;
  avg_transaction_amount numeric;
BEGIN
  -- Compter les transactions des dernières 24 heures
  SELECT COUNT(*), COALESCE(SUM(amount), 0)
  INTO recent_transactions_count, total_amount_24h
  FROM transactions
  WHERE sender_id = p_user_id
  AND created_at > now() - interval '24 hours'
  AND status = 'completed';

  -- Calculer la moyenne
  IF recent_transactions_count > 0 THEN
    avg_transaction_amount := total_amount_24h / recent_transactions_count;
  ELSE
    avg_transaction_amount := 0;
  END IF;

  -- Détecter si la transaction est suspecte
  IF p_amount > avg_transaction_amount * 5 AND avg_transaction_amount > 0 THEN
    -- Créer une alerte de fraude
    INSERT INTO fraud_alerts (
      user_id,
      transaction_id,
      alert_type,
      severity,
      description
    ) VALUES (
      p_user_id,
      p_transaction_id,
      'suspicious_transaction',
      'high',
      'Transaction amount significantly higher than average: ' || p_amount || ' vs average ' || avg_transaction_amount
    );
    RETURN true;
  END IF;

  RETURN false;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- 5. FONCTION POUR CALCULER LE CASHBACK
-- ============================================
CREATE OR REPLACE FUNCTION calculate_cashback(
  p_user_id uuid,
  p_transaction_id uuid,
  p_amount numeric
)
RETURNS numeric AS $$
DECLARE
  cashback_rate numeric := 0.01; -- 1% par défaut
  cashback_amount numeric;
BEGIN
  cashback_amount := p_amount * cashback_rate;
  
  -- Créer une transaction de cashback
  INSERT INTO cashback_transactions (
    user_id,
    transaction_id,
    amount,
    currency,
    percentage,
    status
  ) VALUES (
    p_user_id,
    p_transaction_id,
    cashback_amount,
    (SELECT currency FROM transactions WHERE id = p_transaction_id),
    cashback_rate * 100,
    'pending'
  );
  
  RETURN cashback_amount;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- 6. VUE POUR STATISTIQUES ADMIN
-- ============================================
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

-- ============================================
-- 7. VUE POUR TRANSACTIONS UTILISATEUR
-- ============================================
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
-- 8. VUE POUR AGENTS PROCHES
-- ============================================
CREATE OR REPLACE FUNCTION get_nearby_agents(
  p_latitude numeric,
  p_longitude numeric,
  p_radius_km numeric DEFAULT 10
)
RETURNS TABLE (
  id uuid,
  business_name text,
  location text,
  address text,
  phone_number text,
  distance_km numeric,
  rating numeric,
  status text
) AS $$
BEGIN
  RETURN QUERY
  SELECT
    a.id,
    a.business_name,
    a.location,
    a.address,
    a.phone_number,
    calculate_distance(p_latitude, p_longitude, a.latitude, a.longitude) as distance_km,
    a.rating,
    a.status
  FROM agents a
  WHERE a.status = 'active'
  AND a.latitude IS NOT NULL
  AND a.longitude IS NOT NULL
  AND calculate_distance(p_latitude, p_longitude, a.latitude, a.longitude) <= p_radius_km
  ORDER BY distance_km ASC;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- 9. FONCTION POUR CRÉER UNE NOTIFICATION
-- ============================================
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

-- ============================================
-- 10. FONCTION POUR VALIDER KYC
-- ============================================
CREATE OR REPLACE FUNCTION verify_kyc(
  p_user_id uuid,
  p_admin_id uuid,
  p_status text
)
RETURNS boolean AS $$
BEGIN
  IF p_status NOT IN ('verified', 'rejected') THEN
    RAISE EXCEPTION 'Invalid KYC status: %', p_status;
  END IF;

  UPDATE users_profile
  SET
    kyc_status = p_status,
    kyc_verified_at = now(),
    kyc_verified_by = p_admin_id
  WHERE id = p_user_id;

  -- Créer une notification
  PERFORM create_notification(
    p_user_id,
    'kyc',
    CASE
      WHEN p_status = 'verified' THEN 'KYC Vérifié'
      ELSE 'KYC Rejeté'
    END,
    CASE
      WHEN p_status = 'verified' THEN 'Votre demande KYC a été vérifiée avec succès.'
      ELSE 'Votre demande KYC a été rejetée. Veuillez contacter le support.'
    END
  );

  RETURN true;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION update_wallet_balance() IS 'Met à jour automatiquement le solde des portefeuilles lors des transactions';
COMMENT ON FUNCTION calculate_commission(numeric, text, text) IS 'Calcule la commission selon le type de transaction';
COMMENT ON FUNCTION detect_fraud(uuid, numeric, uuid) IS 'Détecte les transactions suspectes et crée des alertes';
COMMENT ON FUNCTION calculate_cashback(uuid, uuid, numeric) IS 'Calcule et crée les transactions de cashback';
COMMENT ON FUNCTION get_nearby_agents(numeric, numeric, numeric) IS 'Retourne les agents proches selon la géolocalisation';
COMMENT ON FUNCTION create_notification(uuid, text, text, text, jsonb) IS 'Crée une notification pour un utilisateur';
COMMENT ON FUNCTION verify_kyc(uuid, uuid, text) IS 'Valide ou rejette une demande KYC';

