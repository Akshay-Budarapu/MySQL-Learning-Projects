# Complete Repository File & Module Index (`PROJECT_INDEX.md`)

## 1. Root Engineering & Release Governance Files
- [`README.md`](./README.md) — Primary portfolio overview, architecture diagram, project matrix, and quick-start testing guide.
- [`PROJECT_INDEX.md`](./PROJECT_INDEX.md) — Complete navigable directory index of the repository.
- [`GITHUB_RELEASE_CHECKLIST.md`](./GITHUB_RELEASE_CHECKLIST.md) — Pre-release verification checklist separating automated checks from external/owner-dependent approvals.
- [`SECURITY.md`](./SECURITY.md) — Data privacy protection policy, educational scope disclaimer, and safe database testing rules.
- [`CONTRIBUTING.md`](./CONTRIBUTING.md) — Contribution quality gates and local test execution commands.
- [`CHANGELOG.md`](./CHANGELOG.md) — Chronological engineering log across Parts 1, 2, 3, and 4.
- [`LEARNING_PROGRESS.md`](./LEARNING_PROGRESS.md) — Progression matrix mapping original archive work to enhanced engineering implementations.
- [`LINKEDIN_PROJECT_DESCRIPTIONS.md`](./LINKEDIN_PROJECT_DESCRIPTIONS.md) — Portfolio showcase summaries for all 7 database projects (with `<your-username>` placeholder for owner confirmation).
- [`FINAL_DELIVERY_REPORT.md`](./FINAL_DELIVERY_REPORT.md) — Comprehensive engineering remediation, testing, privacy, and release readiness report.
- [`LICENSE`](./LICENSE) — MIT License (`Copyright (c) 2026 Akshay Budarapu`).
- [`Makefile`](./Makefile) — Developer task runner (`make test`, `make test-mysql-docker`, `make test-mysql`, `make check-privacy`, `make check-links`, `make lint`).
- [`.gitignore`](./.gitignore), [`.editorconfig`](./.editorconfig), [`.sqlfluff`](./.sqlfluff), [`.env.example`](./.env.example), [`.github/workflows/ci.yml`](./.github/workflows/ci.yml).

## 2. Core Engineering & Governance Documentation (`documentation/`)
- [`documentation/PROJECT_AUDIT.md`](./documentation/PROJECT_AUDIT.md) — Complete inventory and classification of the 95-file source archive (`69` SQL, `25` CSV, `1` XLSM).
- [`documentation/REPOSITORY_ENGINEERING_AUDIT.md`](./documentation/REPOSITORY_ENGINEERING_AUDIT.md) — Technical audit and architectural remediation record.
- [`documentation/DATA_PRIVACY_REPORT.md`](./documentation/DATA_PRIVACY_REPORT.md) — 5-tier privacy classification (`61` safe + `8` restricted `.sql` files = `69`) and 10-rule content scanner specification using neutral descriptions.
- [`documentation/DATASET_INVENTORY.md`](./documentation/DATASET_INVENTORY.md) — Delimiter, row/column count, and schema mapping for all 25 CSVs and `Book2.xlsm`.
- [`documentation/TESTING_REPORT.md`](./documentation/TESTING_REPORT.md) — Separate test summaries for Category A (Offline/SQLite), Category B (Live MySQL 8.0.44 84 assertions), Category C (Live MySQL 14 negative constraint checks), and Category D (Concurrency).
- [`documentation/MYSQL_SETUP_GUIDE.md`](./documentation/MYSQL_SETUP_GUIDE.md) — MySQL 8.0 setup and safe disposable Docker test execution guide.
- [`documentation/MYSQL_LEARNING_ROADMAP.md`](./documentation/MYSQL_LEARNING_ROADMAP.md) — 22-module progressive curriculum roadmap.
- [`documentation/SQL_STYLE_GUIDE.md`](./documentation/SQL_STYLE_GUIDE.md) — Naming, data typing, formatting, and transaction conventions.

