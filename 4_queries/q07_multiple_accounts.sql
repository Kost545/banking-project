-- Клиенты с более чем одним вкладом или счётом
SELECT clients.client_id
FROM clients
JOIN accounts ON accounts.client_id = clients.client_id
WHERE accounts.is_active
GROUP BY clients.client_id
HAVING COUNT(accounts.account_id) > 1
