-- Клиенты с хотя бы одним продуктом со ставкой выше указанного значения
SELECT DISTINCT clients.client_id
FROM clients
JOIN accounts ON accounts.client_id = clients.client_id
JOIN interest_rates ON accounts.product_type_id = interest_rates.product_type_id
WHERE interest_rates.is_active 
    AND accounts.is_active
    AND interest_rates.rate_value > ?
