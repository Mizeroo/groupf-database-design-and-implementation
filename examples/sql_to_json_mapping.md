
# MoMo SMS Processing System
## SQL-to-JSON Mapping Documentation

### 1. Introduction

This document explains how the relational database of the MoMo SMS Processing System is represented using JSON.

The database contains six tables:

1. transaction_categories
2. users
3. sms_messages
4. transactions
5. transaction_participants
6. system_logs

SQL stores information in relational tables, while JSON represents information using objects, properties and arrays. JSON allows related database information to be combined into structured responses for applications and APIs.

### 2. SQL-to-JSON Data Type Mapping

| MySQL Data Type | JSON Data Type | Example |
|---|---|---|
| INT UNSIGNED | integer | 1 |
| VARCHAR | string | "Jane Smith" |
| TEXT | string | "SMS message content" |
| DECIMAL(12,2) | number | 10000.00 |
| DATETIME | string | "2024-05-11 20:34:47" |
| TINYINT | integer | 1 |
| SQL NULL | JSON null | null |

### 3. Table and Column Mapping

#### 3.1 Transaction Categories

SQL table: transaction_categories

| SQL Column | JSON Property |
|---|---|
| category_id (PK) | category_id |
| category_name | category_name |
| direction | direction |
| sms_code | sms_code |
| description | description |

#### 3.2 Users

SQL table: users

| SQL Column | JSON Property |
|---|---|
| user_id (PK) | user_id |
| full_name | full_name |
| phone_number | phone_number |
| account_code | account_code |
| user_type | user_type |
| created_at | created_at |

#### 3.3 SMS Messages

SQL table: sms_messages

| SQL Column | JSON Property |
|---|---|
| sms_id (PK) | sms_id |
| address | address |
| service_center | service_center |
| body | body |
| date_received | date_received |
| date_sent | date_sent |
| read_status | read_status |

#### 3.4 Transactions

SQL table: transactions

| SQL Column | JSON Property |
|---|---|
| transaction_id (PK) | transaction_id |
| sms_id (FK) | sms_id |
| category_id (FK) | category_id |
| external_tx_id | external_tx_id |
| amount | amount |
| fee | fee |
| balance_after | balance_after |
| currency | currency |
| transaction_date | transaction_date |
| status | status |
| message | message |

#### 3.5 Transaction Participants

SQL table: transaction_participants

| SQL Column | JSON Property |
|---|---|
| participant_id (PK) | participant_id |
| transaction_id (FK) | transaction_id |
| user_id (FK) | user_id |
| role | role |

#### 3.6 System Logs

SQL table: system_logs

| SQL Column | JSON Property |
|---|---|
| log_id (PK) | log_id |
| sms_id (FK) | sms_id |
| log_level | log_level |
| event_type | event_type |
| log_message | log_message |
| created_at | created_at |

### 4. Relationship Mapping

The SQL database uses primary keys and foreign keys to connect related records.

When the data is serialized into JSON, these relationships can be represented using nested objects and arrays.

| SQL Relationship | JSON Representation |
|---|---|
| transaction_categories.category_id to transactions.category_id | category object |
| sms_messages.sms_id to transactions.sms_id | source_sms object |
| transactions.transaction_id to transaction_participants.transaction_id | participants array |
| users.user_id to transaction_participants.user_id | nested user object |
| sms_messages.sms_id to system_logs.sms_id | processing_logs array |

### 5. Complex Transaction JSON Structure

The complex transaction example in json_examples.json demonstrates how information from multiple related SQL tables can be combined.

It contains:

- Transaction details from the transactions table.
- Category information from transaction_categories.
- Sender and receiver information from users.
- Participant roles from transaction_participants.
- Original SMS content from sms_messages.
- Processing information from system_logs.

For example, transaction 1 represents Jane Smith transferring 10,000 RWF to Samuel Carter.

Instead of retrieving information from multiple separate tables, an application can present the related information in one nested JSON object.

### 6. Serialization Process

The serialization process involves:

1. Retrieving the transaction record from the transactions table.
2. Retrieving its category using category_id.
3. Retrieving the original SMS using sms_id.
4. Retrieving participant records using transaction_id.
5. Retrieving user details using user_id.
6. Retrieving related system logs using the SMS identifier.
7. Combining the retrieved information into a structured JSON object.

This allows applications to represent related relational database information in a format suitable for API communication.

### 7. Data Integrity and Consistency

The JSON representations follow the database design and its constraints.

The following rules are maintained:

- Primary keys are represented as integer identifiers.
- Foreign keys retain their original column names.
- Nullable SQL fields can be represented using JSON null.
- Transaction amounts and fees are represented as numeric values.
- SMS read status is represented as 0 or 1.
- Transaction directions are IN or OUT.
- Participant roles are SENDER, RECEIVER, AGENT or OTHER.
- Transaction statuses follow the values defined in the SQL CHECK constraint.

JSON Schema describes the expected JSON structure and data types. MySQL remains responsible for enforcing relational integrity, foreign keys, uniqueness and database constraints.

### 8. Conclusion

The JSON data model provides a structured representation of the MoMo SMS database.

The six relational tables remain the foundation of the system, while JSON provides a convenient way to serialize individual records and related transaction information.

The complex transaction example demonstrates how the database can support structured application responses without changing the original relational database design.