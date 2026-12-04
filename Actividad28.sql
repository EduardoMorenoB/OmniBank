CREATE MATERIALIZED VIEW IF NOT EXISTS analytics.mv_customer_flow AS
WITH account_counts AS (
 SELECT customer_id,COUNT(DISTINCT account_id) AS account_count FROM core.accounts GROUP BY customer_id
), customer_flow AS (
 SELECT a.customer_id,COALESCE(SUM(t.amount),0) AS gross_volume,
        COALESCE(SUM(core.fn_signed_amount(t.tx_type,t.amount)),0) AS net_recorded_flow
 FROM core.accounts a LEFT JOIN core.transactions t USING (account_id)
 WHERE t.tx_timestamp IS NULL
    OR (t.tx_timestamp >= TIMESTAMPTZ '2025-09-01 00:00:00Z'
   AND t.tx_timestamp < TIMESTAMPTZ '2025-10-01 00:00:00Z')
 GROUP BY a.customer_id
)
SELECT c.customer_id,c.email,COALESCE(ac.account_count,0) AS account_count,
       COALESCE(cf.gross_volume,0) AS gross_volume,
       COALESCE(cf.net_recorded_flow,0) AS net_recorded_flow
FROM core.customers c LEFT JOIN account_counts ac USING (customer_id)
LEFT JOIN customer_flow cf USING (customer_id)
WITH DATA;
CREATE UNIQUE INDEX IF NOT EXISTS uq_mv_customer_flow
ON analytics.mv_customer_flow(customer_id);
SELECT customer_id,email,account_count,gross_volume,net_recorded_flow
FROM analytics.mv_customer_flow ORDER BY email;
SELECT c.first_name,c.email,COALESCE(ac.account_count,0) AS account_count,
       COALESCE(s.net_recorded_flow,0) AS net_recorded_flow,
       COALESCE(s.event_count,0) AS event_count
FROM core.customers c LEFT JOIN account_counts ac USING (customer_id)
LEFT JOIN core.accounts a ON a.customer_id=c.customer_id
LEFT JOIN LATERAL (SELECT COALESCE(SUM(core.fn_signed_amount(tx_type,amount)),0) AS net_recorded_flow,
                          COUNT(*) AS event_count
                   FROM core.transactions
                   WHERE account_id=a.account_id
                     AND tx_timestamp >= TIMESTAMPTZ '2025-09-01 00:00:00Z'
                     AND tx_timestamp < TIMESTAMPTZ '2025-10-01 00:00:00Z') s ON true
WHERE c.first_name IN ('John','Humberto')
ORDER BY c.email;