## 3. Seven Practical MySQL 8.0 Database Projects (`projects/`)
1. [`projects/01-employee-salary-analysis/README.md`](./projects/01-employee-salary-analysis/README.md) (`schema.sql`, `sample_data.sql`, `indexes.sql`, `views.sql`, `stored_procedures.sql`, `analysis.sql`, `tests/test_project.sql` — `10` assertions `P01_T01`–`P01_T10`)
2. [`projects/02-restaurant-delivery-database/README.md`](./projects/02-restaurant-delivery-database/README.md) (`10` assertions `P02_T01`–`P02_T10`)
3. [`projects/03-ecommerce-order-management/README.md`](./projects/03-ecommerce-order-management/README.md) (`10` assertions `P03_T01`–`P03_T10`)
4. [`projects/04-banking-transaction-database/README.md`](./projects/04-banking-transaction-database/README.md) (`24` assertions `P04_T01`–`P04_T24`, including `14` transfer integrity assertions `P04_T11`–`P04_T24`)
5. [`projects/05-sales-data-analysis/README.md`](./projects/05-sales-data-analysis/README.md) (`10` assertions `P05_T01`–`P05_T10`)
6. [`projects/06-customer-data-cleaning/README.md`](./projects/06-customer-data-cleaning/README.md) (`10` assertions `P06_T01`–`P06_T10`)
7. [`projects/07-ecommerce-payment-reconciliation/README.md`](./projects/07-ecommerce-payment-reconciliation/README.md) (`10` assertions `P07_T01`–`P07_T10`)

## 4. Automated Verification & Test Suites (`tests/`)
- [`tests/README.md`](./tests/README.md) — Overview of Categories A, B, C, and D and safe execution commands.
- [`tests/validate_repository.py`](./tests/validate_repository.py) — Category A 6-Gate validator (integrity, 251-file privacy scan, static MySQL 8.0 DDL check, relative link check, 84 SQLite supplementary assertions, 14 SQLite constraint checks).
- [`tests/run_mysql_tests.sh`](./tests/run_mysql_tests.sh) — Safe live MySQL 8.0.44 runner supporting `--docker-disposable` and explicit opt-in guardrails (`ALLOW_DISPOSABLE_MYSQL_TEST=1`).
- [`tests/test_negative_constraints.sql`](./tests/test_negative_constraints.sql) — Category C live MySQL 8.0.44 negative constraint test suite (`N01`–`N14`).

## 5. Learning Curriculum, Query Library, Architecture & Interview Prep
- **22 Learning Modules**: [`learning/01-database-fundamentals/README.md`](./learning/01-database-fundamentals/README.md) through [`learning/22-advanced-mysql/README.md`](./learning/22-advanced-mysql/README.md).
- **20 SQL Query Categories**: [`sql-queries/README.md`](./sql-queries/README.md) (`sql-queries/01-database-basics/` through `sql-queries/20-advanced-sql/`).
- **Database Design**: [`database-design/er-diagrams/er_diagrams_all_projects.md`](./database-design/er-diagrams/er_diagrams_all_projects.md), [`database-design/data-dictionaries/complete_data_dictionary.md`](./database-design/data-dictionaries/complete_data_dictionary.md), [`database-design/schemas/consolidated_project_schemas.sql`](./database-design/schemas/consolidated_project_schemas.sql).
- **SQL Interview Preparation**: [`sql-interview-preparation/beginner/README.md`](./sql-interview-preparation/beginner/README.md), [`sql-interview-preparation/intermediate/README.md`](./sql-interview-preparation/intermediate/README.md), [`sql-interview-preparation/advanced/README.md`](./sql-interview-preparation/advanced/README.md), [`sql-interview-preparation/practical-problems/README.md`](./sql-interview-preparation/practical-problems/README.md).
- **Datasets & Archive**: [`datasets/dataset-documentation/README.md`](./datasets/dataset-documentation/README.md), [`learning-archive/original-sql-files/README.md`](./learning-archive/original-sql-files/README.md).
