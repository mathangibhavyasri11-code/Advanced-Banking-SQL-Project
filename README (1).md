# Advanced Banking Management & Fraud Detection System (PostgreSQL)

A portfolio-ready SQL project demonstrating relational database design, analytical SQL, transaction processing, auditability, and rule-based fraud monitoring.

## Technology
- PostgreSQL 14+
- SQL (DDL, DML, CTEs, window functions, views, PL/pgSQL, triggers, indexes)

## Project structure
- `sql/01_schema.sql` — normalized tables, keys, checks, indexes
- `sql/02_sample_data.sql` — synthetic sample data (fictional)
- `sql/03_analytics.sql` — reporting queries, CTEs, window functions
- `sql/04_procedures_triggers.sql` — transfer procedure and audit trigger
- `sql/05_fraud_detection.sql` — rule-based suspicious-activity analysis
- `README.md` — setup guide and project explanation

## Setup
1. Install PostgreSQL and create a database:
   ```sql
   CREATE DATABASE banking_fraud_demo;
   ```
2. Run the SQL files in this order using `psql` or pgAdmin:
   ```bash
   psql -d banking_fraud_demo -f sql/01_schema.sql
   psql -d banking_fraud_demo -f sql/02_sample_data.sql
   psql -d banking_fraud_demo -f sql/03_analytics.sql
   psql -d banking_fraud_demo -f sql/04_procedures_triggers.sql
   psql -d banking_fraud_demo -f sql/05_fraud_detection.sql
   ```
3. Example transfer:
   ```sql
   CALL transfer_funds(1001, 1002, 250.00, 'Demo transfer');
   ```
   The sample accounts are intentionally synthetic. The procedure locks accounts, checks funds, and writes a transaction record.

## What this project demonstrates
- Relational modeling with primary keys, foreign keys, unique constraints, and check constraints
- Index design for common account and transaction lookups
- Multi-table joins and aggregate reporting
- CTEs and window functions (`ROW_NUMBER`, `LAG`, rolling totals)
- Stored procedures with transaction-safe balance updates
- Triggers and immutable-style audit event capture
- Rule-based fraud indicators such as rapid repeated transfers and unusually large transactions

## Important notes
- This is an educational demonstration, not production banking software.
- Fraud detection is rule-based and can produce false positives; it is not a validated risk model.
- All names and records are fictional. Never load real customer or banking data.
- Review and understand every query before describing this as your own work in an application or interview. You should be able to explain the schema, procedure, trigger, and fraud rules.

## Suggested resume description (only after you have run and understood it)
**Banking Management & Fraud Monitoring Database (PostgreSQL):** Designed a relational banking database with account and transaction management, analytical reports using CTEs and window functions, PL/pgSQL transfer processing, audit triggers, and rule-based suspicious-transaction detection.
