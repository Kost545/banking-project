-- Сумма начисленных процентов на конкретный счёт за период
SELECT SUM(operations.amount) AS total_interest
FROM operations
JOIN operation_types ON operation_types.operation_type_id = operations.operation_type_id
WHERE operation_types.operation_type_name = 'начисление процентов'
    AND operations.account_id = ?
    AND operations.operation_date >= ?  -- начало периода
    AND operations.operation_date <= ?  -- конец периода
