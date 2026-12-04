SELECT GROUPING(currency,account_type) AS subtotal_level,
       currency, account_type, COUNT(*) AS account_count, SUM(balance) AS balance_total
FROM core.accounts
GROUP BY CUBE(currency, account_type)
ORDER BY subtotal_level,currency,account_type;
SELECT GROUPING(currency, account_type) AS subtotal_level, SUM(balance) AS balance_total
FROM core.accounts
GROUP BY CUBE(currency, account_type)
ORDER BY subtotal_level DESC,currency,account_type;
