ALTER TABLE core.transactions ADD COLUMN IF NOT EXISTS notes text;

UPDATE core.transactions
SET notes = 'pago de servicios'
WHERE transaction_id = '10000000-0000-0000-0000-000000000001';

UPDATE core.transactions
SET notes = 'transferencia recibida'
WHERE transaction_id = '10000000-0000-0000-0000-000000000002';

CREATE INDEX IF NOT EXISTS idx_tx_notes_gin
ON core.transactions USING gin (to_tsvector('spanish', notes));

SELECT transaction_id, notes
FROM core.transactions
WHERE to_tsvector('spanish', notes) @@ to_tsquery('spanish', 'pago');

CREATE INDEX IF NOT EXISTS idx_tx_time_brin
ON core.transactions USING brin (tx_timestamp);

SELECT COUNT(*)
FROM core.transactions
WHERE tx_timestamp >= '2024-01-01' AND tx_timestamp < '2024-02-01';

CREATE SCHEMA IF NOT EXISTS reporting;

CREATE MATERIALIZED VIEW IF NOT EXISTS reporting.monthly_summary AS
SELECT
    DATE_TRUNC('month', tx_timestamp) AS summary_month,
    COUNT(*) AS tx_count,
    SUM(amount) AS total_amount
FROM core.transactions
GROUP BY DATE_TRUNC('month', tx_timestamp);

SELECT * FROM reporting.monthly_summary ORDER BY summary_month;

REFRESH MATERIALIZED VIEW reporting.monthly_summary;

SELECT * FROM reporting.monthly_summary ORDER BY summary_month;

SELECT
    (SELECT COUNT(*) FROM core.transactions WHERE tx_timestamp >= '2024-01-01' AND tx_timestamp < '2024-02-01') AS january_movements,
    (SELECT COUNT(*) FROM reporting.monthly_summary WHERE summary_month = '2024-01-01') AS summary_rows,
    (SELECT SUM(total_amount) FROM reporting.monthly_summary WHERE summary_month = '2024-01-01') AS summary_total;
