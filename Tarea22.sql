CREATE OR REPLACE FUNCTION core.fn_account_tx_count(p_account_id UUID)
RETURNS INT LANGUAGE plpgsql STABLE AS $$
DECLARE
  v_count INT;
BEGIN
  SELECT COUNT(*) INTO v_count
  FROM core.transactions
  WHERE account_id=p_account_id;
  RETURN v_count;
END
$$;
SELECT a.account_number,core.fn_account_tx_count(a.account_id) AS function_count,
       COUNT(t.transaction_id) AS sql_count,
       COALESCE(SUM(t.amount),0) AS gross_volume
FROM core.accounts a
LEFT JOIN core.transactions t USING (account_id)
WHERE a.account_number='ACCT-1001'
GROUP BY a.account_number,a.account_id;
