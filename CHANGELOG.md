# Changelog & Portfolio Enhancement Log (`CHANGELOG.md`)

## [2.4.0] — Final MySQL Lock-Read Review & Release Documentation Reconciliation

### 1. MySQL Locking Read Hardening
- Replaced aggregate `COUNT(*) ... FOR UPDATE` reads in Project 04's merchant debit and account transfer procedures with direct unique/primary-key `SELECT ... INTO ... FOR UPDATE` reads.
- Kept account locks in canonical ascending account-ID order and explicitly handled missing-row `NOT FOUND` conditions before any balance mutation.
- Preserved rollback/resignal behavior and duplicate-key protection. Canonical lock ordering reduces a class of circular-wait risk; it does not guarantee deadlock-free execution.

### 2. Verification Documentation Reconciled
- Independently reran the offline validator: `84/84` SQLite supplementary assertions, `14/14` SQLite supplementary constraint checks, `251` files scanned with `0` privacy findings, `43` SQL scripts statically audited, and `237/237` relative Markdown links verified across `82` Markdown files.
- Corrected stale current-state references to `189`/`253` links and `81` functional assertions in README, test, setup, index, and release documentation.
- Live MySQL 8.0.44, SQLFluff, GitHub Actions, and multi-session concurrency execution remain pending; no results are claimed for those checks.

## [1.0.0] — Complete Archive Audit, Learning Curriculum & 7-Project Portfolio Release

### 1. Original Files Preserved
- Audited all **95 files** in `a01_the.zip` (`69` `.sql` files, `25` `.csv` files, `1` `.xlsm` workbook).
- Preserved all **61 publicly safe original `.sql` dumps** verbatim in `learning-archive/original-sql-files/`.
- Preserved the 8 commercial/PII-restricted `.sql` dumps, 25 commercial `.csv` files, and `Book2.xlsm` in the private local archive while excluding them from public GitHub distribution via `.gitignore`.

### 2. SQL Queries & Schema Defects Identified and Corrected
- **Missing Primary Keys Fixed**: Added explicit `PRIMARY KEY` constraints in project DDL for `a01_employee`, `a01_store_sales`, `a01_the`, `a03_employees`, `a06_employees`, `zero_employee_records_cleaned`, `zero_customer_records`, and `myntra.order_master`.
- **Floating-Point Currency Fixed**: Upgraded `DOUBLE` monetary columns (`Base_Salary`, `Overtime_Pay`, `Longevity_Pay`, `final_amount`, `total_mrp`) to exact `DECIMAL(12,2)` / `DECIMAL(10,2)` in cleaned project schemas.
- **Column Names with Spaces Fixed**: Normalized raw column names containing spaces (`seller id`, `order line id`, `final amount` in `myntra_orj/orf/orm/order_init` and `a06_order_jan`) to clean `snake_case` in Project 07's warehouse schema.
- **Misleading Filename Documented**: Documented that `a06_order_jan.sql` (2,520 rows, March dates `2026-03-01` to `2026-03-31`) is a duplicate dump of `myntra_orm.sql` (March orders), not January.
- **Orphan Foreign Keys Surfaced**: Identified `merchant_id = 204` in `a04_transactions` (rows `304`, `310`) missing from `a04_merchants`, `dept_id = 40` in `a06_employees` (rows `111`, `112`) missing from `a06_departments`, and `customer_id IS NULL` in `a03_orders` (rows `105`, `107`).

### 3. Added Constraints & Indexes
- Added explicit `FOREIGN KEY` constraints to Project 02 (`a02_*` 6-table restaurant schema), Project 04 (`a04` banking schema after resolving merchant `204`), and Project 07 (`returns_report` and `pg_settlement_ledger` referencing `order_master.order_line_id`).
- Added purposeful B-Tree indexes (`idx_om_release_id`, `idx_om_created_on`, `idx_om_month_status`, `idx_om_brand_article`) with full explanations in Module 19 and Project 07.

