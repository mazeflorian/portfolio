-- Seed data: 10 rows per table.
-- Clear password for every user: caroline123!!!
-- Hashed with bcrypt ($2y$, cost = 10 rounds).
-- Explicit UUIDs are used so foreign keys can be referenced deterministically.
-- Order matters: `accounts` is inserted first because every other table references it.
START TRANSACTION;

-- =====================================================================
-- accounts
-- =====================================================================
INSERT INTO
    `accounts` (balance, is_open, type, iban)
VALUES (
        1250.75,
        TRUE,
        'checking',
        'FR7600000000000000000000001'
    ),
    (
        8400.00,
        TRUE,
        'savings',
        'FR7600000000000000000000002'
    ),
    (
        3200.10,
        TRUE,
        'checking',
        'FR7600000000000000000000003'
    ),
    (
        15750.50,
        TRUE,
        'money_market',
        'FR7600000000000000000000004'
    ),
    (
        2000.00,
        FALSE,
        'checking',
        'FR7600000000000000000000005'
    ),
    (
        67200.00,
        TRUE,
        'brokerage',
        'FR7600000000000000000000006'
    ),
    (
        540.99,
        TRUE,
        'savings',
        'FR7600000000000000000000007'
    ),
    (
        2980.40,
        TRUE,
        'checking',
        'FR7600000000000000000000008'
    ),
    (
        11000.00,
        TRUE,
        'money_market',
        'FR7600000000000000000000009'
    ),
    (
        2005.25,
        TRUE,
        'checking',
        'FR7600000000000000000000010'
    );

-- =====================================================================
-- users
-- Password (clear): caroline123!!!  ->  bcrypt $2y$ cost 10
-- =====================================================================
INSERT INTO
    `users` (
        email,
        firstname,
        lastname,
        phone_number,
        address_line1,
        address_line2,
        city,
        postal_code,
        country,
        password_hash,
        scopes,
        is_financially_capable,
        account_id
    )
VALUES (
        'alice.martin@example.com',
        'Alice',
        'Martin',
        '601020',
        '12 Rue de la Paix',
        'Apt 3B',
        'Paris',
        '75002',
        'FR',
        '$2y$10$7zyAAB9kZIWGVtIcuPFU5e3I5cn/27j5Tjvq1VVCWcXePtOXSxQ7O',
        JSON_ARRAY('user'),
        TRUE,
        (SELECT id FROM accounts WHERE iban = 'FR7600000000000000000000001') 
    ),
    (
        'bruno.lefevre@example.com',
        'Bruno',
        'Lefevre',
        '601021',
        '5 Avenue Victor Hugo',
        NULL,
        'Lyon',
        '69002',
        'FR',
        '$2y$10$mvIo3/2kQnqL6zUe7GBNpOHiwaagTCX3awhoasDBYX.T95jl/rR5m',
        JSON_ARRAY('user'),
        TRUE,
        (SELECT id FROM accounts WHERE iban = 'FR7600000000000000000000002') 
    ),
    (
        'chloe.dubois@example.com',
        'Chloe',
        'Dubois',
        '601022',
        '8 Boulevard Saint-Michel',
        'Etage 4',
        'Marseille',
        '13006',
        'FR',
        '$2y$10$RWQFKWvY0Ps01wLIhBBh..AJfOZBsL5pM3FKcuHM9binN5CWvMD6i',
        JSON_ARRAY('user'),
        TRUE,
        (SELECT id FROM accounts WHERE iban = 'FR7600000000000000000000003') 
    ),
    (
        'boris.rose@gmail.com',
        'Boris',
        'Rose',
        '601023',
        '21 Rue Nationale',
        NULL,
        'Lille',
        '59000',
        'FR',
        '$2y$10$qSl75qbkwA4xRBBBv9Sl9.XdTyaOxH6kjiuGWDDNFpajkzf5BXzaG',
        JSON_ARRAY('user', 'admin'),
        TRUE,
        (SELECT id FROM accounts WHERE iban = 'FR7600000000000000000000004') 
    ),
    (
        'emma.fontaine@example.com',
        'Emma',
        'Fontaine',
        '601024',
        '3 Place Bellecour',
        'Apt 12',
        'Lyon',
        '69002',
        'FR',
        '$2y$10$pGKa6/.Y8BQZlzChsWNM3e9xwhNfgevzb2iS6TU4dvbAKqf2LE24a',
        JSON_ARRAY('user'),
        FALSE,
        (SELECT id FROM accounts WHERE iban = 'FR7600000000000000000000005') 
    );

