# Database Design and Implementation - Group F

MoMo SMS data processing system: database design and implementation.

## Team
- Leatitia (Lea): group leader, MySQL lead
- Angel: ERD lead
- Kelechi: tester lead
- Nwando: documentation lead
- Kerubo: JSON lead

1. Project Overview

The MoMo SMS Processing System is a database project designed to store, organize, and manage mobile money transaction information extracted from SMS messages.

The system uses a MySQL relational database to store SMS messages, transaction details, customers, transaction categories, transaction participants, and system processing logs.

The main objective is to create a structured database that maintains data integrity, supports CRUD operations, and allows transaction information to be retrieved and represented in JSON format.

2. Project Objectives

Design a relational database based on the team's Entity Relationship Diagram (ERD).
Implement the database using MySQL.
Store and manage MoMo SMS messages and transaction records.
Establish relationships between database tables using primary and foreign keys.
Apply constraints to improve data accuracy and integrity.
Perform CRUD operations and database validation tests.
Model database records using JSON.
Document the relationship between SQL tables and JSON representations.

3. Database Design

The database consists of six main tables:

Table	                               Description
transaction_categories  Stores transaction categories such as Money Transfer, Payment, Cash Deposit, Incoming Transfer, and Withdrawal.

transactions	        Stores financial transaction details, including amounts, fees, currency, dates, and status.

sms_messages	        Stores the original SMS messages received from the MoMo service.

users	                Stores customer and other participant information.

transaction_participants	Connects users to transactions and identifies their roles.

system_logs	            Records SMS processing activities, warnings, and system events.

4. Database Relationships

The database implements the following relationships:

One transaction category can be associated with many transactions (1:M).
One SMS message can be associated with zero or one transaction (1:0..1).
One SMS message can have multiple system logs (1:M).
One transaction can have multiple participants (1:M).
One user can participate in multiple transactions (1:M).

The transaction_participants table resolves the many-to-many relationship between users and transactions.

5. Technologies Used.

MySQL: Relational database management and SQL implementation.
SQL: Database creation, data insertion, retrieval, updating, deletion, and validation.
Visual Studio Code: Editing and organizing project files.
JSON: Representing database entities and related transaction information.
Draw.io: Designing the Entity Relationship Diagram (ERD).
GitHub: Version control and team collaboration.

6. Project Folder Structure
MoMo-SMS-Project/
│
├── database/
│   ├── database_setup.sql
│   └── test.sql
│
├── docs/
│   ├── erd_diagram.png
│   └── sql_to_json_mapping.md
│
├── examples/
│   ├── json_schemas.json
    |---sql_to_json_mapping.md
│   └── json_examples.json
│
└── README.md

7. Database Implementation

The database implementation is provided in:

database/database_setup.sql

The SQL script includes:

Database and table creation.
Primary key and foreign key constraints.
UNIQUE constraints to prevent duplicate records where required.
CHECK constraints to validate data.
Indexes to improve query performance.
Column comments for documentation.
Sample records for all six tables.
SQL queries for retrieving related information.

The implementation uses InnoDB to support relational integrity.

For the database setup script uses MySQL 8.0.16 or later for enforced CHECK constraints.

8. Database Testing

Database testing is documented in:

database/test.sql

The tests cover the following operations and validation rules:

Test	Purpose
CREATE	Insert a new SMS message.
READ	Retrieve the inserted SMS message.
UPDATE	Change the SMS read status.
DELETE	Remove the test SMS message.
Negative Value	Verify that negative transaction amounts are rejected.
Duplicate Record	Verify that duplicate category names are rejected.
Invalid Data	Verify that invalid values are rejected by CHECK constraints.
Foreign Key	Verify that references to non-existent records are rejected.

The expected results and screenshots are included in the team's database testing documentation.

9. JSON Data Modelling

JSON examples are provided in the examples/ folder.

The JSON files demonstrate:

Individual transaction category records.
Customer and participant information.
Original SMS message records.
Transaction information.
System processing logs.
A complete transaction object containing related information.

The complex transaction JSON demonstrates how information from different relational tables can be combined into a single structured object for API responses.

10. SQL-to-JSON Mapping

The file docs/sql_to_json_mapping.md explains how SQL database columns correspond to JSON properties.

It also explains how relationships between the six database tables are represented through nested JSON objects and arrays.

The mapping preserves the original database field names, data types, and relationships.

11. Data Integrity and Security Rules

The database implements several rules to improve data accuracy and integrity:

Primary keys uniquely identify records.
Foreign keys maintain relationships between tables.
UNIQUE constraints prevent duplicate category names and duplicate SMS-to-transaction links.
CHECK constraints validate transaction amounts, fees, read status, directions, participant roles, and transaction statuses.
NOT NULL constraints ensure required information is provided.
Indexes support efficient data retrieval.

12. Team Collaboration

This project is developed collaboratively by the team established during Week 1.

Team members contribute through:

Database design and implementation.
SQL development and testing.
JSON modelling.
ERD documentation.
GitHub commits and repository updates.
Scrum board updates and task tracking.

Individual coding contributions are recorded through GitHub version control.

13. Conclusion

The Week 2 database implementation establishes the relational foundation of the MoMo SMS Processing System.

By implementing six connected tables, applying database constraints, performing CRUD operations, and modelling the data using JSON, the project demonstrates how mobile money SMS information can be organized and managed in a structured database.

The design provides a foundation for future development of SMS processing, transaction analysis, and application integration.
