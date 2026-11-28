# Project 04: Banking Ledger, Transactional Safety & KYC Compliance Audit

> **Scope & Educational Demonstration Disclaimer**: This project is an **educational database engineering demonstration** designed to showcase MySQL 8.0 InnoDB row locking (`SELECT ... FOR UPDATE`), `SQLEXCEPTION` rollback handlers, double-entry transfer ledger recording, foreign-key reconciliation, and KYC audit queries. It is **not** production financial software.

## 1. Project Overview
Engineered from the banking sub-schema in `a04` (`a04_customer.sql`, `a04_accounts.sql`, `a04_merchants.sql`, `a04_transactions.sql`), this project models retail banking customer KYC profiles, savings and current account balances, merchant payment processing, account-to-account transfers with paired debit/credit ledger entries, referential-integrity auditing, and concurrency-safe stored procedures.

## 2. Business Problem
1. **Unregistered Merchant IDs in Raw Payment Logs**: In the raw `a04` tables, transactions `304` (`₹3,000.00 Failed`) and `310` (`₹1,500.00 Success`) reference `merchant_id = 204`, which is missing from `a04_merchants` (where `Zomato` has `merchant_id = 9`).
2. **KYC Compliance & Authorization Gaps**: Three customers with `kyc_status = 'Pending'` hold active `Current` accounts that processed `₹10,500.00` in historical debits.
3. **Partial Transfer & Concurrency Risks**: An unverified account transfer procedure that fails to confirm both source and destination accounts exist before updating balances can debit a source account while updating zero destination rows, or lose auditability if it omits paired debit and credit ledger entries.

## 3. Objectives
- Maintain a two-layer merchant payment schema: `merchants_raw_staging` & `transactions_raw_staging` (preserving the raw orphan `merchant_id = 204` defect for forensic auditing) alongside FK-enforced production tables (`customer`, `accounts`, `merchants`, `transactions`, `account_transfers`, `transfer_ledger_entries`).
- Implement `sp_execute_verified_merchant_debit` enforcing 9 validation gates, pessimistic row locking (`SELECT ... FOR UPDATE`), and automatic rollback on any SQL exception (`DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;`).
- Implement `sp_transfer_between_accounts` enforcing 16 integrity requirements: positive IDs, distinct source/destination accounts, strictly positive transfer amount, idempotency on `transfer_id`, canonical ascending lock ordering (`LEAST` -> `GREATEST`), explicit existence checks on both accounts, source account ownership authorization, `Verified` KYC eligibility on both source and destination accounts, sufficient source balance, `ROW_COUNT() = 1` verification on both debit and credit updates, and paired `Debit` and `Credit` rows in `transfer_ledger_entries`.

## 4. Technology Requirements
- **Database**: MySQL Server 8.0.44+ (`InnoDB`, `utf8mb4_0900_ai_ci`)

## 5. Database Architecture (Canonical Modular Execution Path)
| File | Responsibility |
| :--- | :--- |
| [`schema.sql`](./schema.sql) | Creates `proj04_banking_ledger`, reconciled production tables (`customer`, `accounts`, `merchants`, `transactions`, `account_transfers`, `transfer_ledger_entries`), and raw audit staging tables. |
| [`sample_data.sql`](./sample_data.sql) | Seeds all verified rows and reconciles `merchant_id = 204` in production `merchants`. |
| [`indexes.sql`](./indexes.sql) | Creates `idx_transactions_acct_status`, `idx_transactions_merch_status`, `idx_transactions_date_status`, `idx_customer_kyc_city`, and `idx_transfer_ledger_acct_type`. |
| [`views.sql`](./views.sql) | Defines `vw_customer_account_kyc_ledger`. |
| [`stored_procedures.sql`](./stored_procedures.sql) | Defines `sp_execute_verified_merchant_debit` and `sp_transfer_between_accounts`. |
| [`analysis.sql`](./analysis.sql) | 5-section analytical query suite. |
| [`tests/test_project.sql`](./tests/test_project.sql) | 24 functional and behavioral assertions (`P04_T01`–`P04_T24`, including 14 dedicated transfer integrity tests `P04_T11`–`P04_T24`). |

## 6. ER Diagram & Transaction Safety Flow
```mermaid
erDiagram
    CUSTOMER ||--o{ ACCOUNTS : "owns (fk_accounts_customer)"
    CUSTOMER ||--o{ ACCOUNT_TRANSFERS : "initiates (fk_transfer_customer)"
    ACCOUNTS ||--o{ TRANSACTIONS : "funds (fk_transactions_account)"
    MERCHANTS ||--o{ TRANSACTIONS : "receives (fk_transactions_merchant)"
    ACCOUNTS ||--o{ ACCOUNT_TRANSFERS : "debits/credits"
    ACCOUNT_TRANSFERS ||--|{ TRANSFER_LEDGER_ENTRIES : "records Debit & Credit legs"
    ACCOUNTS ||--o{ TRANSFER_LEDGER_ENTRIES : "posts balance_after"
```

## 7. Database Setup (Canonical Execution Order)
```sql
SOURCE projects/04-banking-transaction-database/schema.sql;
SOURCE projects/04-banking-transaction-database/sample_data.sql;
SOURCE projects/04-banking-transaction-database/indexes.sql;
SOURCE projects/04-banking-transaction-database/views.sql;
SOURCE projects/04-banking-transaction-database/stored_procedures.sql;
SOURCE projects/04-banking-transaction-database/analysis.sql;
```

## 8. Dataset Description
- `customer` (10 rows), `accounts` (8 rows, total balance `₹74,000.00`), `merchants_raw_staging` (6 rows) / `merchants` (7 reconciled rows), `transactions` (10 rows, `₹26,000.00` Success + `₹18,500.00` Failed), plus transactional tables `account_transfers` and `transfer_ledger_entries`.

