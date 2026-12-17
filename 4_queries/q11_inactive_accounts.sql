-- Счета без операций дольше указанного количества дней
SELECT
    accounts.account_id,
    accounts.account_number
FROM accounts
LEFT JOIN operations ON accounts.account_id = operations.account_id
WHERE accounts.is_active = TRUE
    AND operations.operation_date < CURRENT_DATE - INTERVAL ?

