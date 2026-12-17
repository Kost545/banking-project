-- Рейтинг продуктов по приросту активов за 90 дней
SELECT
    product_types.product_type_name,
    SUM(operations.amount) AS total_growth
FROM product_types
JOIN accounts ON product_types.product_type_id = accounts.product_type_id
JOIN operations ON accounts.account_id = operations.account_id
WHERE operations.operation_date >= CURRENT_DATE - INTERVAL '90 days'
GROUP BY product_types.product_type_name
ORDER BY total_growth DESC