### 4. New Queries, Projects & Documentation Created
- Authored **22 MySQL Learning Modules** (`learning/01-*` to `learning/22-*`) with runnable `examples.sql`.
- Authored **20 Categorized Query Library Folders** (`sql-queries/01-*` to `sql-queries/20-*`) with 12-point Phase 3 documentation cards.
- Extracted and documented **7 Independent Database Projects** (`projects/01-*` to `projects/07-*`).
- Authored **SQL Interview Preparation Suite** (`sql-interview-preparation/`) with 31 conceptual Q&As and 15 solved & verified practical coding problems.
- Created **Complete Data Dictionary** for all 68 tables and **Mermaid ER Diagrams** for all relational projects (`database-design/`).

### 5. Dataset Cleaning & Testing Results
- Built non-destructive SQL cleaning scripts for `zero_employee_records` (`20 -> 7` rows), `zero_employees_record` (email domain typo, negative phone strings, self-manager cycle), and `a06_users` (`6 -> 4` unique emails).
- Created 4 synthetic public CSV datasets in `datasets/synthetic/`.
- Verified all 67 user SQL tables, 25 CSVs, `Book2.xlsm` cached formulas, and all analytical queries in `audit_verification.sqlite` (`documentation/TESTING_REPORT.md`).

## [2.0.0] — Part 2 Complete Repository Enhancement & Professional Engineering Transformation

### 1. Critical Audit & Defect Remediation (`documentation/REPOSITORY_ENGINEERING_AUDIT.md`)
- Audited all 202 files from Phase 1 and remediated 8 technical weaknesses (`W-01` through `W-08`).
- Eliminated raw `mysqldump` concatenation in Projects 02–06 (`01_schema_and_data.sql`) by refactoring every project into isolated, modular SQL scripts (`schema.sql`, `sample_data.sql`, `indexes.sql`, `views.sql`, `stored_procedures.sql`, `analysis.sql`, `tests/test_project.sql`).
- Corrected Project 05 `zero_sales_data` Clothing COGS (`₹30,000.00`), Clothing Net Profit (`₹18,400.00`, `38.02%` margin), and total portfolio Net Profit (`₹88,900.00`, `24.10%` margin) caught by `tests/validate_repository.py`.
- Corrected Project 03 `order_items` row 14 (`Burger, 150.00, 3`) to match the exact original `a05_order_items.sql` dump (`₹2,790.00` total delivered revenue).
- Replaced the 6-line stub in `database-design/schemas/consolidated_project_schemas.sql` with the complete consolidated DDL across all 7 projects.

### 2. Executable Testing, Linting & CI/CD Infrastructure Added
- Created 24 executable SQL assertions across `projects/01-*/tests/test_project.sql` through `projects/07-*/tests/test_project.sql`.
- Created `tests/validate_repository.py`, `tests/run_mysql_tests.sh`, and `tests/README.md`.
- Added `.editorconfig`, `.sqlfluff`, `.env.example`, `Makefile`, `CONTRIBUTING.md`, `documentation/SQL_STYLE_GUIDE.md`, and `.github/workflows/ci.yml` (with a live `mysql:8.0.44` service container).

## [3.0.0] — Part 3 Deep Technical Remediation, Full Verification & Portfolio Excellence

### 1. Project 03 Hybrid Catalog & Historical Snapshot Architecture (Phase 2)
- Linked `order_items` to `products(product_id)` via `fk_order_items_product` (`ON DELETE RESTRICT ON UPDATE CASCADE`) while retaining `product_name` and `price` on `order_items` as immutable historical checkout snapshots.
- Added `vw_product_catalog_vs_snapshot` and `sp_update_catalog_product_price`, and verified in `P03_T05` and `N06_RESTRICT_PRODUCT_DELETE` that catalog price changes preserve historical invoice revenue (`₹2,000.00` on Pizza) while blocking deletion of ordered catalog items.

### 2. Project 04 Hardened Banking Transaction Safety (Phase 3)
- Re-engineered `sp_execute_verified_merchant_debit` with `DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;`, positive-amount validation, duplicate `transaction_id` prevention (`FOR UPDATE`), registered-merchant validation, account existence & ownership authorization (`a.customer_id = p_customer_id`), KYC status verification (`Verified`), pessimistic row locking (`SELECT ... FOR UPDATE`), and insufficient-funds logging (`Failed` without balance modification).
- Added `sp_transfer_between_accounts` with canonical ascending lock ordering (`LEAST` -> `GREATEST`) and documented multi-session concurrency tests.

