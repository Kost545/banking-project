-- Заблокировать счета с суммой операций за октябрь 2025 > 1_000_000 и вывести их
WITH high_volume_accounts AS (
    SELECT accounts.account_id,
           SUM(ABS(operations.amount)) AS total_volume
    FROM accounts
    JOIN operations ON accounts.account_id = operations.account_id
    WHERE operations.operation_date >= '2025-10-01'
        AND operations.operation_date < '2025-11-01'
    GROUP BY accounts.account_id
    HAVING SUM(ABS(operations.amount)) > 1000000
)
UPDATE accounts
SET is_blocked = TRUE
FROM high_volume_accounts
WHERE accounts.account_id = high_volume_accounts.account_id
SELECT * FROM high_volume_accounts
