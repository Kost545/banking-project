-- Аналитика по каждому клиенту: суммы и количество операций для открытых и заблокированных счетов за октябрь 2025
SELECT 
    clients.client_id,
    CASE 
        WHEN accounts.is_blocked = TRUE THEN 'Заблокирован'
        ELSE 'Открыт'
    END AS account_status,
    COUNT(operations.operation_id) AS operations_count,
    SUM(operations.amount) AS total_amount,
    SUM(ABS(operations.amount)) AS total_volume
FROM clients
JOIN accounts ON clients.client_id = accounts.client_id
LEFT JOIN operations ON accounts.account_id = operations.account_id
    AND operations.operation_date >= '2025-10-01'
    AND operations.operation_date < '2025-11-01'
WHERE accounts.is_active = TRUE
GROUP BY clients.client_id, 
         accounts.is_blocked;
