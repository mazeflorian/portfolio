START TRANSACTION;
DROP TABLE IF EXISTS `users`;
DROP TABLE IF EXISTS `transactions`;
DROP TABLE IF EXISTS `credits`;
DROP TABLE IF EXISTS `cards`;
DROP TABLE IF EXISTS `accounts`;


-- Atomicity Coherence Indivisibility Durability --
CREATE TABLE
    IF NOT EXISTS `accounts` (
        id CHAR(36) NOT NULL DEFAULT (UUID ()),
        balance DECIMAL(15, 2) NULL DEFAULT 0.00,
        is_open BOOLEAN NOT NULL DEFAULT TRUE,
        owner_id VARCHAR(36) NULL DEFAULT NULL,
        type ENUM (
            'checking',
            'savings',
            'money_market',
            'brokerage'
        ) DEFAULT 'checking',
        iban VARCHAR(34) NOT NULL UNIQUE,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        PRIMARY KEY (id)
    );

-- Tables cards and transactions reference table accounts so they need to be placed
-- after the table transactions when being created ...
CREATE TABLE
    IF NOT EXISTS `cards` (
        id CHAR(36) NOT NULL DEFAULT (UUID ()),
        account_id CHAR(36) NOT NULL,
        card_number CHAR(16) NOT NULL UNIQUE,
        expiry_month TINYINT UNSIGNED NOT NULL,
        expiry_year SMALLINT UNSIGNED NOT NULL,
        is_active BOOLEAN NOT NULL DEFAULT TRUE,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        network ENUM ('visa', 'mastercard', 'amex', 'discover') NOT NULL,
        card_type ENUM ('credit', 'debit') NOT NULL DEFAULT 'debit',
        last_four CHAR(4) NOT NULL,
        card_token VARCHAR(255) NOT NULL UNIQUE, -- PCI-DSS
        PRIMARY KEY (id),
        CONSTRAINT fk_card_account FOREIGN KEY (account_id) REFERENCES accounts (id) 
            ON DELETE CASCADE ON UPDATE CASCADE
    );
CREATE TABLE
    IF NOT EXISTS `transactions` (
        id CHAR(36) NOT NULL DEFAULT (UUID ()),
        source_account CHAR(36) NULL,
        target_account CHAR(36) NULL,
        type ENUM ('deposit', 'redrawal', 'transfer', 'payment') NOT NULL,
        amount DECIMAL(15, 2) NOT NULL,
        currency CHAR(3) NOT NULL DEFAULT 'EUR', -- ISO 4217 
        status ENUM ('pending', 'completed', 'failed', 'canceled') NOT NULL DEFAULT 'pending',
        description VARCHAR(255) NULL, -- pattern, label 
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        PRIMARY KEY (id),
        CONSTRAINT fk_tx_source FOREIGN KEY (source_account) REFERENCES accounts (id) ON DELETE RESTRICT ON UPDATE CASCADE,
        CONSTRAINT fk_tx_target FOREIGN KEY (target_account) REFERENCES accounts (id) ON DELETE RESTRICT ON UPDATE CASCADE,
        CONSTRAINT chk_tx_amount CHECK (amount > 0)
    );
CREATE TABLE
    IF NOT EXISTS `users` (
        id CHAR(36) NOT NULL DEFAULT (UUID ()),
        email VARCHAR(100) NOT NULL UNIQUE,
        firstname VARCHAR(30) NOT NULL,
        lastname VARCHAR(30) NOT NULL,
        phone_number VARCHAR(6) NOT NULL,
        address_line1 VARCHAR(100) NOT NULL, -- street number et street name
        address_line2 VARCHAR(100) NULL, -- storey/floor
        city VARCHAR(80) NOT NULL,
        postal_code VARCHAR(20) NOT NULL,
        country VARCHAR(2) NOT NULL DEFAULT 'FR', -- ISO 3166
        password_hash VARCHAR(255) NOT NULL,
        scopes JSON NOT NULL DEFAULT (JSON_ARRAY ()),
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        is_financially_capable BOOLEAN NOT NULL DEFAULT TRUE,
        last_login_at TIMESTAMP NULL DEFAULT NULL,
        updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        account_id CHAR(36) NOT NULL,
        CONSTRAINT fk_user_account FOREIGN KEY (account_id) REFERENCES accounts (id) ON DELETE RESTRICT,
        PRIMARY KEY (id)
    );


CREATE TABLE IF NOT EXISTS `credits` (
    id CHAR(36) NOT NULL DEFAULT (UUID ()),
    account_id CHAR(36) NOT NULL, 
    credit_type ENUM('consumer', 'mortgage', 'student','auto') NOT NULL,
    principal_amount DECIMAL(15,2) NOT NULL,
    interest_rate DECIMAL(5,4) NOT NULL, -- yearly year for interest
    term_months SMALLINT UNSIGNED NOT NULL, 
    monthly_payment DECIMAL(15,2) NOT NULL,
    outstanding_balance DECIMAL(15,2) NOT NULL,
    status ENUM('pending', 'active', 'paid off', 'defaulted') 
        NOT NULL DEFAULT 'pending',
    start_date DATE NOT NULL, 
    end_date DATE NOT NULL, 
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_credit_account FOREIGN KEY (account_id) REFERENCES accounts(id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    PRIMARY KEY(id)
    
);


COMMIT;
