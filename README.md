# Домашнее задание: Базы данных

## ER-диаграмма
```plantuml
@startuml
' Сущности справочников
entity "Типы продуктов" as product_types {
  * product_type_id : INTEGER
  --
  product_type_name : VARCHAR(50)
  description : TEXT
}

entity "Типы операций" as operation_types {
  * operation_type_id : INTEGER
  --
  operation_type_name : VARCHAR(50)
  description : TEXT
}

entity "Валюты" as currencies {
  * currency_id : INTEGER
  --
  currency_code : VARCHAR(3)
  currency_name : VARCHAR(50)
}

' Основные сущности
entity "Клиенты" as clients {
  * client_id : INTEGER
  --
  last_name : VARCHAR(100)
  first_name : VARCHAR(100)
  middle_name : VARCHAR(100)
  birth_date : DATE
  passport_series : VARCHAR(4)
  passport_number : VARCHAR(6)
  phone : VARCHAR(20)
  email : VARCHAR(100)
  created_at : TIMESTAMP
}

entity "Счета" as accounts {
  * account_id : INTEGER
  --
  # client_id : INTEGER
  # product_type_id : INTEGER
  # currency_id : INTEGER
  account_number : VARCHAR(20)
  open_date : DATE
  close_date : DATE
  is_active : BOOLEAN
}

entity "Процентные ставки" as interest_rates {
  * rate_id : INTEGER
  --
  # product_type_id : INTEGER
  rate_value : DECIMAL(5,2)
  start_date : DATE
  end_date : DATE
  is_active : BOOLEAN
}

entity "Операции" as operations {
  * operation_id : INTEGER
  --
  # account_id : INTEGER
  # operation_type_id : INTEGER
  operation_date : TIMESTAMP
  amount : DECIMAL(15,2)
  description : TEXT
}

' Связи
clients ||..o{ accounts : has
product_types ||..o{ accounts : defines
currencies ||..o{ accounts : uses

product_types ||..o{ interest_rates : has

accounts ||..o{ operations : has
operation_types ||..o{ operations : defines

@enduml
```

## DDL
```sql
-- Справочники
CREATE TABLE product_types (
    product_type_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_type_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE operation_types (
    operation_type_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    operation_type_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE currencies (
    currency_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    currency_code CHAR(3) NOT NULL UNIQUE,
    currency_name VARCHAR(50) NOT NULL,
    CONSTRAINT currencies_code_uppercase CHECK (currency_code ~ '^[A-Z]{3}$')
);

-- Основные сущности
CREATE TABLE clients (
    client_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    last_name VARCHAR(100) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    middle_name VARCHAR(100),
    birth_date DATE,
    passport_series VARCHAR(4) NOT NULL,
    passport_number VARCHAR(6) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100),
    created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT now(),
    CONSTRAINT clients_passport_unique UNIQUE (passport_series, passport_number),
    CONSTRAINT chk_passport_series_digits CHECK (passport_series ~ '^[0-9]{4}$'),
    CONSTRAINT chk_passport_number_digits CHECK (passport_number ~ '^[0-9]{6}$')
);

CREATE TABLE accounts (
    account_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    client_id INTEGER NOT NULL,
    product_type_id INTEGER NOT NULL,
    currency_id INTEGER NOT NULL,
    account_number VARCHAR(20) NOT NULL UNIQUE,
    open_date DATE NOT NULL,
    close_date DATE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT accounts_dates_check CHECK (close_date IS NULL OR close_date >= open_date)
);

CREATE TABLE interest_rates (
    rate_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_type_id INTEGER NOT NULL,
    rate_value DECIMAL(5,2) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT interest_rates_dates_check CHECK (end_date IS NULL OR end_date >= start_date)
);

CREATE TABLE operations (
    operation_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_id INTEGER NOT NULL,
    operation_type_id INTEGER NOT NULL,
    operation_date TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT now(),
    amount DECIMAL(15,2) NOT NULL,
    description TEXT,
    CONSTRAINT operations_amount_nonzero CHECK (amount <> 0)
);

-- Внешние ключи
ALTER TABLE accounts
    ADD CONSTRAINT fk_accounts_client FOREIGN KEY (client_id)
        REFERENCES clients (client_id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE accounts
    ADD CONSTRAINT fk_accounts_product_type FOREIGN KEY (product_type_id)
        REFERENCES product_types (product_type_id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE accounts
    ADD CONSTRAINT fk_accounts_currency FOREIGN KEY (currency_id)
        REFERENCES currencies (currency_id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE interest_rates
    ADD CONSTRAINT fk_rates_product_type FOREIGN KEY (product_type_id)
        REFERENCES product_types (product_type_id) ON UPDATE CASCADE ON DELETE CASCADE;

ALTER TABLE operations
    ADD CONSTRAINT fk_operations_account FOREIGN KEY (account_id)
        REFERENCES accounts (account_id) ON UPDATE CASCADE ON DELETE CASCADE;

ALTER TABLE operations
    ADD CONSTRAINT fk_operations_operation_type FOREIGN KEY (operation_type_id)
        REFERENCES operation_types (operation_type_id) ON UPDATE CASCADE ON DELETE RESTRICT;

-- Индексы
CREATE INDEX idx_accounts_client ON accounts (client_id);
CREATE INDEX idx_operations_account ON operations (account_id);
CREATE INDEX idx_interest_rates_product_type ON interest_rates (product_type_id);
CREATE INDEX idx_operations_account_date ON operations (account_id, operation_date DESC);
CREATE INDEX idx_operations_type ON operations (operation_type_id);
CREATE INDEX idx_accounts_active ON accounts (is_active) 
WHERE is_active = TRUE;
CREATE INDEX idx_operations_date_range ON operations (operation_date, account_id);
CREATE INDEX idx_interest_rates_dates ON interest_rates (product_type_id, start_date DESC, end_date);
CREATE INDEX idx_accounts_product_type ON accounts (product_type_id, is_active);
```

