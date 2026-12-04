SELECT
    t.transaction_id,
    a.account_number,
    a.currency,
    t.amount,
    AVG(t.amount) OVER (PARTITION BY t.account_id) AS account_average,
    AVG(t.amount) OVER (PARTITION BY a.currency) AS currency_average,
    SUM(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.tx_timestamp, t.transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_gross_volume
FROM core.transactions t
JOIN core.accounts a ON a.account_id = t.account_id
ORDER BY a.account_number, t.tx_timestamp, t.transaction_id;

SELECT
    account_id,
    AVG(amount) AS account_average
FROM core.transactions
WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
GROUP BY account_id;

SELECT
    a.currency,
    AVG(t.amount) AS currency_average
FROM core.transactions t
JOIN core.accounts a ON a.account_id = t.account_id
WHERE a.currency = 'USD'
GROUP BY a.currency;