### 3. Canonical Modular Execution Path & Repository Cleanup (Phase 7 & Phase 13)
- Removed all 14 redundant combined scripts (`01_schema_and_data.sql` and `02_analytical_queries.sql`) across Projects 01–07 in favor of the single canonical modular path (`schema.sql` -> `sample_data.sql` -> `indexes.sql` -> `views.sql` -> `stored_procedures.sql` -> `analysis.sql` -> `tests/test_project.sql`).
- Removed `tests/__pycache__/validate_repository.cpython-311.pyc` and added `sys.dont_write_bytecode = True` and Gate 1 artifact detection.
- Reconciled the 69-file SQL archive breakdown (`56` Tier 1 + `3` Tier 2 + `1` Tier 3 + `7` Tier 4 + `2` Tier 5 = `69` total `.sql` files; `61` publicly safe + `8` restricted) across all documentation.

### 4. Comprehensive 6-Gate Validator, 70 Behavioral Assertions & 14 Negative Constraint Tests (Phase 4 & Phase 5)
- Expanded per-project SQL tests from 24 static checks to **70 functional and behavioral assertions** (`P01_T01`–`P07_T10`) plus **14 negative constraint enforcement tests** (`N01`–`N14`), verifying actual trigger and stored procedure side effects.
- Reconciled Project 05 `Rahul` net profit (`₹37,200.00`), `Online` channel net profit (`₹57,500.00`), and `products` inventory valuation (`₹3,607,000.00`).

## Part 4 — Final GitHub Release Preparation, Security Audit & Production-Quality Verification

### 1. Project 04 Banking Transfer Integrity Remediation (`sp_transfer_between_accounts`)
- Added `account_transfers` and `transfer_ledger_entries` tables to `projects/04-banking-transaction-database/schema.sql` and `database-design/schemas/consolidated_project_schemas.sql`.
- Rewrote `sp_transfer_between_accounts` to enforce 16 integrity requirements: positive ID validation, distinct source/destination accounts, strictly positive transfer amount, duplicate `transfer_id` idempotency guard (`FOR UPDATE`), canonical ascending lock ordering (`LEAST` -> `GREATEST`, noting it reduces AB/BA deadlock risk without claiming absolute deadlock elimination), explicit existence checks on both source and destination accounts prior to any `UPDATE`, source ownership authorization, `Verified` KYC eligibility on both source and destination accounts, sufficient source balance, `ROW_COUNT() = 1` verification on both debit and credit updates, paired `Debit` and `Credit` rows in `transfer_ledger_entries`, and `DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;`.
- Added 11 dedicated functional MySQL transfer assertions (`P04_T11`–`P04_T21`) to `projects/04-banking-transaction-database/tests/test_project.sql` (bringing Project 04 to 21 assertions and the repository total to **81 functional assertions**).

### 2. Full-Repository Content Privacy Audit & Redaction
- Expanded Gate 2 of `tests/validate_repository.py` to scan **all 251 text files** in the repository (including all `.md` README and documentation files alongside `.sql`, `.csv`, `.py`, `.sh`, `.yml`, and config files) across 10 rules without echoing matched sensitive strings.
- Redacted all specific commercial seller names, seller/warehouse IDs, brand names, real bank UTR prefixes, tax invoice prefixes, courier tracking prefixes, and personal address fragments from Markdown documentation into neutral category descriptions.

