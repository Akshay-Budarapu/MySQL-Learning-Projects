# Verification, Privacy & Database Testing Architecture (`tests/`)

## 1. Honest Separation of Test Categories (Categories A, B, C, and D)
This repository separates **offline static and SQLite supplementary relational validation** from **live MySQL 8.0.44 server execution** so testing claims are never conflated into a single misleading number:

| Category | Test Suite & Runner | Execution Engine | Scope & Count | Current Environment Status |
| :--- | :--- | :--- | :--- | :--- |
| **Category A: Offline Static, Privacy, Link & SQLite Supplementary Relational Checks** | [`tests/validate_repository.py`](./validate_repository.py) (`make test`) | Python 3.11 + in-memory SQLite 3 compatibility engine | **Gate 1**: Artifact & file integrity<br>**Gate 2**: Full-repo content privacy scan (`251` text files, `10` rules)<br>**Gate 3**: Static MySQL 8.0 DDL & procedural audit (`43` SQL scripts)<br>**Gate 4**: Relative Markdown link check (`237` links)<br>**Gate 5**: **`84` SQLite supplementary relational assertions**<br>**Gate 6**: **`14` SQLite supplementary negative constraint checks** | **Executed & Passing in Build Sandbox (`84/84` SQLite supplementary assertions + `14/14` SQLite constraint checks + `0` privacy/link errors)** |
| **Category B: Actual MySQL 8.0.44 Integration Tests** | [`tests/run_mysql_tests.sh`](./run_mysql_tests.sh) (`make test-mysql-docker`) | Live MySQL Server 8.0.44 (`InnoDB`, `utf8mb4_0900_ai_ci`) | Executes all 7 project builds (`schema.sql` -> `sample_data.sql` -> `indexes.sql` -> `views.sql` -> `stored_procedures.sql` -> `analysis.sql`) and **`84` functional MySQL assertions** (`P01_T01`–`P07_T10`, including **`14` Project 04 banking transfer tests `P04_T11`–`P04_T24`**) natively on MySQL 8.0.44 | **Not Executed in Build Sandbox** *(no local `mysqld` or Docker daemon — run `make test-mysql-docker` or GitHub Actions CI)* |
| **Category C: Actual MySQL 8.0.44 Negative Constraint Tests** | [`tests/test_negative_constraints.sql`](./test_negative_constraints.sql) (invoked by `tests/run_mysql_tests.sh`) | Live MySQL Server 8.0.44 (`GET DIAGNOSTICS CONDITION 1 v_errno = MYSQL_ERRNO`) | Executes **`14` invalid DML operations (`N01`–`N14`)** directly inside MySQL 8.0.44, captures `MYSQL_ERRNO` via `GET DIAGNOSTICS`, and verifies the exact expected MySQL error number (`3819` for `CHECK`, `1452` for child `FOREIGN KEY`, `1451` for parent `ON DELETE RESTRICT`, `1062` for `PRIMARY KEY`/`UNIQUE`) | **Not Executed in Build Sandbox** *(no local `mysqld` or Docker daemon — run `make test-mysql-docker` or GitHub Actions CI)* |
| **Category D: MySQL 8.0.44 Multi-Session Concurrency Verification** | Two-terminal MySQL 8.0 CLI protocol in [`projects/04-banking-transaction-database/README.md`](../projects/04-banking-transaction-database/README.md) | Two concurrent MySQL 8.0 client sessions | Manual interactive procedure verifying `SELECT ... FOR UPDATE` pessimistic row locking and canonical ascending lock ordering (`LEAST` -> `GREATEST`) in `sp_execute_verified_merchant_debit` and `sp_transfer_between_accounts` | **Not Executed in Build Sandbox** *(documented interactive two-session protocol)* |

