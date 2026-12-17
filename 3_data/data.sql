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
