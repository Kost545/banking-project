-- Вывести все счета клиента, доступные для операций, с суммой операций за октябрь 2025
SELECT accounts.account_id,
    SUM(operations.amount) AS total_operations_october_2025
FROM accounts
LEFT JOIN operations ON accounts.account_id = operations.account_id
    AND operations.operation_date >= '2025-10-01'
    AND operations.operation_date < '2025-11-01'
WHERE accounts.client_id = ?
    AND accounts.is_active = TRUE
    AND accounts.is_blocked = FALSE
GROUP BY accounts.account_id;
