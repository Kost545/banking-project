-- Счета с подозрительно большим числом операций за короткий период
SELECT
    accounts.account_id
FROM accounts
JOIN operations ON accounts.account_id = operations.account_id
WHERE operations.operation_date >= NOW() - INTERVAL '1 day'
GROUP BY accounts.account_id
HAVING COUNT(operations.operation_id) > 100
