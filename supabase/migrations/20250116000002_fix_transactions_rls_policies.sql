/*
  # Fix RLS Policies for Transactions
  
  Cette migration corrige les politiques RLS pour permettre :
  - Les utilisateurs de créer des transactions de dépôt (deposit)
  - Les utilisateurs de créer des transactions de retrait (withdrawal)
  - Les utilisateurs de créer des transactions d'envoi (send)
*/

-- Supprimer les anciennes politiques si elles existent
DROP POLICY IF EXISTS "Users can create transactions" ON transactions;
DROP POLICY IF EXISTS "Users can view own transactions" ON transactions;
DROP POLICY IF EXISTS "Users can update own transactions" ON transactions;

-- Politique pour voir ses propres transactions
CREATE POLICY "Users can view own transactions"
  ON transactions FOR SELECT
  USING (
    auth.uid() = sender_id 
    OR 
    auth.uid() = receiver_id
  );

-- Politique pour créer des transactions
-- Permet aux utilisateurs de créer des transactions où ils sont impliqués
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

-- Politique pour mettre à jour ses propres transactions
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

-- Commentaires
COMMENT ON POLICY "Users can view own transactions" ON transactions IS 
'Permet aux utilisateurs de voir leurs propres transactions (en tant que sender ou receiver)';

COMMENT ON POLICY "Users can create transactions" ON transactions IS 
'Permet aux utilisateurs de créer des transactions : dépôts comme receiver, retraits/envois comme sender';

COMMENT ON POLICY "Users can update own transactions" ON transactions IS 
'Permet aux utilisateurs de mettre à jour leurs propres transactions';

