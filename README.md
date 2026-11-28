# MySQL 8.0 Database Engineering, Analytical SQL & Data Reconciliation Portfolio

An end-to-end **MySQL 8.0 database engineering, data cleaning, transactional safety, and analytical SQL portfolio** authored by **Akshay Budarapu**. Built from a 95-file real-world SQL and analytics workspace (`69` SQL dumps, `25` CSV datasets, and `1` multi-sheet analytical workbook), this repository demonstrates practical database engineering across **7 modular database projects**, **22 progressive learning modules**, **20 categorized SQL query patterns**, **68 documented table schemas**, and a **two-tier verification pipeline** (offline static/privacy/SQLite supplementary checks + isolated disposable MySQL 8.0.44 integration and constraint suites).

**Recommended GitHub Topics**: `mysql`, `sql`, `database-engineering`, `sql-analysis`, `data-analytics`, `mysql-8`, `database-design`, `sql-projects`

## 1. Portfolio Summary & Technical Capabilities Demonstrated

- **Relational Schema & Constraint Engineering**: InnoDB clustered primary keys, foreign key actions (`ON DELETE RESTRICT`, `ON UPDATE CASCADE`), composite `UNIQUE` natural business keys, enforced MySQL 8.0.16+ `CHECK` constraints, and exact `DECIMAL(12, 2)` financial typing.
- **Transactional Integrity & Concurrency Control**: Stored procedures using `START TRANSACTION`, `COMMIT`, `ROLLBACK`, `DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;`, pessimistic row locking (`SELECT ... FOR UPDATE`), canonical ascending lock ordering (`LEAST` -> `GREATEST`) to reduce AB/BA deadlock risk, and paired double-entry transfer ledger recording ([Project 04](./projects/04-banking-transaction-database/README.md)).
- **Hybrid Catalog & Historical Snapshot Modeling**: Enforcing referential integrity against a master `products` catalog (`product_id` foreign key) while preserving immutable checkout price snapshots (`order_items.price`) so catalog price updates never corrupt historical financial reports ([Project 03](./projects/03-ecommerce-order-management/README.md)).
- **Non-Destructive Data Cleaning & Reconciliation**: Window-function deduplication (`ROW_NUMBER() OVER (PARTITION BY ...)`), spreadsheet formula-corruption repair, fan-out-safe multi-table CTE aggregations, and payment gateway Order-to-Cash settlement reconciliation ([Project 02](./projects/02-restaurant-delivery-database/README.md), [Project 06](./projects/06-customer-data-cleaning/README.md), [Project 07](./projects/07-ecommerce-payment-reconciliation/README.md)).
- **Publication Privacy & Safe Test Automation**: Content-based privacy scanning across all 251 repository text/Markdown/SQL/CSV/code files ([`tests/validate_repository.py`](./tests/validate_repository.py)) and a non-destructive MySQL test runner ([`tests/run_mysql_tests.sh`](./tests/run_mysql_tests.sh)) that runs inside a disposable `mysql:8.0.44` Docker container or requires explicit opt-in before touching any MySQL server.

## 2. Repository Architecture

