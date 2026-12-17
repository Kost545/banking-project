-- Все операции по выбранному счёту за период с названием продукта
SELECT operations.operation_date,
       operations.amount,
       operations.description,
       product_types.product_type_name
FROM operations
JOIN accounts ON operations.account_id = accounts.account_id
JOIN product_types ON accounts.product_type_id = product_types.product_type_id
WHERE accounts.account_id = ?  -- конкретный счёт
  AND operations.operation_date >= ?  -- начало периода
  AND operations.operation_date < ?   -- конец периода (не включая)
