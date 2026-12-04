CREATE TABLE IF NOT EXISTS audit.universal_cdc_ledger (
  event_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_type TEXT NOT NULL,
  record_id UUID,
  payload JSONB,
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE OR REPLACE FUNCTION audit.fn_universal_cdc()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP='UPDATE' AND OLD.balance IS DISTINCT FROM NEW.balance THEN
    INSERT INTO audit.universal_cdc_ledger (event_type,record_id,payload)
    VALUES ('BALANCE_UPDATED',NEW.account_id,
            jsonb_build_object('old_balance',OLD.balance,'new_balance',NEW.balance));
  END IF;
  RETURN NEW;
END
$$;
CREATE TRIGGER trg_accounts_cdc
AFTER UPDATE ON core.accounts
FOR EACH ROW EXECUTE FUNCTION audit.fn_universal_cdc();
CREATE OR REPLACE FUNCTION audit.fn_guard_ledger(p_account_id UUID)
RETURNS BOOLEAN LANGUAGE plpgsql AS $$
DECLARE
  v_count INT;
BEGIN
  SELECT COUNT(*) INTO v_count
  FROM audit.universal_cdc_ledger
  WHERE event_type='BALANCE_UPDATED' AND record_id = p_account_id;
  IF v_count = 0 THEN
    RAISE EXCEPTION 'Missing balance-change record for %', p_account_id USING ERRCODE='P0001';
  END IF;
  RETURN true;
END
$$;
UPDATE core.accounts SET balance=4950 WHERE account_number='ACCT-1001';
SELECT account_number,balance FROM core.accounts WHERE account_number='ACCT-1001';
DO $$ BEGIN
  PERFORM audit.fn_guard_ledger(a.account_id)
  FROM core.accounts a WHERE a.account_number='ACCT-1001';
END $$;
SELECT COUNT(*) AS cdc_events FROM audit.universal_cdc_ledger WHERE event_type='BALANCE_UPDATED' AND record_id = a.account_id;
