-- ==============================================================
-- MoMo SMS Processing System
-- database_setup.sql
--
-- This implementation follows the team's ORIGINAL ERD.
-- It preserves the six original tables and the attributes shown
-- in the diagram. No additional columns have been introduced.
--
-- Target: MySQL 8.0.16+ (enforced CHECK constraints)
-- ==============================================================
--
-- ERD tables:
--   1. transaction_categories
--   2. transactions
--   3. sms_messages
--   4. users
--   5. transaction_participants
--   6. system_logs
--
-- Relationship implementation:
--   transaction_categories 1 ---- many transactions
--   sms_messages            1 ---- 0/1 transactions
--   users                   1 ---- many transaction_participants
--   transactions            1 ---- many transaction_participants
--   sms_messages            1 ---- many system_logs
--
-- The UNIQUE constraint on transactions.sms_id prevents more than
-- one transaction record from being linked to the same SMS.
-- sms_id is nullable because the original ERD does not mark it
-- NOT NULL. This also permits a stored SMS without an extracted
-- transaction (for example, an OTP notification).
-- ==============================================================

CREATE DATABASE IF NOT EXISTS momo_sms_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

 USE momo_sms_db;

-- Development reset: this removes existing data in these tables.
-- Comment out this section if you need to preserve existing data.
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS system_logs;
DROP TABLE IF EXISTS transaction_participants;
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS sms_messages;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS transaction_categories;
SET FOREIGN_KEY_CHECKS = 1;

-- ==============================================================
-- 1. TRANSACTION_CATEGORIES
-- ==============================================================
CREATE TABLE transaction_categories (
    category_id INT UNSIGNED AUTO_INCREMENT,
    category_name VARCHAR(50) NOT NULL
        COMMENT 'Name of the transaction category',
    direction VARCHAR(10) NULL
        COMMENT 'Direction of money movement: IN or OUT',
    sms_code VARCHAR(10) NULL
        COMMENT 'SMS or USSD code associated with the category',
    description VARCHAR(255) NULL
        COMMENT 'Description of the transaction category',

    PRIMARY KEY (category_id),
    CONSTRAINT uq_transaction_categories_name
        UNIQUE (category_name),
    CONSTRAINT chk_transaction_categories_direction
        CHECK (direction IS NULL OR direction IN ('IN', 'OUT'))
) ENGINE=InnoDB
  COMMENT='Categories used to classify MoMo transactions';

-- ==============================================================
-- 2. USERS
-- ==============================================================
CREATE TABLE users (
    user_id INT UNSIGNED AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL
        COMMENT 'Name of the customer or other transaction participant',
    phone_number VARCHAR(20) NULL
        COMMENT 'Phone number as represented in the source SMS',
    account_code VARCHAR(20) NULL
        COMMENT 'MoMo account code when available',
    user_type VARCHAR(20) NULL
        COMMENT 'Type of user, such as CUSTOMER, AGENT, or MERCHANT',
    created_at DATETIME NULL
        COMMENT 'Date and time the user record was created',

    PRIMARY KEY (user_id),
    INDEX idx_users_full_name (full_name),
    INDEX idx_users_phone_number (phone_number)
) ENGINE=InnoDB
  COMMENT='Customers and other parties involved in MoMo transactions';

-- ==============================================================
-- 3. SMS_MESSAGES
-- ==============================================================
CREATE TABLE sms_messages (
    sms_id INT UNSIGNED AUTO_INCREMENT,
    address VARCHAR(20) NULL
        COMMENT 'SMS sender address, for example M-Money',
    service_center VARCHAR(20) NULL
        COMMENT 'SMS service centre number from the XML',
    body TEXT NOT NULL
        COMMENT 'Original SMS content',
    date_received DATETIME NULL
        COMMENT 'Date and time the SMS was received',
    date_sent DATETIME NULL
        COMMENT 'Date and time recorded as the SMS sent time',
    read_status TINYINT NULL
        COMMENT 'Read status from the SMS data: 1 read, 0 unread',

    PRIMARY KEY (sms_id),
    CONSTRAINT chk_sms_messages_read_status
        CHECK (read_status IS NULL OR read_status IN (0, 1)),
    INDEX idx_sms_messages_date_received (date_received),
    INDEX idx_sms_messages_address (address)
) ENGINE=InnoDB
  COMMENT='Original SMS messages imported from the MoMo SMS backup';

