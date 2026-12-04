CREATE OR REPLACE FUNCTION core.fn_signed_amount(p_tx_type TEXT,p_amount NUMERIC)
RETURNS NUMERIC LANGUAGE sql IMMUTABLE AS $$
SELECT CASE WHEN p_tx_type IN ('DEPOSIT','CREDIT') THEN p_amount
            WHEN p_tx_type IN ('WITHDRAWAL','DEBIT') THEN -p_amount
            ELSE 0 END;
$$;
CREATE OR REPLACE PROCEDURE core.sp_safe_transfer(
  p_from_account TEXT,p_to_account TEXT,p_amount NUMERIC)
LANGUAGE plpgsql AS $$
BEGIN
  IF p_amount <= 0 THEN
    RAISE EXCEPTION 'Amount must be positive';
  END IF;
  UPDATE core.accounts SET balance=balance-p_amount
  WHERE account_number=p_from_account;
  UPDATE core.accounts SET balance=balance+p_amount
  WHERE account_number=p_to_account;
  COMMIT;
END
$$;
SELECT core.fn_signed_amount('WITHDRAWAL',99) AS signed_amount;
CALL core.sp_safe_transfer('ACCT-1001','ACCT-1002',50);
SELECT account_number,balance FROM core.accounts WHERE account_number='ACCT-1001';
DO $$ BEGIN
  INSERT INTO core.transactions (account_id,tx_type,amount,tx_timestamp)
  SELECT account_id,'WITHDRAWAL',99,NOW()
  FROM core.accounts WHERE account_number='ACCT-1001';
EXCEPTION WHEN OTHERS THEN
  RAISE EXCEPTION 'Trial insert failed';
END $$;
SELECT COUNT(*) AS trial_events FROM core.transactions WHERE account_number='ACCT-1001';