## Данные
```sql
-- Заполнение справочников
INSERT INTO product_types (product_type_name, description) VALUES
('Savings', 'Накопительный счет'),
('Current', 'Текущий/расчётный счёт'),
('Deposit', 'Вклад');

INSERT INTO operation_types (operation_type_name, description) VALUES
('Deposit', 'Зачисление на счёт'),
('Withdrawal', 'Списание со счёта'),
('Interest', 'Начисление процентов'),
('Fee', 'Комиссия/сбор');

INSERT INTO currencies (currency_code, currency_name) VALUES
('USD', 'US Dollar'),
('EUR', 'Euro'),
('RUB', 'Russian Ruble');

-- Клиенты
INSERT INTO clients (last_name, first_name, middle_name, birth_date, passport_series, passport_number, phone, email)
VALUES
('Иванов', 'Иван', 'Петрович', '1985-04-12', '1111', '123456', '+7-910-000-0001', 'ivanov@example.com'),
('Петрова', 'Анна', 'Сергеевна', '1990-11-05', '2222', '234567', '+7-910-000-0002', 'petrova@example.com'),
('Сидоров', 'Пётр', NULL, '1978-07-20', '3333', '345678', '+7-910-000-0003', 'sidorov@example.com');

-- Счета 
INSERT INTO accounts (client_id, product_type_id, currency_id, account_number, open_date, close_date, is_active)
VALUES
-- клиент 1: два счёта
(1, 1, 1, 'ACC000001', '2020-01-15', NULL, TRUE),
(1, 2, 1, 'ACC000002', '2021-06-10', NULL, TRUE),

-- клиент 2: два счёта
(2, 1, 2, 'ACC000003', '2019-12-01', NULL, TRUE),
(2, 3, 3, 'ACC000004', '2022-03-20', NULL, TRUE),
-- клиент 3: один счёт
(3, 3, 1, 'ACC000005', '2023-11-01', NULL, TRUE);

-- История ставок
INSERT INTO interest_rates (product_type_id, rate_value, start_date, end_date, is_active)
VALUES
-- Savings: старый и текущий
(1, 1.25, '2019-01-01', '2020-12-31', FALSE),
(1, 1.50, '2021-01-01', NULL, TRUE),

-- Deposit: текущая ставка
(3, 5.00, '2022-03-01', NULL, TRUE);

-- Используются operation_type_id: 1=Deposit, 2=Withdrawal, 3=Interest, 4=Fee
INSERT INTO operations (account_id, operation_type_id, operation_date, amount, description)
VALUES
-- Счёт ACC000001 (account_id = 1) — история: +1000, +500, +15 процентов, -15 комиссия
(1, 1, '2020-02-01 10:00:00', 1000.00, 'Первоначальное зачисление'),
(1, 1, '2020-06-01 09:30:00', 500.00, 'Пополнение'),
(1, 3, '2021-01-01 00:00:00', 15.00, 'Начисление процентов'),
(1, 4, '2021-01-02 12:00:00', -15.00, 'Коррекция комиссии'),

-- Счёт ACC000002 (account_id = 2) — +200
(2, 1, '2021-07-01 11:15:00', 200.00, 'Депозит при открытии'),

-- Счёт ACC000003 (account_id = 3) — +3000, +2000, -500, +500 (итог 5000)
(3, 1, '2020-01-05 08:00:00', 3000.00, 'Первичный депозит'),
(3, 1, '2021-05-10 14:20:00', 2000.00, 'Пополнение'),
(3, 2, '2021-12-01 10:00:00', -500.00, 'Частичное снятие'),
(3, 1, '2022-01-10 16:00:00', 500.00, 'Возврат средств'),

-- Счёт ACC000004 (account_id = 4) — +10000
(4, 1, '2022-04-01 09:00:00', 10000.00, 'Размещение депозита'),

-- Счёт ACC000005 (account_id = 5) — +100, -100 (итог 0)
(5, 1, '2023-11-15 10:30:00', 100.00, 'Открытие счёта'),
(5, 2, '2023-12-01 15:45:00', -100.00, 'Снятие наличных');
```