-- ==============================================================
-- 4. TRANSACTIONS
-- ==============================================================
CREATE TABLE transactions (
    transaction_id INT UNSIGNED AUTO_INCREMENT,
    sms_id INT UNSIGNED NULL,
    category_id INT UNSIGNED NULL,
    external_tx_id VARCHAR(20) NULL
        COMMENT 'External transaction identifier captured from the SMS',
    amount DECIMAL(12,2) NOT NULL
        COMMENT 'Transaction amount',
    fee DECIMAL(10,2) NULL
        COMMENT 'Transaction fee',
    balance_after DECIMAL(12,2) NULL
        COMMENT 'Account balance after the transaction',
    currency VARCHAR(3) NULL
        COMMENT 'Currency code, for example RWF',
    transaction_date DATETIME NOT NULL
        COMMENT 'Date and time the transaction occurred',
    status VARCHAR(15) NULL
        COMMENT 'Transaction status',
    message VARCHAR(255) NULL
        COMMENT 'Short transaction description extracted from the SMS',

    PRIMARY KEY (transaction_id),

    CONSTRAINT fk_transactions_sms
        FOREIGN KEY (sms_id)
        REFERENCES sms_messages(sms_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_transactions_category
        FOREIGN KEY (category_id)
        REFERENCES transaction_categories(category_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    -- Implements at most one transaction per SMS.
    CONSTRAINT uq_transactions_sms UNIQUE (sms_id),

    CONSTRAINT chk_transactions_amount
        CHECK (amount >= 0),
    CONSTRAINT chk_transactions_fee
        CHECK (fee IS NULL OR fee >= 0),
    CONSTRAINT chk_transactions_balance
        CHECK (balance_after IS NULL OR balance_after >= 0),
    CONSTRAINT chk_transactions_status
        CHECK (
            status IS NULL OR
            status IN ('PENDING', 'COMPLETED', 'FAILED', 'REVERSED')
        ),

    INDEX idx_transactions_category_date (category_id, transaction_date),
    INDEX idx_transactions_date (transaction_date),
    INDEX idx_transactions_external_tx_id (external_tx_id)
) ENGINE=InnoDB
  COMMENT='Financial transactions extracted from SMS messages';

-- ==============================================================
-- 5. TRANSACTION_PARTICIPANTS
-- Junction table for the many-to-many relationship between
-- users and transactions.
-- ==============================================================
CREATE TABLE transaction_participants (
    participant_id INT UNSIGNED AUTO_INCREMENT,
    transaction_id INT UNSIGNED NULL,
    user_id INT UNSIGNED NULL,
    role VARCHAR(10) NULL
        COMMENT 'Participant role, for example SENDER or RECEIVER',

    PRIMARY KEY (participant_id),

    CONSTRAINT fk_transaction_participants_transaction
        FOREIGN KEY (transaction_id)
        REFERENCES transactions(transaction_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_transaction_participants_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT uq_transaction_participant_role
        UNIQUE (transaction_id, user_id, role),

    CONSTRAINT chk_transaction_participants_role
        CHECK (
            role IS NULL OR
            role IN ('SENDER', 'RECEIVER', 'AGENT', 'OTHER')
        ),

    INDEX idx_transaction_participants_user (user_id),
    INDEX idx_transaction_participants_transaction (transaction_id)
) ENGINE=InnoDB
  COMMENT='Junction table linking users to transactions and identifying their roles';

-- ==============================================================
-- 6. SYSTEM_LOGS
-- ==============================================================
CREATE TABLE system_logs (
    log_id INT UNSIGNED AUTO_INCREMENT,
    sms_id INT UNSIGNED NULL,
    log_level VARCHAR(10) NULL
        COMMENT 'Severity level of the system log',
    event_type VARCHAR(50) NULL
        COMMENT 'Type of processing event',
    log_message TEXT NULL
        COMMENT 'Details about the processing event',
    created_at DATETIME NULL
        COMMENT 'Date and time the system event was recorded',

    PRIMARY KEY (log_id),

    CONSTRAINT fk_system_logs_sms
        FOREIGN KEY (sms_id)
        REFERENCES sms_messages(sms_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT chk_system_logs_level
        CHECK (
            log_level IS NULL OR
            log_level IN ('INFO', 'WARNING', 'ERROR', 'DEBUG')
        ),

    INDEX idx_system_logs_sms_created (sms_id, created_at),
    INDEX idx_system_logs_level (log_level)
) ENGINE=InnoDB
  COMMENT='System activity and processing logs for SMS messages';

-- ==============================================================
-- SAMPLE DATA
-- At least five sample records are inserted into every table.
-- The examples represent formats found in the supplied XML.
-- They are test data, not a complete import of all XML messages.
-- ==============================================================

INSERT INTO transaction_categories
(category_id, category_name, direction, sms_code, description)
VALUES
(1, 'Money Transfer', 'OUT', '*165*S', 'Money transferred to another MoMo user'),
(2, 'Payment', 'OUT', 'TxId', 'Payment made to a person or service'),
(3, 'Cash Deposit', 'IN', '*113*R', 'Cash or bank deposit added to the MoMo account'),
(4, 'Incoming Transfer', 'IN', NULL, 'Money received from another MoMo user'),
(5, 'Withdrawal', 'OUT', NULL, 'Money withdrawn from the MoMo account');

INSERT INTO users
(user_id, full_name, phone_number, account_code, user_type, created_at)
VALUES
(1, 'Jane Smith', '250790111111', '36521838', 'CUSTOMER', '2024-05-10 09:00:00'),
(2, 'Samuel Carter', '250791222222', '36521839', 'CUSTOMER', '2024-05-10 09:05:00'),
(3, 'Alex Doe', '250792333333', '36521840', 'CUSTOMER', '2024-05-10 09:10:00'),
(4, 'Robert Brown', '250793444444', '36521841', 'CUSTOMER', '2024-05-10 09:15:00'),
(5, 'Agent Sophia', '250790777777', 'AGENT0005', 'AGENT', '2024-05-10 09:20:00');

INSERT INTO sms_messages
(sms_id, address, service_center, body, date_received, date_sent, read_status)
VALUES
(1, 'M-Money', '+250788110381',
 '*165*S*10000 RWF transferred to Samuel Carter (250791222222) from 36521838 at 2024-05-11 20:34:47. Fee was: 100 RWF. New balance: 28300 RWF.',
 '2024-05-11 20:34:55', '2024-05-11 20:34:47', 1),

(2, 'M-Money', '+250788110381',
 'TxId: 73214484437. Your payment of 1000 RWF to Jane Smith has been completed at 2024-05-10 16:31:39. Your new balance: 1000 RWF. Fee was 0 RWF.',
 '2024-05-10 16:31:46', '2024-05-10 16:31:38', 1),

(3, 'M-Money', '+250788110381',
 '*113*R*A bank deposit of 40000 RWF has been added to your mobile money account at 2024-05-11 18:43:49. Your NEW BALANCE: 40400 RWF.',
 '2024-05-11 18:45:36', '2024-05-11 18:43:49', 1),

(4, 'M-Money', '+250788110381',
 'You have received 2000 RWF from Jane Smith on your mobile money account at 2024-05-10 16:30:51. Your new balance: 2000 RWF. Financial Transaction Id: 76662021700.',
 '2024-05-10 16:30:58', '2024-05-10 16:30:51', 1),

(5, 'M-Money', '+250788110381',
 'You have via agent Agent Sophia withdrawn 20000 RWF from your mobile money account at 2024-05-26 02:10:27. New balance: 6400 RWF. Fee paid: 350 RWF.',
 '2024-05-26 02:10:34', '2024-05-26 02:10:27', 1),

(6, 'M-Money', '+250788110381',
 'Dear Customer, your MTN MoMo application one-time password is 2476. Do not share your OTP.',
 '2024-05-26 13:17:31', '2024-05-26 13:17:23', 1);

INSERT INTO transactions
(transaction_id, sms_id, category_id, external_tx_id, amount, fee,
 balance_after, currency, transaction_date, status, message)
VALUES
(1, 1, 1, '76662021701', 10000.00, 100.00, 28300.00, 'RWF',
 '2024-05-11 20:34:47', 'COMPLETED', 'Transfer to Samuel Carter'),

(2, 2, 2, '73214484437', 1000.00, 0.00, 1000.00, 'RWF',
 '2024-05-10 16:31:39', 'COMPLETED', 'Payment to Jane Smith'),

(3, 3, 3, '250795963036', 40000.00, 0.00, 40400.00, 'RWF',
 '2024-05-11 18:43:49', 'COMPLETED', 'Bank cash deposit'),

(4, 4, 4, '76662021700', 2000.00, 0.00, 2000.00, 'RWF',
 '2024-05-10 16:30:51', 'COMPLETED', 'Money received from Jane Smith'),

(5, 5, 5, '14098463509', 20000.00, 350.00, 6400.00, 'RWF',
 '2024-05-26 02:10:27', 'COMPLETED', 'Cash withdrawal through agent');

INSERT INTO transaction_participants
(participant_id, transaction_id, user_id, role)
VALUES
(1, 1, 1, 'SENDER'),
(2, 1, 2, 'RECEIVER'),
(3, 2, 1, 'SENDER'),
(4, 2, 3, 'RECEIVER'),
(5, 3, 1, 'RECEIVER'),
(6, 4, 2, 'SENDER'),
(7, 4, 1, 'RECEIVER'),
(8, 5, 1, 'SENDER'),
(9, 5, 5, 'AGENT');

INSERT INTO system_logs
(log_id, sms_id, log_level, event_type, log_message, created_at)
VALUES
(1, 1, 'INFO', 'SMS_RECEIVED', 'Transfer SMS received from M-Money.', '2024-05-11 20:34:56'),
(2, 2, 'INFO', 'TRANSACTION_PARSED', 'Payment details extracted successfully.', '2024-05-10 16:31:47'),
(3, 3, 'INFO', 'TRANSACTION_PARSED', 'Cash deposit amount and balance extracted.', '2024-05-11 18:45:37'),
(4, 4, 'WARNING', 'PARTICIPANT_REVIEW', 'Participant details should be checked against the source message.', '2024-05-10 16:31:00'),
(5, 5, 'INFO', 'TRANSACTION_PARSED', 'Withdrawal and agent details extracted successfully.', '2024-05-26 02:10:35'),
(6, 6, 'INFO', 'SMS_RECEIVED', 'OTP message stored as SMS; no transaction record created.', '2024-05-26 13:17:32');

-- ==============================================================
-- BASIC READ QUERIES
-- Use these for testing and screenshots in the report.
-- ==============================================================

-- 1. View all transaction categories.
SELECT * FROM transaction_categories;

-- 2. View all users.
SELECT * FROM users;

-- 3. View all received SMS messages.
SELECT * FROM sms_messages ORDER BY date_received;

-- 4. View transactions with their category and related SMS.
SELECT
    t.transaction_id,
    t.external_tx_id,
    c.category_name,
    c.direction,
    t.amount,
    t.fee,
    t.balance_after,
    t.currency,
    t.transaction_date,
    t.status,
    s.address,
    s.date_received
FROM transactions AS t
LEFT JOIN transaction_categories AS c
    ON t.category_id = c.category_id
LEFT JOIN sms_messages AS s
    ON t.sms_id = s.sms_id
ORDER BY t.transaction_date;

-- 5. View transaction participants.
SELECT
    t.transaction_id,
    c.category_name,
    u.full_name,
    tp.role
FROM transaction_participants AS tp
JOIN transactions AS t
    ON tp.transaction_id = t.transaction_id
JOIN users AS u
    ON tp.user_id = u.user_id
LEFT JOIN transaction_categories AS c
    ON t.category_id = c.category_id
ORDER BY t.transaction_id, tp.role;

-- 6. View system logs with their SMS message.
SELECT
    l.log_id,
    l.log_level,
    l.event_type,
    l.log_message,
    l.created_at,
    s.sms_id,
    s.address
FROM system_logs AS l
LEFT JOIN sms_messages AS s
    ON l.sms_id = s.sms_id
ORDER BY l.created_at;

-- ==============================================================
-- CRUD TEST
-- Run each statement and capture the displayed results.
-- ==============================================================

-- CREATE: insert a separate test SMS.
INSERT INTO sms_messages
(address, service_center, body, date_received, date_sent, read_status)
VALUES
('M-Money', '+250788110381', 'TEST SMS - CRUD create operation',
 NOW(), NOW(), 0);

-- READ: find the test SMS.
SELECT sms_id, address, body, read_status
FROM sms_messages
WHERE body = 'TEST SMS - CRUD create operation';

-- UPDATE: mark the test SMS as read.
UPDATE sms_messages
SET read_status = 1
WHERE body = 'TEST SMS - CRUD create operation';

-- READ: confirm the update.
SELECT sms_id, body, read_status
FROM sms_messages
WHERE body = 'TEST SMS - CRUD create operation';

-- DELETE: remove the dedicated test SMS.
DELETE FROM sms_messages
WHERE body = 'TEST SMS - CRUD create operation';

-- READ: expected result is zero rows.
SELECT sms_id, body
FROM sms_messages
WHERE body = 'TEST SMS - CRUD create operation';

-- ==============================================================
-- CONSTRAINT TESTS
-- The following statements are commented because they are
-- EXPECTED to fail. Uncomment and run individually to demonstrate
-- that the database rejects invalid data.
-- ==============================================================

-- Invalid category direction: expected CHECK constraint error.
-- INSERT INTO transaction_categories (category_name, direction)
-- VALUES ('Invalid Category', 'SIDEWAYS');

-- Negative transaction amount: expected CHECK constraint error.
-- INSERT INTO transactions (category_id, amount, transaction_date)
-- VALUES (1, -50.00, NOW());

-- Invalid participant role: expected CHECK constraint error.
-- INSERT INTO transaction_participants (transaction_id, user_id, role)
-- VALUES (1, 1, 'OWNER');

-- Invalid SMS read status: expected CHECK constraint error.
-- INSERT INTO sms_messages (body, read_status)
-- VALUES ('Invalid read status test', 5);

-- Non-existent SMS reference: expected FOREIGN KEY constraint error.
-- INSERT INTO system_logs (sms_id, log_level, event_type)
-- VALUES (999999, 'INFO', 'INVALID_REFERENCE');

-- Duplicate category name: expected UNIQUE constraint error.
-- INSERT INTO transaction_categories (category_name, direction)
-- VALUES ('Money Transfer', 'OUT');

-- ==============================================================
-- ROW COUNTS: should show at least five records in every table.
-- ==============================================================

SELECT 'transaction_categories' AS table_name, COUNT(*) AS total_records
FROM transaction_categories
UNION ALL
SELECT 'transactions', COUNT(*) FROM transactions
UNION ALL
SELECT 'sms_messages', COUNT(*) FROM sms_messages
UNION ALL
SELECT 'users', COUNT(*) FROM users
UNION ALL
SELECT 'transaction_participants', COUNT(*) FROM transaction_participants
UNION ALL
SELECT 'system_logs', COUNT(*) FROM system_logs;