## 9. Important SQL Implementations & Concurrency Notes

### Validation Gates in `sp_transfer_between_accounts`
1. **Valid Account & Request IDs**: Rejects `NULL` or `<= 0` IDs (`ERR_INVALID_ACCOUNT_ID`).
2. **Distinct Accounts**: Rejects `p_from_account_id = p_to_account_id` (`ERR_SAME_ACCOUNT`).
3. **Strictly Positive Amount**: Rejects `p_amount IS NULL OR p_amount <= 0.00` (`ERR_INVALID_AMOUNT`).
4. **Duplicate Request Protection**: Locks and checks `account_transfers WHERE transfer_id = p_transfer_id FOR UPDATE` (`ERR_DUPLICATE_TRANSFER_ID`).
5. **Canonical Ascending Lock Ordering**: Acquires `SELECT ... FOR UPDATE` on `LEAST(p_from_account_id, p_to_account_id)` before `GREATEST(p_from_account_id, p_to_account_id)`. Consistent lock ordering significantly reduces AB/BA circular lock-wait risk when two concurrent sessions transfer funds between the same pair of accounts in opposite directions, though it does not eliminate every possible deadlock in a relational database (such as gap/next-key lock conflicts or multi-index lock cycles).
6. **Explicit MySQL `NOT FOUND` (`SQLSTATE '02000'`) Handler & Both-Account Existence Checks**: Declares `DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_not_found = 1;`, uses direct primary-key `SELECT account_id INTO ... FOR UPDATE` reads in ascending order, with explicit `NOT FOUND` checks for missing source or destination accounts, and resets/checks `v_not_found` on both source (`ERR_SOURCE_ACCOUNT_NOT_FOUND`) and destination (`ERR_DEST_ACCOUNT_NOT_FOUND`) account lookups *before* any `UPDATE`.
7. **Ownership & KYC Eligibility**: Verifies `v_from_owner_id = p_initiating_customer_id` (`ERR_UNAUTHORIZED_TRANSFER`), `v_from_kyc = 'Verified'` (`ERR_SOURCE_INELIGIBLE_KYC`), and `v_to_kyc = 'Verified'` (`ERR_DEST_INELIGIBLE_KYC`).
8. **Sufficient Source Balance**: Verifies `v_from_balance >= p_amount` (`ERR_INSUFFICIENT_BALANCE`).
9. **Atomic Debit, Credit & Double-Entry Ledger Recording**: Updates both balances, asserts `ROW_COUNT() = 1` on each update, inserts the `account_transfers` header, and records paired `Debit` and `Credit` rows in `transfer_ledger_entries` with post-transaction `balance_after` snapshots.
10. **Exception Handler**: `DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;` rolls back any partial work if a constraint or runtime failure occurs.

### Reproducible Multi-Session Concurrency Test Instructions (MySQL 8.0 CLI)
```sql
-- Session A (Terminal 1): Start transaction and acquire exclusive row lock on Account 101
USE proj04_banking_ledger;
START TRANSACTION;
SELECT account_id, balance FROM accounts WHERE account_id = 101 FOR UPDATE;

-- Session B (Terminal 2): Call sp_transfer_between_accounts from Account 101 to Account 103
-- Session B will block waiting for Session A's row lock on account_id = 101:
USE proj04_banking_ledger;
CALL sp_transfer_between_accounts(599, 1, 101, 103, 1000.00, @rc, @rm);

-- Session A (Terminal 1): Commit to release lock; Session B immediately proceeds atomically:
COMMIT;
```

## 10. Analytical Questions Answered
1. What are the settled and failed debit volumes per customer, account, and KYC status?
2. Which raw transactions reference an unregistered `merchant_id`?
3. How much historical debit volume was executed by `Pending`-KYC customers?
4. Which customers have not opened a bank account?
5. How do `sp_execute_verified_merchant_debit` and `sp_transfer_between_accounts` respond to valid requests, missing destination accounts, duplicate IDs, Pending-KYC endpoints, unauthorized owners, and insufficient funds?

## 11. Key Findings (Verified)
- **Ledger Split**: `6` `Success` debits (`₹26,000.00`) and `4` `Failed` debits (`₹18,500.00`).
- **Orphan Merchant Exposure**: Transactions `304` (`₹3,000.00 Failed`) and `310` (`₹1,500.00 Success`) reference `merchant_id = 204`.
- **Pending-KYC Exposure**: `₹10,500.00` in historical settled debits across accounts `105` and `108`.
- **Transfer Integrity**: All 14 transfer behavioral assertions (`P04_T11`–`P04_T24`, including `P04_T21` trigger-injected mid-procedure rollback verification) verify atomic debit/credit balance updates, paired ledger entries, and zero partial debits when a destination account is missing or ineligible.

## 12. Performance Considerations
- `idx_transactions_acct_status (account_id, payment_status, amount)` and `idx_transfer_ledger_acct_type (account_id, entry_type, amount)` support covering index scans for account ledger audits.

## 13. Testing Instructions
Run `SOURCE projects/04-banking-transaction-database/tests/test_project.sql;` in MySQL 8.0 (or `make test-mysql-docker` / `make test`) to execute all 24 assertions (`P04_T01`–`P04_T24`).

## 14. Limitations
- This schema is an educational demonstration dataset and does not implement external clearinghouse message protocols (ISO-8583 / ISO-20022).

## 15. Future Improvements
- Add multi-currency conversion tables and hold/capture authorization states.

**Author**: Akshay Budarapu
