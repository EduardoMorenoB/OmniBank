SELECT account_number, account_type, currency, balance
FROM core.accounts
WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';

SELECT transaction_id, amount, tx_type, tx_timestamp
FROM core.transactions
WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
  AND tx_timestamp >= '2024-01-01'
  AND tx_timestamp < '2024-02-01'
ORDER BY tx_timestamp
LIMIT 10;

SELECT
    COUNT(*) AS movements,
    SUM(CASE WHEN tx_type = 'debit' THEN amount ELSE 0 END) AS total_debits,
    SUM(CASE WHEN tx_type = 'credit' THEN amount ELSE 0 END) AS total_credits
FROM core.transactions
WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
  AND tx_timestamp >= '2024-01-01'
  AND tx_timestamp < '2024-02-01';

CREATE INDEX IF NOT EXISTS idx_tx_account_time
ON core.transactions (account_id, tx_timestamp);

CREATE INDEX IF NOT EXISTS idx_tx_debit_recent
ON core.transactions (account_id, tx_timestamp)
WHERE tx_type = 'debit';

SELECT
    a.account_number,
    a.account_type,
    t.transaction_id,
    t.tx_timestamp,
    t.tx_type,
    t.amount
FROM core.accounts a
JOIN core.transactions t ON t.account_id = a.account_id
WHERE a.account_number = '10000001';