```mermaid
flowchart TD
    subgraph Source["Original 95-File Workspace (Audited & Classified)"]
        S1["61 Publicly Safe SQL Dumps<br/>learning-archive/original-sql-files/"]
        S2["8 Restricted SQL + 25 CSV + 1 XLSM<br/>Excluded via .gitignore & Replaced by<br/>datasets/synthetic/"]
    end

    subgraph Engineering["7 Modular MySQL 8.0 Database Projects (projects/01-* to 07-*)"]
        P1["01: Employee Salary & Recursive Hierarchy<br/>proj01_employee_analysis (10 Assertions)"]
        P2["02: Restaurant & Food Delivery Reconciliation<br/>proj02_restaurant_delivery (10 Assertions)"]
        P3["03: E-Commerce Hybrid Catalog & Fulfillment<br/>proj03_ecommerce_orders (10 Assertions)"]
        P4["04: Banking Ledger & Transfer Integrity<br/>proj04_banking_ledger (24 Assertions)"]
        P5["05: Retail & Store Sales Profitability<br/>proj05_sales_analytics (10 Assertions)"]
        P6["06: Non-Destructive SQL Data Cleaning & Churn<br/>proj06_data_cleaning_churn (10 Assertions)"]
        P7["07: E-Commerce Order-to-Cash Reconciliation<br/>proj07_ecommerce_reconciliation (10 Assertions)"]
    end

    subgraph Knowledge["Curriculum, Query Library & Architecture"]
        L["learning/01-* to 22-*<br/>22 MySQL 8.0 Modules"]
        Q["sql-queries/01-* to 20-*<br/>20 Query Pattern Folders"]
        D["database-design/<br/>ER Diagrams & 68-Table Data Dictionary"]
        I["sql-interview-preparation/<br/>45 Q&As + 15 Solved SQL Problems"]
    end

    subgraph QA["Verification & Release Governance"]
        V1["Category A: tests/validate_repository.py<br/>251-File Privacy Scan, 237 Links, 43 SQL Scripts,<br/>84 SQLite Assertions + 14 Constraint Checks"]
        V2["Categories B & C: tests/run_mysql_tests.sh<br/>Disposable MySQL 8.0.44 Container:<br/>84 Live MySQL Assertions + 14 Negative Tests"]
    end

    S1 --> Engineering
    S2 --> Engineering
    Engineering --> Knowledge
    Engineering --> QA
```

## 3. Seven Practical MySQL 8.0 Engineering Projects

Every project in [`projects/`](./projects/) is isolated in its own `proj0X_*` database schema and follows a single canonical modular execution order:
`schema.sql` -> `sample_data.sql` -> `indexes.sql` -> `views.sql` -> `stored_procedures.sql` -> `analysis.sql` -> `tests/test_project.sql`.