## SQL-запросы

### Запрос 1: Список всех активных вкладов или накопительных счетов конкретного клиента с названием продукта
```sql
-- Список всех активных вкладов или накопительных счетов конкретного клиента с названием продукта
SELECT clients.first_name,
    product_types.product_type_name
FROM accounts
JOIN clients ON accounts.client_id = clients.client_id
JOIN product_types ON accounts.product_type_id = product_types.product_type_id
WHERE accounts.is_active AND clients.client_id = ?

```

### Запрос 2: Все операции по выбранному счёту за период с названием продукта
```sql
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
```

### Запрос 3: Хронологическая история изменений процентной ставки для продуктов с активными счетами
```sql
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
```

### Запрос 4: Сумма начисленных процентов на конкретный счёт за период
```sql
-- Сумма начисленных процентов на конкретный счёт за период
SELECT SUM(operations.amount) AS total_interest
FROM operations
JOIN operation_types ON operation_types.operation_type_id = operations.operation_type_id
WHERE operation_types.operation_type_name = 'начисление процентов'
    AND operations.account_id = ?
    AND operations.operation_date >= ?  -- начало периода
    AND operations.operation_date <= ?  -- конец периода
```

### Запрос 5: Клиенты с хотя бы одним продуктом со ставкой выше указанного значения
```sql
-- Клиенты с хотя бы одним продуктом со ставкой выше указанного значения
SELECT DISTINCT clients.client_id
FROM clients
JOIN accounts ON accounts.client_id = clients.client_id
JOIN interest_rates ON accounts.product_type_id = interest_rates.product_type_id
WHERE interest_rates.is_active 
    AND accounts.is_active
    AND interest_rates.rate_value > ?
```

### Запрос 6: Общий объём средств на счетах определённого типа
```sql
-- Общий объём средств на счетах определённого типа
SELECT SUM(operations.amount)
FROM operations
JOIN accounts ON accounts.account_id = operations.account_id
JOIN product_types ON accounts.product_type_id = product_types.product_type_id
WHERE accounts.is_active 
    AND product_types.product_type_name = ?
```

### Запрос 7: Клиенты с более чем одним вкладом или счётом
```sql
-- Клиенты с более чем одним вкладом или счётом
SELECT clients.client_id
FROM clients
JOIN accounts ON accounts.client_id = clients.client_id
WHERE accounts.is_active
GROUP BY clients.client_id
HAVING COUNT(accounts.account_id) > 1
```

