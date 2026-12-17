-- Для каждого клиента определить наиболее прибыльный продукт
SELECT
    clients.client_id,
    product_types.product_type_name
FROM clients
JOIN accounts ON clients.client_id = accounts.client_id
JOIN operations ON accounts.account_id = operations.account_id
JOIN product_types ON accounts.product_type_id = product_types.product_type_id
GROUP BY clients.client_id, product_types.product_type_name
HAVING SUM(operations.amount) = (
    SELECT MAX(sub.total_amount)
    FROM (
        SELECT
            SUM(operations.amount) AS total_amount
        FROM accounts
        JOIN operations ON accounts.account_id = operations.account_id
        WHERE accounts.client_id = clients.client_id
        GROUP BY accounts.product_type_id
    ) AS sub
)