-- =====================================================================
-- cards
-- NOTE: in init.sql `cards.account_id` is declared CHAR(26) while
-- `accounts.id` is CHAR(36); the 36-char UUIDs below rely on MySQL not
-- truncating in non-strict mode. Adjust the column to CHAR(36) if needed.
-- =====================================================================
INSERT INTO
    `cards` (
        account_id,
        card_number,
        expiry_month,
        expiry_year,
        is_active,
        network,
        card_type,
        last_four,
        card_token
    )
VALUES (
        (SELECT id FROM accounts WHERE iban = 'FR7600000000000000000000001'), 
        '4000000000000001',
        6,
        2028,
        TRUE,
        'visa',
        'debit',
        '0001',
        'tok_card_0000000000000001'
    ),
    (
        (SELECT id FROM accounts WHERE iban = 'FR7600000000000000000000002'),
        '4000000000000002',
        11,
        2027,
        TRUE,
        'visa',
        'credit',
        '0002',
        'tok_card_0000000000000002'
    ),
    (
        (SELECT id FROM accounts WHERE iban = 'FR7600000000000000000000003'),
        '5100000000000003',
        3,
        2029,
        TRUE,
        'mastercard',
        'debit',
        '0003',
        'tok_card_0000000000000003'
    ),
    (
         (SELECT id FROM accounts WHERE iban = 'FR7600000000000000000000004'),
        '5100000000000004',
        1,
        2026,
        FALSE,
        'mastercard',
        'credit',
        '0004',
        'tok_card_0000000000000004'
    ),
    (
         (SELECT id FROM accounts WHERE iban = 'FR7600000000000000000000005'),
        '3400000000000005',
        9,
        2030,
        TRUE,
        'amex',
        'credit',
        '0005',
        'tok_card_0000000000000005'
    );

-- =====================================================================
-- transactions
-- =====================================================================
INSERT INTO
    `transactions` (
        source_account,
        target_account,
        type,
        amount,
        currency,
        status,
        description
    )
VALUES (
        NULL,
        (SELECT id FROM accounts WHERE iban = 'FR7600000000000000000000001'),
        'deposit',
        50.00,
        'EUR',
        'completed',
        'Initial deposit'
    ),
    (
        (SELECT id FROM accounts WHERE iban = 'FR7600000000000000000000001'),
        (SELECT id FROM accounts WHERE iban = 'FR7600000000000000000000002'),
        'transfer',
        150.00,
        'EUR',
        'completed',
        'Transfer to savings'
    ),
    (
        (SELECT id FROM accounts WHERE iban = 'FR7600000000000000000000003'),
        NULL,
        'redrawal',
        80.00,
        'EUR',
        'completed',
        'ATM withdrawal'
    );

-- =====================================================================
-- credits
-- =====================================================================
INSERT INTO
    `credits` (
        account_id,
        credit_type,
        principal_amount,
        interest_rate,
        term_months,
        monthly_payment,
        outstanding_balance,
        status,
        start_date,
        end_date
    )
VALUES (
        (SELECT id FROM accounts WHERE iban = 'FR7600000000000000000000001'),
        'consumer',
        5000.00,
        0.0590,
        36,
        151.50,
        4200.00,
        'active',
        '2024-01-15',
        '2027-01-15'
    );
COMMIT;