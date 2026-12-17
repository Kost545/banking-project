-- Продукты, по которым ставка изменялась хотя бы раз за последний год
SELECT DISTINCT
    product_types.product_type_id
FROM product_types
JOIN interest_rates ON product_types.product_type_id = interest_rates.product_type_id
WHERE interest_rates.start_date > CURRENT_DATE - INTERVAL '1 year'    
