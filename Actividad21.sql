CREATE MATERIALIZED VIEW IF NOT EXISTS analytics.mv_account_monthly AS
SELECT a.account_id,a.account_number,c.email,
       date_trunc('month',tx_timestamp)::date AS month,
       COUNT(t.transaction_id) AS tx_count,
       SUM(amount) AS total_amount
FROM core.accounts a
JOIN core.customers c USING (customer_id)
JOIN core.transactions t USING (account_id)
WHERE tx_timestamp < DATE '2025-10-01'
GROUP BY a.account_id,a.account_number,c.email,month
WITH DATA;
CREATE UNIQUE INDEX IF NOT EXISTS uq_mv_account_monthly
ON analytics.mv_account_monthly(account_id,month);
SELECT account_number,email,month,tx_count,total_amount
FROM analytics.mv_account_monthly
WHERE email='john@example.com'
ORDER BY month;
