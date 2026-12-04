EXPLAIN (ANALYZE,BUFFERS)
SELECT transaction_id,amount,tx_type,tx_timestamp
FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
  AND tx_timestamp>=TIMESTAMPTZ '2025-09-01 00:00:00Z'
  AND tx_timestamp<TIMESTAMPTZ '2025-10-01 00:00:00Z'
ORDER BY tx_timestamp DESC;
CREATE INDEX IF NOT EXISTS idx_tx_account_time
ON core.transactions(account_id,tx_timestamp DESC) INCLUDE (amount,tx_type);
SELECT transaction_id,amount,tx_type,tx_timestamp
FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
  AND tx_timestamp>=TIMESTAMPTZ '2025-09-01 00:00:00Z'
  AND tx_timestamp<TIMESTAMPTZ '2025-10-01 00:00:00Z'
ORDER BY tx_timestamp DESC;
