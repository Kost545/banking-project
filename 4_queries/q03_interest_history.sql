-- Хронологическая история изменений процентной ставки для продуктов с активными счетами
SELECT DISTINCT
    interest_rates.rate_value,
    interest_rates.start_date,
    interest_rates.end_date
FROM interest_rates
JOIN product_types ON product_types.product_type_id = interest_rates.product_type_id
JOIN accounts ON product_types.product_type_id = accounts.product_type_id
WHERE accounts.is_active
ORDER BY interest_rates.start_date
