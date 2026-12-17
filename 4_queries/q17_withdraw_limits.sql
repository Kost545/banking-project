-- Клиенты с суммой снятий свыше 1000000 руб. за месяц
SELECT clients.client_id,
    SUM(operations.amount) AS total_withdrawals
FROM clients
JOIN accounts ON clients.client_id = accounts.client_id
JOIN operations ON accounts.account_id = operations.account_id
JOIN operation_types ON operations.operation_type_id = operation_types.operation_type_id
WHERE operation_types.operation_type_name = 'снятие'
    AND operations.operation_date >= NOW() - INTERVAL '1 month'
GROUP BY clients.client_id
HAVING SUM(operations.amount) > 1000000;
