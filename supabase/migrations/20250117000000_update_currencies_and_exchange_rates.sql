/*
  # Mise à jour des Monnaies et Taux d'Échange
  
  Cette migration :
  1. Met à jour les monnaies (CDF, XAF, AOA)
  2. Crée la table exchange_rates pour gérer les taux d'échange
  3. Met à jour les commissions (1.6% envoi/retrait, 1.2% échange)
  4. Ajoute default_currency dans users_profile
*/

-- ============================================
-- 1. Mettre à jour les contraintes de monnaie
-- ============================================

-- Mettre à jour wallets
ALTER TABLE wallets 
  DROP CONSTRAINT IF EXISTS wallets_currency_check;

ALTER TABLE wallets
  ADD CONSTRAINT wallets_currency_check 
  CHECK (currency IN ('CDF', 'XAF', 'AOA'));

-- Mettre à jour transactions
ALTER TABLE transactions 
  DROP CONSTRAINT IF EXISTS transactions_currency_check;

ALTER TABLE transactions
  ADD CONSTRAINT transactions_currency_check 
  CHECK (currency IN ('CDF', 'XAF', 'AOA'));

-- ============================================
-- 2. Ajouter default_currency dans users_profile
-- ============================================

ALTER TABLE users_profile
  ADD COLUMN IF NOT EXISTS default_currency text DEFAULT 'CDF' 
  CHECK (default_currency IN ('CDF', 'XAF', 'AOA'));

-- Mettre à jour les utilisateurs existants selon leur pays
UPDATE users_profile
SET default_currency = CASE
  WHEN country_code = 'CD' THEN 'CDF'
  WHEN country_code = 'CG' THEN 'XAF'
  WHEN country_code = 'AO' THEN 'AOA'
  ELSE 'CDF'
END
WHERE default_currency IS NULL;

-- ============================================
-- 3. Créer la table exchange_rates
-- ============================================