### 3. Safe MySQL Testing Architecture & Live Negative Constraint Suite
- Added `tests/test_negative_constraints.sql` (`sp_run_all_negative_constraint_tests()`) to execute all 14 negative constraint checks (`N01`–`N14`) natively inside live MySQL 8.0.44.
- Upgraded `tests/run_mysql_tests.sh` with `--docker-disposable` mode (isolated `mysql:8.0.44` container on port `33306` with `EXIT` trap cleanup), explicit opt-in guardrails (`ALLOW_DISPOSABLE_MYSQL_TEST=1`), and pre-flight `INFORMATION_SCHEMA.SCHEMATA` collision detection so developer databases are never overwritten accidentally.
- Reconciled all testing documentation (`README.md`, `tests/README.md`, `documentation/TESTING_REPORT.md`, `FINAL_DELIVERY_REPORT.md`) to report separate, honest summaries for Category A (Offline/SQLite), Category B (Live MySQL 81 assertions), Category C (Live MySQL 14 negative constraint tests), and Category D (Concurrency verification).
- Added `SECURITY.md` and `GITHUB_RELEASE_CHECKLIST.md`.

## Part 5 — Final MySQL-Specific Bug Fixes & Pre-Release Verification

### 1. Explicit MySQL `NOT FOUND` (`SQLSTATE '02000'`) Handling in Project 04 Stored Procedures
- Added `DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN SET v_not_found = 1; END;` to both `sp_execute_verified_merchant_debit` and `sp_transfer_between_accounts` in `projects/04-banking-transaction-database/stored_procedures.sql`.
- Changed canonical ascending lock acquisition on `v_first_lock` and `v_second_lock` to `SELECT COUNT(*) INTO ... FROM accounts WHERE account_id = ... FOR UPDATE;` so locking a non-existent account ID never triggers an unhandled `SQLSTATE '02000'` condition before the explicit existence checks.
- Reset `v_not_found = 0` immediately before each endpoint `SELECT ... INTO ... FOR UPDATE` query so missing source accounts reliably roll back and return `ERR_SOURCE_ACCOUNT_NOT_FOUND`, and missing destination accounts reliably roll back and return `ERR_DEST_ACCOUNT_NOT_FOUND`.

### 2. Genuine Stored-Procedure Rollback Test (`P04_T21`) & Expanded Transfer Test Coverage (`P04_T22`–`P04_T24`)
- Replaced `P04_T21` with a real trigger-based failure-injection test (`trg_inject_credit_ledger_failure` + `sp_test_p04_t21_rollback_on_failure`) that invokes `sp_transfer_between_accounts(509, 1, 101, 103, 1000.00, ...)`, forces a `SIGNAL SQLSTATE '45000'` failure when inserting the second (`Credit`) ledger entry, catches the `RESIGNAL` exception, drops the test trigger and helper procedure, and verifies that source balance (`15000.00`), destination balance (`20000.00`), `account_transfers` (`0` rows), and `transfer_ledger_entries` (`0` rows) were completely rolled back by `sp_transfer_between_accounts`'s `EXIT HANDLER`.
- Added `P04_T22` (invalid/zero IDs -> `ERR_INVALID_ACCOUNT_ID`), `P04_T23` (ineligible `Pending`-KYC source account `102` -> `ERR_SOURCE_INELIGIBLE_KYC`), and `P04_T24` (zero `0.00` and `NULL` transfer amounts -> `ERR_INVALID_AMOUNT`), expanding Project 04 to `24` assertions and the repository total to **`84` functional assertions**.

### 3. Exact `MYSQL_ERRNO` Verification in `tests/test_negative_constraints.sql` & Strict `make lint`
- Upgraded `tests/test_negative_constraints.sql` to capture `GET DIAGNOSTICS CONDITION 1 v_errno = MYSQL_ERRNO, v_sqlstate = RETURNED_SQLSTATE;` inside its `CONTINUE HANDLER FOR SQLEXCEPTION` and assert the exact expected MySQL error number (`3819` for `CHECK` constraint violations `N01, N03, N07, N09, N13`; `1452` for child `FOREIGN KEY` violations `N02, N04, N05, N08, N14`; `1451` for parent `ON DELETE RESTRICT` violation `N06`; and `1062` for `PRIMARY KEY` / `UNIQUE` violations `N10, N11, N12`).
- Updated `Makefile` so `make lint` strictly fails with exit code `1` and installation instructions when `sqlfluff` is not installed (moving the offline fallback to `make lint-optional`).
