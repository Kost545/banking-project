-- Пять клиентов с наибольшим оборотом операций за период
SELECT clients.client_id,
       SUM(ABS(operations.amount)) as total_turnover
FROM clients
JOIN accounts ON accounts.client_id = clients.client_id
JOIN operations ON accounts.account_id = operations.account_id
WHERE operations.operation_date >= ?
    AND operations.operation_date < ?
GROUP BY clients.client_id
ORDER BY total_turnover DESC
LIMIT 5
