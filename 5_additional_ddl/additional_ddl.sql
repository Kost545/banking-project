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
