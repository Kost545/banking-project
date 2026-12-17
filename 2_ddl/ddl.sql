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