> **Transparency Note on Category A vs. Categories B & C**: In Category A, `tests/validate_repository.py` loads each project's `schema.sql`, `sample_data.sql`, `indexes.sql`, `views.sql`, `analysis.sql`, and `tests/test_project.sql` into an in-memory SQLite 3 database with Python compatibility shims for MySQL triggers and stored procedures. Category A verifies dataset arithmetic, view definitions, join logic, and procedural branching offline, but **does not substitute for executing the native MySQL stored procedures (including MySQL `DECLARE CONTINUE HANDLER FOR NOT FOUND` and `GET DIAGNOSTICS CONDITION 1`) and triggers in Categories B and C** on a live MySQL 8.0.44 server (`make test-mysql-docker` or GitHub Actions CI).

## 2. Safe MySQL Execution Commands (Protecting Developer Databases)

```bash
# 1. Category A: Offline 6-Gate Validator (Static DDL, Full-Repo Privacy, Links, 84 SQLite Assertions + 14 SQLite Constraints)
make test
# Or directly:
PYTHONDONTWRITEBYTECODE=1 python3 -B tests/validate_repository.py

# 2. Categories B & C (Recommended Safe Local Method): Isolated Disposable MySQL 8.0.44 Docker Container
make test-mysql-docker
# Or directly:
bash tests/run_mysql_tests.sh --docker-disposable

# 3. Categories B & C (Dedicated Test MySQL 8.0 Server with Explicit Opt-In):
ALLOW_DISPOSABLE_MYSQL_TEST=1 ALLOW_DESTRUCTIVE_CLEANUP=1 bash tests/run_mysql_tests.sh

# 4. Run Full-Repository Content Privacy & Secret Scanner Only:
make check-privacy

# 5. Run Relative Markdown Link Checker Only:
make check-links

# 6. Run SQLFluff MySQL Dialect Linter (strictly fails if sqlfluff is not installed):
make lint
```

## 3. Summary of 84 Functional Assertions & 14 Negative Constraint Tests Across All 7 Projects

