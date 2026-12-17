-- Клиенты с переводами, значительно превышающими средние значения по системе
SELECT
    clients.client_id
FROM clients
JOIN accounts ON clients.client_id = accounts.client_id
JOIN operations ON accounts.account_id = operations.account_id
JOIN operation_types ON operations.operation_type_id = operation_types.operation_type_id
WHERE operation_types.operation_type_name = 'первод'
GROUP BY clients.client_id
HAVING SUM(operations.amount) > (
        SELECT AVG(SUM(operations.amount)) AS avg_transfers
        FROM operations
        JOIN operation_types ON operations.operation_type_id = operation_types.operation_type_id
        WHERE operation_types.operation_type_name = 'первод'
    )