### Запрос 8: Количество операций за последний месяц по каждому клиенту
```sql
-- Количество операций за последний месяц по каждому клиенту
SELECT clients.client_id,
       COUNT(operations.operation_id) AS operations_count
FROM clients
LEFT JOIN accounts ON accounts.client_id = clients.client_id
LEFT JOIN operations ON accounts.account_id = operations.account_id
                  AND operations.operation_date >= DATE_TRUNC('month', CURRENT_DATE - INTERVAL '1 month')
                  AND operations.operation_date < DATE_TRUNC('month', CURRENT_DATE)
GROUP BY clients.client_id

```

### Запрос 9: Пять клиентов с наибольшим оборотом операций за период
```sql
-- Пять клиентов с наибольшим оборотом операций за период
SELECT clients.client_id,
       SUM(ABS(operations.amount)) as total_turnover
FROM clients
JOIN accounts ON accounts.client_id = clients.client_id
JOIN operations ON accounts.account_id = operations.account_id
WHERE operations.operation_date >= ?
    AND operations.operation_date < ?
GROUP BY clients.client_id
ORDER BY total_turnover DESC
LIMIT 5
```

### Запрос 10: Продукты, по которым ставка изменялась хотя бы раз за последний год
```sql
-- Продукты, по которым ставка изменялась хотя бы раз за последний год
SELECT DISTINCT
    product_types.product_type_id
FROM product_types
JOIN interest_rates ON product_types.product_type_id = interest_rates.product_type_id
WHERE interest_rates.start_date > CURRENT_DATE - INTERVAL '1 year'    
```

### Запрос 11: Счета без операций дольше указанного количества дней
```sql
-- Счета без операций дольше указанного количества дней
SELECT
    accounts.account_id,
    accounts.account_number
FROM accounts
LEFT JOIN operations ON accounts.account_id = operations.account_id
WHERE accounts.is_active = TRUE
    AND operations.operation_date < CURRENT_DATE - INTERVAL ?

```

### Запрос 12: Для каждого клиента определить наиболее прибыльный продукт
```sql
-- Для каждого клиента определить наиболее прибыльный продукт
SELECT
    clients.client_id,
    product_types.product_type_name
FROM clients
JOIN accounts ON clients.client_id = accounts.client_id
JOIN operations ON accounts.account_id = operations.account_id
JOIN product_types ON accounts.product_type_id = product_types.product_type_id
GROUP BY clients.client_id, product_types.product_type_name
HAVING SUM(operations.amount) = (
    SELECT MAX(sub.total_amount)
    FROM (
        SELECT
            SUM(operations.amount) AS total_amount
        FROM accounts
        JOIN operations ON accounts.account_id = operations.account_id
        WHERE accounts.client_id = clients.client_id
        GROUP BY accounts.product_type_id
    ) AS sub
)

```

### Запрос 13: Счета с подозрительно большим числом операций за короткий период
```sql
-- Счета с подозрительно большим числом операций за короткий период
SELECT
    accounts.account_id
FROM accounts
JOIN operations ON accounts.account_id = operations.account_id
WHERE operations.operation_date >= NOW() - INTERVAL '1 day'
GROUP BY accounts.account_id
HAVING COUNT(operations.operation_id) > 100
```

### Запрос 14: Клиенты с переводами, значительно превышающими средние значения по системе
```sql
-- Клиенты с переводами, значительно превышающими средние значения по системе
SELECT
    clients.client_id
FROM clients
JOIN accounts ON clients.client_id = accounts.client_id
JOIN operations ON accounts.account_id = operations.account_id
JOIN operation_types ON operations.operation_type_id = operation_types.operation_type_id
WHERE operation_types.operation_type_name = 'первод'
GROUP BY clients.client_id
HAVING SUM(operations.amount) > (
        SELECT AVG(SUM(operations.amount)) AS avg_transfers
        FROM operations
        JOIN operation_types ON operations.operation_type_id = operation_types.operation_type_id
        WHERE operation_types.operation_type_name = 'первод'
    )
```

### Запрос 15: Рейтинг продуктов по приросту активов за 90 дней
```sql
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
```