| Project | Test Script | Functional & Behavioral Assertions (`84` Total) | Negative Constraint Checks (`14` Total, `N01`–`N14`, with Expected `MYSQL_ERRNO`) |
| :--- | :--- | :--- | :--- |
| **01: Employee Salary Analysis** | [`projects/01-employee-salary-analysis/tests/test_project.sql`](../projects/01-employee-salary-analysis/tests/test_project.sql) | **`10` assertions (`P01_T01`–`P01_T10`)**: 12 rows, `740000.00` payroll, `70000.00` 2nd-highest salary (`DENSE_RANK=2`), 2 unmapped `dept_id=40` employees, 0 orphan manager FKs, 4 hierarchy levels, 6 above-dept-avg earners, empty `dept_id=5`, `trg_employees_salary_audit` trigger (`50000.00->55000.00`), `sp_apply_department_merit_increase(20, 10.00)` (`198000.00`) | `N01_NEG_SALARY_CHECK` (`3819`), `N02_INVALID_MANAGER_FK` (`1452`) |
| **02: Restaurant Delivery DB** | [`projects/02-restaurant-delivery-database/tests/test_project.sql`](../projects/02-restaurant-delivery-database/tests/test_project.sql) | **`10` assertions (`P02_T01`–`P02_T10`)**: 120 rows across 6 tables, 7 NULL header totals, 6 unassigned deliveries, FK integrity, `5650.00` recorded vs `8150.00` reconciled revenue, fan-out prevention on order `1001` (`500.00\|750.00`), 11 referrals, fleet split, `sp_backfill_missing_order_totals` procedure | `N03_INVALID_RATING_CHECK` (`3819`), `N04_ORPHAN_ORDER_CUST_FK` (`1452`) |
| **03: E-Commerce Order Mgmt** | [`projects/03-ecommerce-order-management/tests/test_project.sql`](../projects/03-ecommerce-order-management/tests/test_project.sql) | **`10` assertions (`P03_T01`–`P03_T10`)**: `2790.00` delivered revenue, 0 orphan `product_id` FKs, Pizza 5 orders / 8 units / `2000.00`, Fries 0 orders, `sp_update_catalog_product_price(1, 280.00)` historical snapshot preservation (`2000.00\|2240.00\|240.00`), `trg_deliveries_sync_order_status` trigger, 3 inactive `a03` customers, 2 guest orders (`6000.00`), 3 `a06` status conflicts (`CRITICAL: CANCELLED_ORDER_DELIVERED`) | `N05_ORPHAN_PRODUCT_FK` (`1452`), `N06_RESTRICT_PRODUCT_DELETE` (`1451`) |
| **04: Banking Transaction DB** | [`projects/04-banking-transaction-database/tests/test_project.sql`](../projects/04-banking-transaction-database/tests/test_project.sql) | **`24` assertions (`P04_T01`–`P04_T24`)**: `P04_T01`–`P04_T06` (settled `26000.00`, failed `18500.00`, raw orphan merchant `204`, 0 reconciled orphans, Pending-KYC `10500.00`, 2 unbanked customers) + `P04_T07`–`P04_T10` (`sp_execute_verified_merchant_debit` gates) + **`P04_T11`–`P04_T24` (`14` `sp_transfer_between_accounts` tests: atomic debit/credit balances `12500.00\|22500.00`, paired Debit/Credit ledger entries, duplicate transfer rejection, missing source account via `NOT FOUND` handler, missing destination account via `NOT FOUND` handler, insufficient balance, negative amount, same account, unauthorized owner, ineligible Pending-KYC destination, `P04_T21` trigger-injected mid-procedure failure & `EXIT HANDLER` rollback verification, `P04_T22` invalid/zero IDs, `P04_T23` ineligible Pending-KYC source, and `P04_T24` zero/NULL transfer amounts)** | `N07_NEG_BALANCE_CHECK` (`3819`), `N08_UNREGISTERED_MERCHANT_FK` (`1452`) |
| **05: Sales Data Analysis** | [`projects/05-sales-data-analysis/tests/test_project.sql`](../projects/05-sales-data-analysis/tests/test_project.sql) | **`10` assertions (`P05_T01`–`P05_T10`)**: Gross `387800.00` / COGS `280000.00` / Net Profit `88900.00`, Electronics `50000.00` (`21.65%`), Clothing `18400.00` (`38.02%`), Furniture `20500.00` (`22.91%`), Rahul `37200.00` net profit, Online `57500.00` net profit, `store_sales` NULL-safe `202000.00`, Gold `78000.00`, `products` valuation `3607000.00`, `sp_evaluate_sales_rep_promotions(25000.00)` (4 reps) | `N09_PRICE_BELOW_COST_CHECK` (`3819`), `N10_DUP_STORE_SALE_PK` (`1062`) |
| **06: Customer Data Cleaning** | [`projects/06-customer-data-cleaning/tests/test_project.sql`](../projects/06-customer-data-cleaning/tests/test_project.sql) | **`10` assertions (`P06_T01`–`P06_T10`)**: `20 -> 7` employee dedup, canonical ID `101`, `@gmail.com` repair, 3 negative phones nulled, self-manager nulled, 2 placeholder salaries flagged, `6 -> 4` users dedup, `vw_cleandata_standardized` (`5\|3\|2`), 3 churn geographies, `sp_rebuild_cleaned_tables` (`13\|1\|3`) | `N11_DUP_BUSINESS_KEY_UQ` (`1062`), `N12_DUP_CLEANED_USER_EMAIL` (`1062`) |
| **07: E-Commerce Reconciliation** | [`projects/07-ecommerce-payment-reconciliation/tests/test_project.sql`](../projects/07-ecommerce-payment-reconciliation/tests/test_project.sql) | **`10` assertions (`P07_T01`–`P07_T10`)**: `2945.00` final / `8295.00` MRP, unsettled delivered `799.00`, returned reversal `-639.00` / `-181.13` net, settled `371.43`, RTO/Failed `0.00`, SLA `14` days, returns breakdown, NOS `6300.00`, duplicate forward settlement alert, `sp_flag_overdue_unsettled_orders` (`1\|799.00`) | `N13_MRP_BELOW_FINAL_CHECK` (`3819`), `N14_ORPHAN_PG_SETTLEMENT_FK` (`1452`) |