CREATE TABLE IF NOT EXISTS exchange_rates (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  from_currency text NOT NULL CHECK (from_currency IN ('CDF', 'XAF', 'AOA')),
  to_currency text NOT NULL CHECK (to_currency IN ('CDF', 'XAF', 'AOA')),
  rate numeric(15, 6) NOT NULL CHECK (rate > 0),
  effective_date date NOT NULL DEFAULT CURRENT_DATE,
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
  approved_by uuid REFERENCES admin_users(id),
  approved_at timestamptz,
  created_by uuid REFERENCES admin_users(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  UNIQUE(from_currency, to_currency, effective_date)
);

CREATE INDEX IF NOT EXISTS idx_exchange_rates_from_currency ON exchange_rates(from_currency);
CREATE INDEX IF NOT EXISTS idx_exchange_rates_to_currency ON exchange_rates(to_currency);
CREATE INDEX IF NOT EXISTS idx_exchange_rates_effective_date ON exchange_rates(effective_date DESC);
CREATE INDEX IF NOT EXISTS idx_exchange_rates_status ON exchange_rates(status);

-- ============================================
-- 4. Ajouter colonnes pour échange dans transactions
-- ============================================

ALTER TABLE transactions
  ADD COLUMN IF NOT EXISTS from_currency text CHECK (from_currency IN ('CDF', 'XAF', 'AOA'));
  
ALTER TABLE transactions
  ADD COLUMN IF NOT EXISTS to_currency text CHECK (to_currency IN ('CDF', 'XAF', 'AOA'));

ALTER TABLE transactions
  ADD COLUMN IF NOT EXISTS is_exchange boolean DEFAULT false;

ALTER TABLE transactions
  ADD COLUMN IF NOT EXISTS exchange_rate numeric(15, 6);

-- ============================================
-- 5. Mettre à jour la fonction calculate_commission
-- ============================================

CREATE OR REPLACE FUNCTION calculate_commission(
  p_amount numeric,
  p_type text,
  p_is_exchange boolean DEFAULT false,
  p_operator text DEFAULT NULL
)
RETURNS numeric AS $$
DECLARE
  commission_rate numeric;
BEGIN
  -- Commission pour échange de monnaie : 1.2%
  IF p_is_exchange THEN
    commission_rate := 0.012;
  -- Commission pour envoi et retrait : 1.6%
  ELSIF p_type IN ('send', 'withdrawal') THEN
    commission_rate := 0.016;
  -- Commission pour dépôt : 1.5%
  ELSIF p_type = 'deposit' THEN
    commission_rate := 0.015;
  ELSE
    commission_rate := 0;
  END IF;

  RETURN p_amount * commission_rate;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- 6. Fonction pour obtenir le taux d'échange du jour
-- ============================================

CREATE OR REPLACE FUNCTION get_daily_exchange_rate(
  p_from_currency text,
  p_to_currency text,
  p_date date DEFAULT CURRENT_DATE
)
RETURNS numeric AS $$
DECLARE
  v_rate numeric;
BEGIN
  -- Si même monnaie, retourner 1
  IF p_from_currency = p_to_currency THEN
    RETURN 1.0;
  END IF;

  -- Chercher le taux approuvé pour la date
  SELECT rate INTO v_rate
  FROM exchange_rates
  WHERE from_currency = p_from_currency
    AND to_currency = p_to_currency
    AND effective_date = p_date
    AND status = 'approved'
  ORDER BY created_at DESC
  LIMIT 1;

  -- Si pas trouvé pour la date exacte, chercher le plus récent approuvé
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

  -- Si toujours pas trouvé, retourner NULL
  RETURN v_rate;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- 7. Fonction pour calculer le montant converti
-- ============================================

CREATE OR REPLACE FUNCTION calculate_exchange_amount(
  p_amount numeric,
  p_from_currency text,
  p_to_currency text,
  p_date date DEFAULT CURRENT_DATE
)
RETURNS numeric AS $$
DECLARE
  v_rate numeric;
  v_converted_amount numeric;
BEGIN
  -- Obtenir le taux d'échange
  v_rate := get_daily_exchange_rate(p_from_currency, p_to_currency, p_date);
  
  IF v_rate IS NULL THEN
    RAISE EXCEPTION 'Taux d''échange non disponible pour % vers %', p_from_currency, p_to_currency;
  END IF;

  -- Calculer le montant converti
  v_converted_amount := p_amount * v_rate;
  
  RETURN v_converted_amount;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- 8. Trigger pour updated_at sur exchange_rates
-- ============================================

CREATE TRIGGER update_exchange_rates_updated_at 
  BEFORE UPDATE ON exchange_rates
  FOR EACH ROW 
  EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- 9. Politiques RLS pour exchange_rates
-- ============================================

ALTER TABLE exchange_rates ENABLE ROW LEVEL SECURITY;

-- Tout le monde peut voir les taux approuvés
CREATE POLICY "Anyone can view approved exchange rates"
  ON exchange_rates FOR SELECT
  USING (status = 'approved');

-- Seuls les admins peuvent voir tous les taux
CREATE POLICY "Admins can view all exchange rates"
  ON exchange_rates FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM admin_users 
      WHERE id = auth.uid() 
      AND role IN ('super_admin', 'admin')
    )
  );

-- Seuls les admins peuvent créer/modifier des taux
CREATE POLICY "Admins can manage exchange rates"
  ON exchange_rates FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM admin_users 
      WHERE id = auth.uid() 
      AND role IN ('super_admin', 'admin')
    )
  );

-- ============================================
-- 10. Insérer des taux d'échange initiaux (exemples)
-- ============================================

