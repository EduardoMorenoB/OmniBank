CREATE MATERIALIZED VIEW IF NOT EXISTS analytics.mv_account_monthly AS
SELECT a.account_id,a.account_number,c.email,
       CASE WHEN tx_timestamp < DATE '2025-09-01' THEN 'before_sep' ELSE 'sep' END AS bucket,
       COUNT(t.transaction_id) AS tx_count,
       COALESCE(SUM(amount),0) AS gross_volume,
       COALESCE(SUM(core.fn_signed_amount(t.tx_type,t.amount)),0) AS net_recorded_flow
FROM core.accounts a
JOIN core.customers c USING (customer_id)
LEFT JOIN core.transactions t USING (account_id)
WHERE tx_timestamp<DATE '2025-09-01' OR tx_timestamp IS NULL
GROUP BY a.account_id,a.account_number,c.email,bucket
WITH DATA;
CREATE UNIQUE INDEX IF NOT EXISTS uq_mv_account_monthly
ON analytics.mv_account_monthly(account_id,bucket);
SELECT account_number,email,bucket,tx_count,gross_volume,net_recorded_flow
FROM analytics.mv_account_monthly
WHERE email IN ('john@example.com','humberto@example.com')
ORDER BY email,bucket;
