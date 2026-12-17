-- Количество операций за последний месяц по каждому клиенту
SELECT clients.client_id,
       COUNT(operations.operation_id) AS operations_count
FROM clients
LEFT JOIN accounts ON accounts.client_id = clients.client_id
LEFT JOIN operations ON accounts.account_id = operations.account_id
                  AND operations.operation_date >= DATE_TRUNC('month', CURRENT_DATE - INTERVAL '1 month')
                  AND operations.operation_date < DATE_TRUNC('month', CURRENT_DATE)
GROUP BY clients.client_id

