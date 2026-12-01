-- ============================================================
-- MoMo SMS DATABASE TESTING
-- Project: MoMo SMS Data Processing System
-- Database: momo_sms_db
-- Based on the team's original Entity Relationship Diagram
-- ============================================================
--
-- PURPOSE:
-- This file contains eight SQL tests performed to verify
-- the database operations, data integrity and constraints.
--
-- PREREQUISITE:
-- Execute database_setup.sql before running these tests.
--
-- IMPORTANT:
-- Run each test separately when collecting screenshots.
-- Tests 1-4 demonstrate CRUD operations.
-- Tests 5-8 demonstrate database constraints.
-- ============================================================


-- ============================================================
-- TEST 1: CREATE OPERATION
-- PURPOSE:
-- Verify that the database can insert a new SMS message
-- into the sms_messages table.
--
-- EXPECTED RESULT:
-- A new SMS record should be inserted successfully.

-- ============================================================

INSERT INTO sms_messages
(address, service_center, body, date_received, date_sent, read_status)
VALUES
('M-Money', '+250788110381',
 'TEST SMS - CRUD CREATE', NOW(), NOW(), 0);

-- Refer to screenshot 01_CREATE
-- ============================================================
-- TEST 2: READ OPERATION
-- PURPOSE:
-- Retrieve the newly inserted SMS message using its body.
--
-- EXPECTED RESULT:
-- The inserted SMS record should be displayed.
-- ============================================================

SELECT *
FROM sms_messages
WHERE body = 'TEST SMS - CRUD CREATE';

-- Refer to screenshot 02_READ

-- ============================================================
-- TEST 3: UPDATE OPERATION
-- PURPOSE:
-- Update the read_status of the test SMS message.
-- The value changes from 0 (unread) to 1 (read).
--
-- EXPECTED RESULT:
-- The SMS read_status should become 1.
-- ============================================================

UPDATE sms_messages
SET read_status = 1
WHERE body = 'TEST SMS - CRUD CREATE';

-- Refer to screenshot 03_UPDATE
-- ============================================================
-- TEST 4: DELETE OPERATION
-- PURPOSE:
-- Delete the test SMS message from the sms_messages table.
--
-- EXPECTED RESULT:
-- The test SMS should no longer exist in the table.
-- ============================================================

DELETE FROM sms_messages
WHERE body = 'TEST SMS - CRUD CREATE';

-- Refer to screenshot 04_DELETE
-- ============================================================
-- TEST 5: CHECK CONSTRAINT - NEGATIVE TRANSACTION AMOUNT
-- PURPOSE:
-- Verify that the database prevents transactions
-- from being inserted with a negative amount.
--
-- EXPECTED RESULT:
-- MySQL should reject the insertion because of the
-- CHECK constraint requiring amount >= 0.
-- ============================================================

INSERT INTO transactions
(sms_id, category_id, amount, transaction_date, status)
VALUES
(6, 1, -500, NOW(), 'COMPLETED');

-- Refer to screenshot 05_CHECK_CONSTRAINT
-- ============================================================
-- TEST 6: CHECK CONSTRAINT - INVALID PARTICIPANT ROLE
-- PURPOSE:
-- Verify that only permitted transaction participant
-- roles can be stored in the database.
--
-- EXPECTED RESULT:
-- MySQL should reject 'OWNER' because it is not an
-- allowed participant role.
-- ============================================================

INSERT INTO transaction_participants
(transaction_id, user_id, role)
VALUES
(1, 1, 'OWNER');

-- Refer to screenshot 06_CHECK_CONSTRAINT
-- ============================================================
-- TEST 7: UNIQUE CONSTRAINT - DUPLICATE CATEGORY
-- PURPOSE:
-- Verify that the database prevents duplicate
-- transaction category names.
--
-- EXPECTED RESULT:
-- MySQL should reject the insertion because
-- 'Money Transfer' already exists.
-- ============================================================

INSERT INTO transaction_categories
(category_name, direction)
VALUES
('Money Transfer', 'OUT');

-- Refer to screenshot 07_UNIQUE_CONSTRAINT
-- ============================================================
-- TEST 8: FOREIGN KEY CONSTRAINT - INVALID SMS REFERENCE
-- PURPOSE:
-- Verify that system_logs cannot reference an SMS
-- message that does not exist in sms_messages.
--
-- EXPECTED RESULT:
-- MySQL should reject the insertion because
-- SMS ID 999999 does not exist.
-- ============================================================

INSERT INTO system_logs
(sms_id, log_level, event_type)
VALUES
(999999, 'INFO', 'INVALID_REFERENCE');

-- Refer to screenshot 08_FOREIGN_KEY_CONSTRAINT
-- ============================================================
-- END OF DATABASE TESTING
-- ============================================================
