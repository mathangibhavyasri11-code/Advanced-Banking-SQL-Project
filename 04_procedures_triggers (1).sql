-- 04_procedures_triggers.sql
SET search_path TO banking_demo;

CREATE OR REPLACE FUNCTION audit_account_balance()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.balance IS DISTINCT FROM OLD.balance THEN
    INSERT INTO account_audit(account_id, old_balance, new_balance)
    VALUES (NEW.account_id, OLD.balance, NEW.balance);
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_account_balance_audit
AFTER UPDATE OF balance ON accounts
FOR EACH ROW EXECUTE FUNCTION audit_account_balance();

CREATE OR REPLACE PROCEDURE transfer_funds(
  p_from_account BIGINT,
  p_to_account BIGINT,
  p_amount NUMERIC,
  p_description TEXT DEFAULT 'Account transfer'
)
LANGUAGE plpgsql
AS $$
DECLARE
  v_from_balance NUMERIC(14,2);
  v_from_status VARCHAR(12);
  v_to_status VARCHAR(12);
BEGIN
  IF p_amount IS NULL OR p_amount <= 0 THEN
    RAISE EXCEPTION 'Transfer amount must be positive';
  END IF;
  IF p_from_account = p_to_account THEN
    RAISE EXCEPTION 'Source and destination accounts must differ';
  END IF;

  -- Lock both accounts in deterministic order to reduce deadlock risk.
  PERFORM 1 FROM accounts
   WHERE account_id IN (p_from_account, p_to_account)
   ORDER BY account_id
   FOR UPDATE;

  SELECT balance, status INTO v_from_balance, v_from_status
  FROM accounts WHERE account_id = p_from_account;
  IF NOT FOUND THEN RAISE EXCEPTION 'Source account not found'; END IF;

  SELECT status INTO v_to_status
  FROM accounts WHERE account_id = p_to_account;
  IF NOT FOUND THEN RAISE EXCEPTION 'Destination account not found'; END IF;

  IF v_from_status <> 'ACTIVE' OR v_to_status <> 'ACTIVE' THEN
    RAISE EXCEPTION 'Both accounts must be active';
  END IF;
  IF v_from_balance < p_amount THEN
    RAISE EXCEPTION 'Insufficient funds';
  END IF;

  UPDATE accounts SET balance = balance - p_amount WHERE account_id = p_from_account;
  UPDATE accounts SET balance = balance + p_amount WHERE account_id = p_to_account;

  INSERT INTO transactions(from_account_id, to_account_id, transaction_type,
                           amount, description, transaction_status)
  VALUES (p_from_account, p_to_account, 'TRANSFER', p_amount, p_description, 'SUCCESS');
END;
$$;

-- Try a transfer, then inspect account_audit and transactions.
-- CALL transfer_funds(1001, 1002, 250.00, 'Portfolio demo');
