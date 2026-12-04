CREATE MATERIALIZED VIEW IF NOT EXISTS reporting.monthly_tx_volume AS
SELECT
    DATE_TRUNC('month', tx_timestamp) AS volume_month,
    tx_type,
    COUNT(*) AS tx_count,
    SUM(amount) AS total_amount
FROM core.transactions
GROUP BY DATE_TRUNC('month', tx_timestamp), tx_type;

REFRESH MATERIALIZED VIEW reporting.monthly_tx_volume;

SELECT * FROM reporting.monthly_tx_volume ORDER BY volume_month, tx_type;

SELECT transaction_id, amount, tx_type, tx_timestamp
FROM core.transactions
WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
  AND tx_timestamp >= '2024-01-01'
  AND tx_timestamp < '2024-02-01'
ORDER BY tx_timestamp
LIMIT 10;

CREATE INDEX IF NOT EXISTS idx_tx_account_time
ON core.transactions (account_id, tx_timestamp);

SELECT event_id, event_type, recorded_at, payload
FROM audit.universal_cdc_ledger
WHERE event_type = 'BALANCE_UPDATED'
ORDER BY event_id;

SELECT
    (SELECT COUNT(*) FROM core.transactions WHERE tx_timestamp >= '2024-01-01' AND tx_timestamp < '2024-02-01') AS january_movements,
    (SELECT COUNT(*) FROM reporting.monthly_tx_volume WHERE volume_month = '2024-01-01') AS volume_rows,
    (SELECT SUM(total_amount) FROM reporting.monthly_tx_volume WHERE volume_month = '2024-01-01') AS volume_total,
    (SELECT COUNT(*) FROM audit.universal_cdc_ledger WHERE event_type = 'BALANCE_UPDATED') AS ledger_balance_events;
