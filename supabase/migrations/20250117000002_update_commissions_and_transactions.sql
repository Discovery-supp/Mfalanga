/*
  # Mise à jour des Commissions et Transactions
  
  Cette migration :
  1. Met à jour la fonction calculate_commission avec les nouveaux taux
  2. Ajoute les colonnes pour l'échange de monnaie dans transactions
*/

-- ============================================
-- 1. Mettre à jour la fonction calculate_commission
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
-- 2. Ajouter colonnes pour échange dans transactions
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
-- 3. Créer index pour les nouvelles colonnes
-- ============================================

CREATE INDEX IF NOT EXISTS idx_transactions_from_currency ON transactions(from_currency);
CREATE INDEX IF NOT EXISTS idx_transactions_to_currency ON transactions(to_currency);
CREATE INDEX IF NOT EXISTS idx_transactions_is_exchange ON transactions(is_exchange);

-- ============================================
-- 4. Mettre à jour la fonction update_wallet_balance pour gérer les échanges
-- ============================================

CREATE OR REPLACE FUNCTION update_wallet_balance()
RETURNS TRIGGER AS $$
BEGIN
  -- Mettre à jour le solde du portefeuille du sender (débit)
  IF NEW.sender_id IS NOT NULL AND NEW.status = 'completed' THEN
    -- Si c'est un échange, débiter la monnaie source
    IF NEW.is_exchange AND NEW.from_currency IS NOT NULL THEN
      UPDATE wallets
      SET balance = balance - NEW.total_amount
      WHERE user_id = NEW.sender_id
      AND currency = NEW.from_currency
      AND balance >= NEW.total_amount;
    -- Sinon, débiter la monnaie normale
    ELSIF NOT NEW.is_exchange THEN
      UPDATE wallets
      SET balance = balance - NEW.total_amount
      WHERE user_id = NEW.sender_id
      AND currency = NEW.currency
      AND balance >= NEW.total_amount;
    END IF;
  END IF;

  -- Mettre à jour le solde du portefeuille du receiver (crédit)
  IF NEW.receiver_id IS NOT NULL AND NEW.status = 'completed' THEN
    -- Si c'est un échange, créditer la monnaie de destination
    IF NEW.is_exchange AND NEW.to_currency IS NOT NULL THEN
      UPDATE wallets
      SET balance = balance + NEW.amount
      WHERE user_id = NEW.receiver_id
      AND currency = NEW.to_currency;
    -- Sinon, créditer la monnaie normale
    ELSIF NOT NEW.is_exchange THEN
      UPDATE wallets
      SET balance = balance + NEW.amount
      WHERE user_id = NEW.receiver_id
      AND currency = NEW.currency;
    END IF;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- FIN DE LA MIGRATION
-- ============================================

COMMENT ON COLUMN transactions.is_exchange IS 'Indique si la transaction est un échange de monnaie (1.2% de commission)';
COMMENT ON COLUMN transactions.exchange_rate IS 'Taux d''échange utilisé pour cette transaction';
COMMENT ON COLUMN transactions.from_currency IS 'Monnaie source pour les échanges';
COMMENT ON COLUMN transactions.to_currency IS 'Monnaie de destination pour les échanges';

