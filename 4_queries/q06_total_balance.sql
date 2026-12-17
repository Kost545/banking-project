-- Общий объём средств на счетах определённого типа
SELECT SUM(operations.amount)
FROM operations
JOIN accounts ON accounts.account_id = operations.account_id
JOIN product_types ON accounts.product_type_id = product_types.product_type_id
WHERE accounts.is_active 
    AND product_types.product_type_name = ?
