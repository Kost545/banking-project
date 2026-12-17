-- Список всех активных вкладов или накопительных счетов конкретного клиента с названием продукта
SELECT clients.first_name,
    product_types.product_type_name
FROM accounts
JOIN clients ON accounts.client_id = clients.client_id
JOIN product_types ON accounts.product_type_id = product_types.product_type_id
WHERE accounts.is_active AND clients.client_id = ?