| # | Project Case Study | Isolated Schema | Key Engineering & Analytical Highlights | Dataset Provenance & Privacy Status | Verification Coverage |
| :-: | :--- | :--- | :--- | :--- | :--- |
| `01` | [Employee Management, Hierarchy & Salary Analysis](./projects/01-employee-salary-analysis/README.md) | `proj01_employee_analysis` | Self-referencing FK (`emp_hierarchy`), `WITH RECURSIVE` org chart, `DENSE_RANK()` tie handling, `LEFT JOIN` unmapped `dept_id=40` audit, `AFTER UPDATE` salary audit trigger, merit increase procedure | `a06_employees` (12 rows), `a06_emp` (10 rows), `a01_es` (10,291-row public benchmark) — *Public Safe* | `P01_T01`–`P01_T10` (`10` assertions) + `N01`–`N02` (`2` negative constraint checks) |
| `02` | [Restaurant and Food Delivery Database](./projects/02-restaurant-delivery-database/README.md) | `proj02_restaurant_delivery` | 6-table relational schema with explicit FKs, self-referencing customer referrals, fan-out-safe CTE header-to-line billing imputation (`vw_reconciled_orders`, recovering `+₹2,500.00` across 7 `NULL` headers) | `a02_*` (6 tables, 120 rows total) — *Public Safe* | `P02_T01`–`P02_T10` (`10` assertions) + `N03`–`N04` (`2` negative constraint checks) |
| `03` | [E-Commerce Order & Fulfillment Management](./projects/03-ecommerce-order-management/README.md) | `proj03_ecommerce_orders` | **Hybrid Catalog + Historical Snapshot Architecture**: `order_items.product_id` FK (`ON DELETE RESTRICT`) linked to `products` while preserving immutable checkout `price` snapshots; `AFTER UPDATE` delivery-to-order status trigger; cross-table anomaly detector | `a05_*` (5 tables, 56 rows), `a03_*` (16 rows), `a06_orderss/deliveries` (32 rows) — *Public Safe* | `P03_T01`–`P03_T10` (`10` assertions) + `N05`–`N06` (`2` negative constraint checks) |
| `04` | [Banking Ledger, Transfer Integrity & KYC Compliance](./projects/04-banking-transaction-database/README.md) | `proj04_banking_ledger` | Two-layer raw-audit vs. FK-reconciled schema (`merchant_id=204`); **`sp_execute_verified_merchant_debit`** (9 gates) and **`sp_transfer_between_accounts`** (16 integrity requirements, canonical ascending lock ordering `LEAST`->`GREATEST`, both-endpoint existence checks, paired `Debit`/`Credit` rows in `transfer_ledger_entries`, `SQLEXCEPTION` rollback) *(Educational demonstration)* | `a04_customer` (10), `a04_accounts` (8), `a04_merchants` (6 raw / 7 reconciled), `a04_transactions` (10) — *Public Safe* | `P04_T01`–`P04_T24` (`24` assertions incl. `14` transfer tests) + `N07`–`N08` (`2` negative checks) |
| `05` | [Retail & Store Sales Profitability Analytics](./projects/05-sales-data-analysis/README.md) | `proj05_sales_analytics` | Gross-to-net revenue, COGS, and net margin waterfall (`vw_sales_financial_ledger`), `COALESCE(discount, 0)` NULL-safe arithmetic, sales rep promotion procedure | `zero_sales_data` (8), `a01_store_sales` (10), `a01_employee_sales` (8), `a01_products` (19) — *Public Safe* | `P05_T01`–`P05_T10` (`10` assertions) + `N09`–`N10` (`2` negative constraint checks) |
| `06` | [Non-Destructive SQL Data Cleaning & Bank Churn Study](./projects/06-customer-data-cleaning/README.md) | `proj06_data_cleaning_churn` | Window deduplication (`ROW_NUMBER()` + composite `UNIQUE` business key, `20 -> 7` rows), `@gmil.com` domain repair, Excel subtraction-corrupted phone nulling (`-4912`), multi-factor European bank churn cohort analysis | `zero_employee_records` (20), `zero_employees_record` (8), `a06_users` (6), `zero_customer_records` (9,999), `zero_cleandata_synthetic.csv` (5 synthetic rows) | `P06_T01`–`P06_T10` (`10` assertions) + `N11`–`N12` (`2` negative constraint checks) |
| `07` | [E-Commerce Order, Returns & Payment Reconciliation](./projects/07-ecommerce-payment-reconciliation/README.md) | `proj07_ecommerce_reconciliation` | 4-table normalized warehouse (`order_master`, `returns_report`, `pg_settlement_ledger`, `non_order_settlements`), pure MySQL 8.0 implementation of 6 BI analytical zones, Order-to-Cash unsettled payout & duplicate settlement alert engine | 100% synthetic public suite (`datasets/synthetic/myntra_*_synthetic.csv`, `seller_id=90001`); raw commercial archive excluded via `.gitignore` | `P07_T01`–`P07_T10` (`10` assertions) + `N13`–`N14` (`2` negative constraint checks) |

### Representative SQL Implementation Highlight (Project 04 Atomic Account Transfer)

```sql
-- Canonical ascending lock ordering (reduces AB/BA deadlock risk) + both-account existence check
SET v_first_lock  = LEAST(p_from_account_id, p_to_account_id);
SET v_second_lock = GREATEST(p_from_account_id, p_to_account_id);

START TRANSACTION;
SELECT account_id INTO v_first_exists  FROM accounts WHERE account_id = v_first_lock  FOR UPDATE;
SELECT account_id INTO v_second_exists FROM accounts WHERE account_id = v_second_lock FOR UPDATE;

-- Verify BOTH source and destination accounts exist and hold Verified KYC before any UPDATE
SELECT a.customer_id, a.balance, c.kyc_status INTO v_from_owner_id, v_from_balance, v_from_kyc
FROM accounts a INNER JOIN customer c ON a.customer_id = c.customer_id WHERE a.account_id = p_from_account_id;

SELECT a.customer_id, a.balance, c.kyc_status INTO v_to_owner_id, v_to_balance, v_to_kyc
FROM accounts a INNER JOIN customer c ON a.customer_id = c.customer_id WHERE a.account_id = p_to_account_id;
```