-- Note: Ces taux sont des exemples et doivent être mis à jour avec les vrais taux
-- CDF vers XAF (exemple: 1 CDF = 0.5 XAF)
INSERT INTO exchange_rates (from_currency, to_currency, rate, effective_date, status, created_by)
SELECT 'CDF', 'XAF', 0.5, CURRENT_DATE, 'approved', NULL
WHERE NOT EXISTS (
  SELECT 1 FROM exchange_rates 
  WHERE from_currency = 'CDF' 
  AND to_currency = 'XAF' 
  AND effective_date = CURRENT_DATE
);

-- XAF vers CDF (inverse)
INSERT INTO exchange_rates (from_currency, to_currency, rate, effective_date, status, created_by)
SELECT 'XAF', 'CDF', 2.0, CURRENT_DATE, 'approved', NULL
WHERE NOT EXISTS (
  SELECT 1 FROM exchange_rates 
  WHERE from_currency = 'XAF' 
  AND to_currency = 'CDF' 
  AND effective_date = CURRENT_DATE
);

-- CDF vers AOA (exemple: 1 CDF = 0.25 AOA)
INSERT INTO exchange_rates (from_currency, to_currency, rate, effective_date, status, created_by)
SELECT 'CDF', 'AOA', 0.25, CURRENT_DATE, 'approved', NULL
WHERE NOT EXISTS (
  SELECT 1 FROM exchange_rates 
  WHERE from_currency = 'CDF' 
  AND to_currency = 'AOA' 
  AND effective_date = CURRENT_DATE
);

-- AOA vers CDF (inverse)
INSERT INTO exchange_rates (from_currency, to_currency, rate, effective_date, status, created_by)
SELECT 'AOA', 'CDF', 4.0, CURRENT_DATE, 'approved', NULL
WHERE NOT EXISTS (
  SELECT 1 FROM exchange_rates 
  WHERE from_currency = 'AOA' 
  AND to_currency = 'CDF' 
  AND effective_date = CURRENT_DATE
);

-- XAF vers AOA (exemple: 1 XAF = 0.5 AOA)
INSERT INTO exchange_rates (from_currency, to_currency, rate, effective_date, status, created_by)
SELECT 'XAF', 'AOA', 0.5, CURRENT_DATE, 'approved', NULL
WHERE NOT EXISTS (
  SELECT 1 FROM exchange_rates 
  WHERE from_currency = 'XAF' 
  AND to_currency = 'AOA' 
  AND effective_date = CURRENT_DATE
);

-- AOA vers XAF (inverse)
INSERT INTO exchange_rates (from_currency, to_currency, rate, effective_date, status, created_by)
SELECT 'AOA', 'XAF', 2.0, CURRENT_DATE, 'approved', NULL
WHERE NOT EXISTS (
  SELECT 1 FROM exchange_rates 
  WHERE from_currency = 'AOA' 
  AND to_currency = 'XAF' 
  AND effective_date = CURRENT_DATE
);

-- ============================================
-- 11. Vue pour les statistiques de commissions
-- ============================================

CREATE OR REPLACE VIEW commission_statistics AS
SELECT
  DATE(created_at) as date,
  type,
  is_exchange,
  COUNT(*) as transaction_count,
  SUM(commission) as total_commissions,
  AVG(commission) as avg_commission,
  SUM(amount) as total_amount
FROM transactions
WHERE status = 'completed'
  AND commission > 0
GROUP BY DATE(created_at), type, is_exchange
ORDER BY date DESC;

-- ============================================
-- FIN DE LA MIGRATION
-- ============================================

COMMENT ON TABLE exchange_rates IS 'Taux d''échange entre les différentes monnaies (CDF, XAF, AOA)';
COMMENT ON COLUMN exchange_rates.status IS 'pending: en attente d''approbation, approved: approuvé, rejected: rejeté';
COMMENT ON COLUMN users_profile.default_currency IS 'Monnaie par défaut de l''utilisateur (CDF, XAF, ou AOA)';
COMMENT ON COLUMN transactions.is_exchange IS 'Indique si la transaction est un échange de monnaie';
COMMENT ON COLUMN transactions.exchange_rate IS 'Taux d''échange utilisé pour cette transaction';