### Запрос 16: Клиенты с прибылью выше 250000 руб. и сумма налога 13%
```sql
-- Клиенты с прибылью выше 250000 руб. и сумма налога 13%
SELECT clients.client_id,
    SUM(operations.amount) AS total_profit,
    SUM(operations.amount) * 0.13 AS tax_amount
FROM clients
JOIN accounts ON clients.client_id = accounts.client_id
JOIN operations ON accounts.account_id = operations.account_id
GROUP BY clients.client_id
HAVING SUM(operations.amount) > 250000;
```

### Запрос 17: Клиенты с суммой снятий свыше 1000000 руб. за месяц
```sql
-- Клиенты с суммой снятий свыше 1000000 руб. за месяц
SELECT clients.client_id,
    SUM(operations.amount) AS total_withdrawals
FROM clients
JOIN accounts ON clients.client_id = accounts.client_id
JOIN operations ON accounts.account_id = operations.account_id
JOIN operation_types ON operations.operation_type_id = operation_types.operation_type_id
WHERE operation_types.operation_type_name = 'снятие'
    AND operations.operation_date >= NOW() - INTERVAL '1 month'
GROUP BY clients.client_id
HAVING SUM(operations.amount) > 1000000;
```

## Дополнительное задание: блокировка счетов

### DDL: Обновление структуры счетов для учета нового состояния 'заблокированный'
```sql
-- Обновление структуры счетов для учета нового состояния 'заблокированный'
CREATE TABLE accounts (
    account_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    client_id INTEGER NOT NULL,
    product_type_id INTEGER NOT NULL,
    currency_id INTEGER NOT NULL,
    account_number VARCHAR(20) NOT NULL UNIQUE,
    open_date DATE NOT NULL,
    close_date DATE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    is_blocked BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT accounts_dates_check CHECK (close_date IS NULL OR close_date >= open_date)
);
```

### Запрос 18: Вывести все счета клиента, доступные для операций, с суммой операций за октябрь 2025
```sql
-- Вывести все счета клиента, доступные для операций, с суммой операций за октябрь 2025
SELECT accounts.account_id,
    SUM(operations.amount) AS total_operations_october_2025
FROM accounts
LEFT JOIN operations ON accounts.account_id = operations.account_id
    AND operations.operation_date >= '2025-10-01'
    AND operations.operation_date < '2025-11-01'
WHERE accounts.client_id = ?
    AND accounts.is_active = TRUE
    AND accounts.is_blocked = FALSE
GROUP BY accounts.account_id;
```

### Запрос 19: Заблокировать счета с суммой операций за октябрь 2025 > 1_000_000 и вывести их
```sql
-- Заблокировать счета с суммой операций за октябрь 2025 > 1_000_000 и вывести их
WITH high_volume_accounts AS (
    SELECT accounts.account_id,
           SUM(ABS(operations.amount)) AS total_volume
    FROM accounts
    JOIN operations ON accounts.account_id = operations.account_id
    WHERE operations.operation_date >= '2025-10-01'
        AND operations.operation_date < '2025-11-01'
    GROUP BY accounts.account_id
    HAVING SUM(ABS(operations.amount)) > 1000000
)
UPDATE accounts
SET is_blocked = TRUE
FROM high_volume_accounts
WHERE accounts.account_id = high_volume_accounts.account_id
SELECT * FROM high_volume_accounts
```

### Запрос 20: Аналитика по каждому клиенту: суммы и количество операций для открытых и заблокированных счетов за октябрь 2025
```sql
-- Аналитика по каждому клиенту: суммы и количество операций для открытых и заблокированных счетов за октябрь 2025
SELECT 
    clients.client_id,
    CASE 
        WHEN accounts.is_blocked = TRUE THEN 'Заблокирован'
        ELSE 'Открыт'
    END AS account_status,
    COUNT(operations.operation_id) AS operations_count,
    SUM(operations.amount) AS total_amount,
    SUM(ABS(operations.amount)) AS total_volume
FROM clients
JOIN accounts ON clients.client_id = accounts.client_id
LEFT JOIN operations ON accounts.account_id = operations.account_id
    AND operations.operation_date >= '2025-10-01'
    AND operations.operation_date < '2025-11-01'
WHERE accounts.is_active = TRUE
GROUP BY clients.client_id, 
         accounts.is_blocked;
```
