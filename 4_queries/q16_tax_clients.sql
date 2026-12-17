-- Клиенты с прибылью выше 250000 руб. и сумма налога 13%
SELECT clients.client_id,
    SUM(operations.amount) AS total_profit,
    SUM(operations.amount) * 0.13 AS tax_amount
FROM clients
JOIN accounts ON clients.client_id = accounts.client_id
JOIN operations ON accounts.account_id = operations.account_id
GROUP BY clients.client_id
HAVING SUM(operations.amount) > 250000;