## 4. Technology Stack & Tooling

- **Database Engine**: MySQL Server `8.0.44+` (`InnoDB`, `utf8mb4_0900_ai_ci`, `ONLY_FULL_GROUP_BY`, `STRICT_TRANS_TABLES`)
- **Validation & Automation**: Python `3.11+` (`tests/validate_repository.py`), Bash (`tests/run_mysql_tests.sh`), GNU Make (`Makefile`), SQLFluff (`3.0.7`, `.sqlfluff`), GitHub Actions CI (`.github/workflows/ci.yml`)

## 5. Quick Start & Safe Testing Instructions

### A. Run Offline Static, Privacy, Link & SQLite Supplementary Validator (Zero Dependencies)
Works in any environment with Python 3.11+ without needing a running MySQL server:
```bash
make test
# Or directly:
PYTHONDONTWRITEBYTECODE=1 python3 -B tests/validate_repository.py
```
This executes **Category A**:
- **Gate 1**: Repository & artifact integrity (`0` redundant scripts or `__pycache__` artifacts).
- **Gate 2**: Full-repository content privacy & secret scan across all `251` text/Markdown/SQL/CSV/code/config files (`10` rules, `0` violations).
- **Gate 3**: Static MySQL 8.0 DDL & modular script audit (`43` SQL scripts).
- **Gate 4**: Relative Markdown link verification (`237` relative links across `82` Markdown files).
- **Gate 5**: `84 / 84` SQLite supplementary relational assertions (`P01_T01`–`P07_T10`, including `P04_T11`–`P04_T24`).
- **Gate 6**: `14 / 14` SQLite supplementary negative constraint checks (`N01`–`N14`).

### B. Run Live MySQL 8.0.44 Integration & Negative Constraint Suites Safely (Categories B & C)
To protect developer working databases, `tests/run_mysql_tests.sh` **never** runs against an unverified local MySQL server by default:
```bash
# Preferred Safe Method: Launches an isolated disposable mysql:8.0.44 Docker container on port 33306
# and destroys it automatically on exit (even if a test fails)
make test-mysql-docker
# Equivalent to:
bash tests/run_mysql_tests.sh --docker-disposable

# Alternative: Run against a dedicated test MySQL 8.0.44 server with explicit opt-in
ALLOW_DISPOSABLE_MYSQL_TEST=1 ALLOW_DESTRUCTIVE_CLEANUP=1 bash tests/run_mysql_tests.sh
```
This executes **Category B** (`84 / 84` native MySQL 8.0.44 assertions across all 7 projects, including native execution of all stored procedures, triggers, views, and the 11 Project 04 banking transfer tests) and **Category C** (`14 / 14` native MySQL 8.0.44 negative constraint checks in [`tests/test_negative_constraints.sql`](./tests/test_negative_constraints.sql)).

## 6. Repository Navigation

- **Practical Database Projects (`projects/`)**:
  - [`01-employee-salary-analysis`](./projects/01-employee-salary-analysis/README.md) | [`02-restaurant-delivery-database`](./projects/02-restaurant-delivery-database/README.md) | [`03-ecommerce-order-management`](./projects/03-ecommerce-order-management/README.md) | [`04-banking-transaction-database`](./projects/04-banking-transaction-database/README.md) | [`05-sales-data-analysis`](./projects/05-sales-data-analysis/README.md) | [`06-customer-data-cleaning`](./projects/06-customer-data-cleaning/README.md) | [`07-ecommerce-payment-reconciliation`](./projects/07-ecommerce-payment-reconciliation/README.md)
