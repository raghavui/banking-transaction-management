# Banking Transaction Management System

A SQL-only banking database project built with Microsoft Azure SQL Database, T-SQL and SQL Server Management Studio (SSMS). It demonstrates relational modeling, stored procedures and reliable money movement using fictional data.

## Features

- Customer registration and account creation (savings/current).
- Account details and customer account lookup using joins.
- Deposits, withdrawals and account-to-account transfers.
- Positive amount, active account and sufficient balance validation.
- Atomic balance updates and transaction ledger writes with rollback on error.
- Request-ID idempotency using a unique constraint and transaction-owned application locks.
- Ordered account locking to reduce deadlock risk.
- Manual tests for constraints, duplicate requests, concurrent withdrawals and ledger reconciliation.

## Database design

![Entity relationship diagram](docs/erd.png)

[Technical ER diagram with precise cardinalities](docs/erd-technical.svg). The visual above is illustrative; nullable transaction foreign keys and relationship cardinalities are defined by the SQL schema.

Six tables: Customers, Branches, Accounts, Transactions, Beneficiaries and Audit_Logs. Beneficiaries are seeded relationships; Audit_Logs is reserved for future work and is not populated automatically. PK = primary key; FK = foreign key; UQ = unique. Transaction source/target relationships are optional individually, subject to transaction-type constraints.

## Technology

Microsoft Azure SQL Database | T-SQL | SSMS | Git/GitHub

## Getting started

Use a **fresh, empty test database** in Azure SQL or a compatible SQL Server instance. Connect in SSMS and select that database in the query toolbar. Do not run these scripts against an existing banking database. Run each file in its own query window, in the order below. No credentials are included.

1. Run `database/01_create_core_tables.sql`, `02_create_transaction_tables.sql`, then `03_sample_data.sql`.
2. Run `procedures/01_create_customer.sql` through `07_transfer_funds.sql` in numeric order.
3. Run `tests/01_constraint_tests.sql` through `09_balance_consistency_test.sql` in order. Errors in negative tests are intentional; inspect each result. Run successful money movement scripts only once.
4. Run `procedures/08_process_transaction.sql` through `11_update_transfer.sql` in order. These replace the earlier deposit, withdrawal and transfer implementations.
5. Run `tests/10_deposit_idempotency.sql` through `13_conflicting_request_test.sql` in order.
6. Run tests 14 and 15 in two separate SSMS connections: start 14, then immediately start 15 during the eight-second wait. Repeat with tests 16 and 17. Wait for both sessions to finish before continuing. If a session fails or is cancelled, check for an open transaction and roll it back in that session before retrying.
7. Run `tests/18_concurrency_integrity_test.sql` and compare with the expected results below.

The test sequence is stateful, assumes fresh identity values for the first six accounts, and is not a repeatable migration. Do not rerun the seed or successful transaction tests on an already populated database.

## Example usage (final procedure version)

```sql
DECLARE @RequestID UNIQUEIDENTIFIER = NEWID();
EXEC dbo.usp_Deposit @AccountID = 1, @Amount = 500,
    @RequestID = @RequestID;
-- Repeating the same request does not deposit twice.
EXEC dbo.usp_Deposit @AccountID = 1, @Amount = 500,
    @RequestID = @RequestID;
```

Run this example separately from the documented test sequence because it changes balances.

## Expected test results

| Metric | Expected after Phase 7 |
| --- | ---: |
| Accounts | 7 |
| Successful deposits | 7 |
| Successful withdrawals | 4 |
| Successful transfers | 4 |
| Total successful transactions | 15 |
| Total balance | 61,500.00 |
| Duplicate request IDs | 0 |
| Negative balances | 0 |
| Ledger mismatches | 0 |

These are expected values for the prescribed sequence, not independently captured execution results. The repository was reviewed statically; no live database connection was used during packaging.

## Repository structure

```text
database/     Schema and fictional seed data (3 scripts)
procedures/   Stored procedure definitions and upgrades (11 scripts, 8 unique procedures)
tests/        Manual test scripts (18 files)
docs/         ER diagram and implementation notes
```

## Scope and limitations

Educational project, not a production banking service. No UI, API, authentication, role-based access configuration, automatic audit triggers or production deadlock retry policy. Direct table writes can bypass procedure rules. Idempotency compares transaction type, accounts and amount, not the optional description. The central procedure rolls back the whole active transaction on errors, including an outer caller transaction. Failed requests are not persisted. Locking reduces but does not eliminate deadlocks.

## Author

Raghav Verma
`n# banking-transaction-management