- **22 MySQL 8.0 Learning Modules (`learning/`)**:
  - [Complete 22-Module Curriculum Roadmap](./documentation/MYSQL_LEARNING_ROADMAP.md) (`01-database-fundamentals` through `22-advanced-mysql`, each with `README.md` + runnable `examples.sql`)
- **20-Category SQL Query Library (`sql-queries/`)**:
  - [Master Query Library Index](./sql-queries/README.md) (`01-database-basics` through `20-advanced-sql`, each with a 12-point engineering documentation card and runnable `.sql` script)
- **Database Architecture & Data Dictionary (`database-design/`)**:
  - [Mermaid ER Diagrams for All 7 Projects](./database-design/er-diagrams/er_diagrams_all_projects.md)
  - [Complete 68-Table Data Dictionary](./database-design/data-dictionaries/complete_data_dictionary.md)
  - [Consolidated MySQL 8.0 Project Schemas](./database-design/schemas/consolidated_project_schemas.sql)
- **SQL Interview Preparation (`sql-interview-preparation/`)**:
  - [15 Beginner Questions](./sql-interview-preparation/beginner/README.md) | [15 Intermediate Questions](./sql-interview-preparation/intermediate/README.md) | [15 Advanced Questions](./sql-interview-preparation/advanced/README.md) | [15 Solved Practical SQL Problems](./sql-interview-preparation/practical-problems/README.md) ([`practical_solutions.sql`](./sql-interview-preparation/practical-problems/practical_solutions.sql))
- **Datasets & Original Archive (`datasets/`, `learning-archive/`)**:
  - [Dataset Documentation & Synthetic Data Guide](./datasets/dataset-documentation/README.md)
  - [61 Publicly Safe Original SQL Dumps](./learning-archive/original-sql-files/README.md)
- **Engineering Governance, Privacy & Release Documentation**:
  - [Project Index](./PROJECT_INDEX.md) | [Data Privacy Report](./documentation/DATA_PRIVACY_REPORT.md) | [Testing Report](./documentation/TESTING_REPORT.md) | [Dataset Inventory](./documentation/DATASET_INVENTORY.md) | [MySQL Setup Guide](./documentation/MYSQL_SETUP_GUIDE.md) | [SQL Style Guide](./documentation/SQL_STYLE_GUIDE.md) | [Security Policy](./SECURITY.md) | [GitHub Release Checklist](./GITHUB_RELEASE_CHECKLIST.md) | [Contributing Guide](./CONTRIBUTING.md) | [Changelog](./CHANGELOG.md)

## 7. Known Limitations & Educational Scope
1. **Educational Demonstration Scope**: All projects — particularly Project 04 (`proj04_banking_ledger`) — are educational database engineering demonstrations and are not production financial infrastructure.
2. **Synthetic Public Sample Sizes for Restricted Datasets**: Because the raw commercial marketplace files (`myntra_*`, `25` CSVs, `Book2.xlsm`) and personal address dump (`zero_cleandata.sql`) contain restricted records, they are excluded via `.gitignore`. Projects 06 and 07 execute out-of-the-box against 5-row schema-faithful synthetic sample datasets in [`datasets/synthetic/`](./datasets/dataset-documentation/README.md).
3. **Offline Sandbox vs. Live MySQL Execution**: Category A (`tests/validate_repository.py`) runs in any offline Python environment using SQLite 3 supplementary compatibility shims, whereas Categories B and C (`tests/run_mysql_tests.sh` and `tests/test_negative_constraints.sql`) require a live MySQL 8.0.44 container (`make test-mysql-docker`) or GitHub Actions CI.

## 8. Author & License
- **Author**: **Akshay Budarapu**
- **License**: Distributed under the **[MIT License](./LICENSE)** (subject to owner release confirmations in [`GITHUB_RELEASE_CHECKLIST.md`](./GITHUB_RELEASE_CHECKLIST.md)).
