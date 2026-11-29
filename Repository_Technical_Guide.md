# MySQL-Learning-Projects — Complete Repository Technical Guide & Engineering Audit

## PART I — EXECUTIVE OVERVIEW

### 1. Document Information

| Field | Value |
| ----- | ----- |
| **Document Title** | Complete Repository Technical Guide & Engineering Audit (`documentation/REPOSITORY_TECHNICAL_GUIDE.md`) |
| **Repository Name** | `MySQL-Learning-Projects` |
| **Repository Owner / Author** | Akshay Budarapu |
| **Repository URL** | <https://github.com/Akshay-Budarapu/MySQL-Learning-Projects> |
| **Documentation Version** | `1.0.0` (aligned with repository release `v2.4.0` and commit `2e74a69`) |
| **Date of Generation** | `2026-11-29` |
| **Target MySQL Version** | MySQL Server `8.0.44+` (`InnoDB`, `utf8mb4`, `utf8mb4_0900_ai_ci`, `ONLY_FULL_GROUP_BY`, `STRICT_TRANS_TABLES`) |
| **License** | MIT License (`Copyright (c) 2026 Akshay Budarapu`, per [LICENSE](https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/blob/main/LICENSE)) |
| **Intended Audience** | Technical interviewers, hiring managers, database engineers, code reviewers, academic evaluators, and developers onboarding to or maintaining this repository |
| **Scope** | End-to-end architectural reverse-engineering, schema and SQL audit, testing and CI/CD review, learning curriculum inventory, and engineering limitations analysis across all 252 repository files |
| **Source-of-Truth Statement** | Every schema, table, column, key, constraint, trigger, view, stored procedure, test ID, script, and workflow behavior in this guide is verified directly from the repository source files at commit `2e74a69` (`Fix MySQL 8.0.44 banking schema compatibility`) and the matching repository archive. Independently executed offline checks (Category A) and inspected GitHub Actions CI run status (Run #4) are explicitly distinguished from owner-reported or manual-only verification steps. |

### 2. Executive Summary

[`MySQL-Learning-Projects`](https://github.com/Akshay-Budarapu/MySQL-Learning-Projects) is a structured MySQL 8.0 database engineering, analytical SQL, data cleaning, and automated verification portfolio authored by Akshay Budarapu. Rather than collecting disconnected toy SQL snippets, the repository transforms an audited 95-file real-world SQL and analytics workspace (originally 69 `mysqldump` exports, 25 CSV datasets, and 1 multi-sheet Excel BI workbook, `Book2.xlsm`) into an engineered, reproducible, privacy-sanitized, and CI-validated database repository containing **252 files** across **10 top-level directories** and **16 root governance files**.

#### What Problems the Repository Demonstrates Solving

1. **Relational Integrity & Schema Hardening**: Converting unconstrained legacy dumps (missing primary keys, floating-point currency columns, orphan foreign keys, and nullable keys) into normalized MySQL 8.0 `InnoDB` schemas enforcing `PRIMARY KEY`, `FOREIGN KEY` (`ON DELETE RESTRICT` / `CASCADE` / `SET NULL`, `ON UPDATE CASCADE`), `UNIQUE`, `CHECK`, and `DECIMAL` monetary precision.

2. **Transactional & Concurrency Safety**: Implementing atomic account-to-account transfers and verified merchant debits (`projects/04-banking-transaction-database`) with explicit `START TRANSACTION` / `COMMIT` / `ROLLBACK`, `DECLARE EXIT HANDLER FOR SQLEXCEPTION`, `DECLARE CONTINUE HANDLER FOR NOT FOUND`, `SELECT ... FOR UPDATE` row locking, canonical `LEAST -> GREATEST` deadlock-prevention lock ordering, idempotency checks, and double-entry ledger recording.

3. **Historical Price Snapshot Preservation**: Modeling a hybrid catalog-and-snapshot e-commerce design (`projects/03-ecommerce-order-management`) where `order_items.product_id` references `products` with `ON DELETE RESTRICT`, while `order_items.price` preserves immutable checkout pricing so catalog updates never retroactively corrupt historical revenue.

4. **Non-Destructive Data Cleaning & Fan-Out-Safe Reconciliation**: Preserving raw staging tables alongside cleaned target tables (`projects/06-customer-data-cleaning`), deduplicating via `ROW_NUMBER() OVER (PARTITION BY ...)`, repairing email domain typos and negative phone corruption, and reconciling Order-to-Cash marketplace settlements, returns, and courier RTOs without join fan-out (`projects/02-restaurant-delivery-database`, `projects/07-ecommerce-payment-reconciliation`).

5. **Publication Privacy Hygiene & Reproducible Verification**: Excluding 8 sensitive commercial/PII SQL dumps, 25 commercial CSVs, and `Book2.xlsm` via [.gitignore](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/blob/main/.gitignore), replacing them with 100% synthetic datasets, and enforcing a 10-rule automated privacy scanner across all repository files alongside an 84-assertion functional suite and 14 negative-constraint tests in GitHub Actions CI.

#### Technology Stack Verified in Source

* **Database Engine**: MySQL Server `8.0.44` (`InnoDB`, `utf8mb4` / `utf8mb4_0900_ai_ci`)

* **Validation & Scripting**: Python `3.11+` (`tests/validate_repository.py`, using standard-library `sqlite3` for offline supplementary validation), Bash (`tests/run_mysql_tests.sh`), GNU Make (`Makefile`)

* **Static SQL Linting**: SQLFluff `3.0.7` (`.sqlfluff`, `dialect = mysql`)

* **Containerization & CI/CD**: Docker (`mysql:8.0.44` disposable container mode in `tests/run_mysql_tests.sh --docker-disposable`), GitHub Actions (`.github/workflows/ci.yml`)

* **Version Control & Standards**: Git, GitHub, `.editorconfig`, MIT License

#### Portfolio Value

For technical reviewers and hiring managers, the repository demonstrates end-to-end engineering maturity beyond syntax familiarity: schema provenance auditing (`documentation/PROJECT_AUDIT.md`), root-cause remediation of real MySQL 8.0.44 edge cases (such as replacing a `CHECK` constraint referencing a `FOREIGN KEY` column with `BEFORE INSERT`/`BEFORE UPDATE` triggers in commit `2e74a69`), automated negative-constraint testing via `GET DIAGNOSTICS`, failure-injection rollback testing (`P04_T21`), and strict separation between verified evidence and educational boundaries.

### 3. Repository Goals and Learning Outcomes

Every capability below is directly evidenced by repository source code:

| Skill Category | Concrete Capabilities Evidenced in Repository | Primary Source Locations |
| ----- | ----- | ----- |
| **Relational Database Design** | 1NF–3NF normalization, InnoDB clustered PKs, composite `UNIQUE` business keys, self-referencing hierarchies, hybrid catalog + snapshot modeling, staging vs. reconciled tables | `projects/01-*` to `projects/07-*`, `database-design/` |
| **SQL Querying** | `INNER`/`LEFT`/self joins, anti-joins (`LEFT JOIN ... IS NULL`, `NOT EXISTS` vs. `NOT IN` NULL traps), scalar/correlated subqueries, `UNION ALL`, `WITH` & `WITH RECURSIVE` CTEs | `projects/*/analysis.sql`, `sql-queries/01-*` to `20-*` |
| **Data Analysis & BI Modeling** | Window functions (`ROW_NUMBER`, `RANK`, `DENSE_RANK`, `LAG`, running totals, 3-row moving averages), `COALESCE`/`NULLIF` NULL-safe arithmetic, MoM growth, SLA turnaround (`DATEDIFF`), unit economics | `projects/01-*`, `02-*`, `05-*`, `07-*` |
| **Data Integrity & Constraints** | MySQL 8.0.16+ `CHECK` constraints, `FOREIGN KEY` referential actions (`RESTRICT`, `CASCADE`, `SET NULL`), trigger-enforced cross-column constraints where `CHECK` + `ON UPDATE CASCADE` conflict | `projects/*/schema.sql`, `tests/test_negative_constraints.sql` |
| **Database Programming** | Parameterized stored procedures (`IN`/`OUT`), `AFTER UPDATE` audit/sync triggers, `BEFORE INSERT`/`UPDATE` validation triggers, `SIGNAL SQLSTATE '45000'`, `GET DIAGNOSTICS` | `projects/*/stored_procedures.sql`, `projects/04-*/schema.sql` |
| **Transaction Management** | Explicit `START TRANSACTION` / `COMMIT` / `ROLLBACK`, `DECLARE EXIT HANDLER FOR SQLEXCEPTION`, `DECLARE CONTINUE HANDLER FOR NOT FOUND`, atomic multi-table double-entry writes, failure-injection rollback proof | `projects/01-*`, `02-*`, `03-*`, `04-*`, `05-*`, `06-*` |
| **Concurrency Control** | Pessimistic row locking (`SELECT ... FOR UPDATE`), canonical `LEAST`/`GREATEST` lock ordering to prevent deadlocks, idempotency enforcement on transaction/transfer IDs | `projects/04-banking-transaction-database/stored_procedures.sql` |
| **Testing & Quality Assurance** | 84 deterministic SQL assertions (`P01_T01`–`P07_T10`), 14 `MYSQL_ERRNO` negative-constraint tests (`N01`–`N14`), offline 6-gate Python/SQLite validator, SQLFluff 3.0.7 linting | `tests/`, `projects/*/tests/test_project.sql`, `.sqlfluff` |
| **DevOps, Automation & Safety** | Two-job GitHub Actions CI with `mysql:8.0.44` service container, disposable Docker runner, non-destructive schema guardrails (`ALLOW_DISPOSABLE_MYSQL_TEST=1`), Makefile orchestration | `.github/workflows/ci.yml`, `Makefile`, `tests/run_mysql_tests.sh` |
| **Technical Documentation & Governance** | Forensic archive audit, privacy classification, data dictionaries, ER diagrams, style guide, changelog, release checklist, honest provenance tracking | `documentation/`, `PROJECT_INDEX.md`, `LEARNING_PROGRESS.md`, `SECURITY.md` |

### 4. Repository Scope

The repository intentionally separates six distinct content classes so reviewers can trace what originated in raw learning dumps versus what was engineered as portfolio infrastructure:

1. **Preserved Original Archive (`learning-archive/`)**: Contains **61 publicly safe original `.sql` dumps** (`mysqldump` 10.13 / MySQL 8.0.44 exports) from the author's original 95-file workspace, plus README provenance notes explaining why 8 restricted `.sql` dumps (`zero_cleandata.sql`, `myntra_*.sql`, `a06_order_jan.sql`, `a06_rrm.sql`), 25 commercial `.csv` files, and `Book2.xlsm` are excluded via `.gitignore`.

2. **Modular Engineering Projects (`projects/`)**: **7 self-contained, executable MySQL 8.0 projects**, each following a canonical 8-file layout (`README.md`, `schema.sql`, `sample_data.sql`, `indexes.sql`, `views.sql`, `stored_procedures.sql`, `analysis.sql`, `tests/test_project.sql`).

3. **Structured Learning Curriculum (`learning/`)**: **22 progressive modules** (`01-database-fundamentals` through `22-advanced-mysql`), each pairing a conceptual `README.md` with runnable `examples.sql`.

4. **Categorized SQL Query Library & Interview Prep (`sql-queries/`, `sql-interview-preparation/`)**: **20 topic-indexed SQL query scripts** (`q01_01_database_basics.sql` through `q20_20_advanced_sql.sql`) and a 4-tier interview preparation suite (Beginner, Intermediate, Advanced, and 15 Practical Problems with `practical_solutions.sql`).

5. **Design & Dataset Assets (`database-design/`, `datasets/`)**: A 68-table data dictionary, consolidated ER diagrams, consolidated project schemas, 1 sanitized benchmark summary CSV, and 4 synthetic CSV datasets replacing excluded private/commercial data.

6. **Automated Validation, CI/CD & Governance (`tests/`, `.github/workflows/`, `documentation/`, root config)**: Offline and live MySQL 8.0.44 test runners, negative constraint tests, 10-rule privacy scanner, SQLFluff configuration, Makefile, and 9 audit/setup/roadmap documents.

**Explicitly Excluded from Scope**:

* Production application backends, REST APIs, ORM layers, authentication/RBAC user provisioning, TLS/encryption-at-rest configurations, automated backup/point-in-time recovery (PITR) scripts, and load/benchmark telemetry.

* Real customer PII, residential addresses, commercial marketplace invoices, bank UTRs, and courier tracking numbers.

## PART II — COMPLETE REPOSITORY ARCHITECTURE

### 5. Full Directory Structure

The repository contains **252 files** (16 root files + 236 files across 10 top-level directories, excluding `.git` internals).

```text
MySQL-Learning-Projects/
├── .editorconfig                                    # Cross-editor UTF-8, LF, 4-space SQL / 2-space MD / tab Makefile rules
├── .env.example                                     # Template MySQL connection env vars (127.0.0.1:3306, root, empty password)
├── .gitignore                                       # Excludes restricted commercial/PII dumps, CSVs, Book2.xlsm, Python/OS artifacts
├── .sqlfluff                                        # SQLFluff 3.0.7 config (mysql dialect, 120-char line limit, upper keywords)
├── CHANGELOG.md                                     # Release history (v1.0.0 initial portfolio release -> v2.4.0 lock-read/test fixes)
├── CONTRIBUTING.md                                  # Contribution quality gates, branch naming, and CI merge requirements
├── FINAL_DELIVERY_REPORT.md                         # Part 5 final MySQL bug fixes & pre-release verification report
├── GITHUB_RELEASE_CHECKLIST.md                      # Pre-release automated, external, and owner sign-off checklist
├── LEARNING_PROGRESS.md                             # Honest 5-category concept provenance tracker
├── LICENSE                                          # MIT License (Copyright 2026 Akshay Budarapu)
├── LINKEDIN_PROJECT_DESCRIPTIONS.md                 # Portfolio showcase copy for all 7 projects
├── Makefile                                         # Task runner (test, test-mysql-docker, test-mysql, check-privacy, check-links, lint)
├── PROJECT_INDEX.md                                 # Master file and navigation index
├── README.md                                        # Root portfolio overview, architecture summary, and quick start
├── SECURITY.md                                      # Non-production disclaimer, privacy policy, safe DB testing rules
├── SQLFLUFF_REVIEW_NOTES.md                         # Audit notes documenting remediation of 710 SQLFluff findings across 47 files
├── .github/
│   └── workflows/
│       └── ci.yml                                   # 2-job GitHub Actions CI (Category A static/lint + MySQL 8.0.44 live tests)
├── database-design/                                 # (4 files) Cross-project design documentation & consolidated DDL
│   ├── README.md
│   ├── data-dictionaries/
│   │   └── complete_data_dictionary.md              # 68-table data dictionary across original schemas
│   ├── er-diagrams/
│   │   └── er_diagrams_all_projects.md              # ER diagrams across all 7 projects
│   └── schemas/
│       └── consolidated_project_schemas.sql         # Consolidated SQL schema reference
├── datasets/                                        # (6 files) Publicly safe synthetic & sanitized CSV datasets
│   ├── dataset-documentation/
│   │   └── README.md
│   ├── sanitized/
│   │   └── public_benchmark_summaries.csv
│   └── synthetic/
│       ├── myntra_order_master_synthetic.csv
│       ├── myntra_pg_settlement_synthetic.csv
│       ├── myntra_returns_synthetic.csv
│       └── zero_cleandata_synthetic.csv
├── documentation/                                   # (9 files) Audit reports, setup guide, roadmap, style guide, glossary
│   ├── DATABASE_GLOSSARY.md
│   ├── DATASET_INVENTORY.md
│   ├── DATA_PRIVACY_REPORT.md
│   ├── MYSQL_LEARNING_ROADMAP.md
│   ├── MYSQL_SETUP_GUIDE.md
│   ├── PROJECT_AUDIT.md
│   ├── REPOSITORY_ENGINEERING_AUDIT.md
│   ├── SQL_STYLE_GUIDE.md
│   └── TESTING_REPORT.md
├── learning/                                        # (44 files) 22 progressive modules (each: README.md + examples.sql)
│   ├── 01-database-fundamentals/ ... 22-advanced-mysql/
├── learning-archive/                                # (65 files) Forensic provenance archive
│   ├── original-datasets/README.md
│   ├── original-sql-files/                          # README.md + 61 publicly safe mysqldump .sql files (a01–a06, zero, sys)
│   ├── original-workbooks/README.md
│   └── supplementary-material/README.md
├── projects/                                        # (56 files) 7 modular projects x 8 canonical files each
│   ├── 01-employee-salary-analysis/
│   ├── 02-restaurant-delivery-database/
│   ├── 03-ecommerce-order-management/
│   ├── 04-banking-transaction-database/
│   ├── 05-sales-data-analysis/
│   ├── 06-customer-data-cleaning/
│   └── 07-ecommerce-payment-reconciliation/
│       └── [each contains: README.md, schema.sql, sample_data.sql, indexes.sql,
│            views.sql, stored_procedures.sql, analysis.sql, tests/test_project.sql]
├── sql-interview-preparation/                       # (6 files) 4-tier interview Q&A + 15 practical SQL problems
│   ├── README.md
│   ├── beginner/README.md
│   ├── intermediate/README.md
│   ├── advanced/README.md
│   └── practical-problems/
│       ├── README.md
│       └── practical_solutions.sql
├── sql-queries/                                     # (41 files) README.md + 20 topic folders (each: README.md + qXX_XX_*.sql)
│   ├── README.md
│   └── 01-database-basics/ ... 20-advanced-sql/
└── tests/                                           # (4 files) Automated offline & live MySQL test infrastructure
    ├── README.md
    ├── run_mysql_tests.sh                           # Live MySQL 8.0.44 & disposable Docker integration runner
    ├── test_negative_constraints.sql                # 14 live MySQL negative constraint checks (N01–N14) via GET DIAGNOSTICS
    └── validate_repository.py                       # 6-gate offline validator (integrity, 10-rule privacy, DDL, links, SQLite)

```

#### Directory Roles & Relationships

| Directory | File Count | Role | Relationship to Other Directories |
| ----- | ----- | ----- | ----- |
| `(root)` | 16 | Configuration, Governance & Docs | Orchestrates `tests/` via `Makefile`; configures SQLFluff for `projects/` and `sql-queries/`; indexes all subdirectories |
| `.github/workflows/` | 1 | CI/CD | Executes `tests/validate_repository.py`, `sqlfluff`, and `tests/run_mysql_tests.sh` against a `mysql:8.0.44` service container |
| `projects/` | 56 | Core SQL Implementation & Tests | Primary executable portfolio; consumes synthetic data modeled from `datasets/` and `learning-archive/`; tested by `tests/` |
| `tests/` | 4 | Automated Testing & Validation | Audits all 252 files, validates all 43 project/negative SQL scripts, executes all 7 `projects/*/tests/test_project.sql` suites |
| `documentation/` | 9 | Engineering & Audit Docs | Records forensic provenance of `learning-archive/`, privacy exclusions in `datasets/`, audit fixes in `projects/`, and test evidence |
| `learning/` | 44 | Educational Curriculum | 22 standalone learning modules aligned with `documentation/MYSQL_LEARNING_ROADMAP.md` |
| `sql-queries/` | 41 | Reusable Query Patterns | 20 topic-grouped SQL scripts linted by SQLFluff alongside `projects/` |
| `database-design/` | 4 | Schema & ER Documentation | Aggregates 68-table data dictionary and ER diagrams spanning `projects/` and `learning-archive/` |
| `datasets/` | 6 | Data Assets | Provides sanitized benchmark CSV and 4 synthetic CSVs backing Projects 06 and 07 |
| `sql-interview-preparation/` | 6 | Interview Prep | Synthesizes concepts from `learning/` and `projects/` into Q&A and 15 practical solutions |
| `learning-archive/` | 65 | Provenance Archive | Preserves 61 safe original `mysqldump` files from which `projects/01`–`07` were engineered |

### 6. Repository Architecture Overview

The repository is organized into **eight interacting architectural layers**:

1. **Database Initialization & Schema Layer** (`projects/*/schema.sql`): Creates each isolated database (`proj01_employee_analysis` through `proj07_ecommerce_reconciliation`) with `utf8mb4_0900_ai_ci`, drops/recreates `InnoDB` tables in dependency-safe order, and enforces PKs, FKs, `UNIQUE`, `CHECK`, and schema-level validation triggers (Project 04).

2. **Seed-Data Layer** (`projects/*/sample_data.sql`, `datasets/synthetic/`): Populates deterministic baseline records (including intentional anomalies in raw staging tables for Projects 01–04, 06, and 07) so analytical queries and assertions produce repeatable results.

3. **Indexing, View & Procedural Logic Layer (`indexes.sql`, `views.sql`, `stored_procedures.sql`)**: Adds composite/covering B-Tree indexes, analytical/reconciliation views, `AFTER UPDATE` triggers, and transactional stored procedures.

4. **Analytical Query & Learning Layer** (`projects/*/analysis.sql`, `sql-queries/`, `learning/`, `sql-interview-preparation/`): Implements business intelligence queries, window functions, recursive CTEs, and educational reference modules.

5. **Testing Layer** (`projects/*/tests/test_project.sql`, `tests/test_negative_constraints.sql`): Encodes 84 deterministic functional/behavioral assertions (`P01_T01`–`P07_T10`) and 14 negative-constraint tests (`N01`–`N14`) verifying exact MySQL error codes (`3819`, `1452`, `1451`, `1062`).

6. **Validation & Linting Layer (`tests/validate_repository.py`, `.sqlfluff`, `Makefile`)**: Runs 6 offline gates (artifact integrity, 10-rule privacy/secret scan, static MySQL 8.0 DDL audit, 237 Markdown link checks, 84 SQLite relational assertions, 14 SQLite constraint checks) plus SQLFluff `3.0.7` linting.

7. **CI/CD Orchestration Layer (`.github/workflows/ci.yml`, `tests/run_mysql_tests.sh`)**: Automates Category A static/lint/SQLite gates first, then spins up a disposable `mysql:8.0.44` service container to execute Categories B & C end-to-end.

8. **Documentation & Provenance Layer (`documentation/`, `database-design/`, `learning-archive/`, root Markdown files)**: Documents audit trails, privacy tiers, ER diagrams, setup steps, and release readiness.

```mermaid
flowchart TB
    subgraph GOV["Documentation, Provenance & Config Layer"]
        DOCS["documentation/ (9 docs)<br/>database-design/ (4 files)<br/>learning-archive/ (61 safe dumps)"]
        CFG["Makefile | .sqlfluff | .editorconfig<br/>.env.example | .gitignore"]
    end

    subgraph IMPL["SQL Implementation Layer (7 Modular Projects)"]
        INIT["1. schema.sql<br/>CREATE DATABASE + InnoDB Tables + Constraints"]
        SEED["2. sample_data.sql<br/>Deterministic & Synthetic Seed Data"]
        IDX["3. indexes.sql<br/>Composite & Covering B-Tree Indexes"]
        VW["4. views.sql<br/>Analytical & Reconciliation Views"]
        SP["5. stored_procedures.sql<br/>Procedures, Triggers & Transactions"]
        ANL["6. analysis.sql<br/>BI Queries, CTEs & Window Functions"]
        INIT --> SEED --> IDX --> VW --> SP --> ANL
    end

    subgraph LEARN["Learning & Query Library Layer"]
        MOD["learning/ (22 Modules)"]
        QLIB["sql-queries/ (20 Categories)"]
        INTV["sql-interview-preparation/ (15 Problems)"]
    end

    subgraph TEST["Testing & Validation Layer"]
        PROJ_T["projects/*/tests/test_project.sql<br/>(84 Assertions: P01_T01–P07_T10)"]
        NEG_T["tests/test_negative_constraints.sql<br/>(14 Checks: N01–N14 via GET DIAGNOSTICS)"]
        VAL_PY["tests/validate_repository.py<br/>(6 Offline Gates + SQLite Engine)"]
        RUN_SH["tests/run_mysql_tests.sh<br/>(Live MySQL 8.0.44 / Docker Runner)"]
        FLUFF["SQLFluff 3.0.7<br/>(MySQL Dialect Linter)"]
    end

    subgraph CICD["CI/CD Layer (.github/workflows/ci.yml)"]
        JOB1["Job 1: category-a-static-privacy-and-sqlfluff<br/>Privacy + Links + 6 Gates + SQLFluff"]
        JOB2["Job 2: categories-b-and-c-live-mysql-8-0-44<br/>Service Container mysql:8.0.44"]
        JOB1 --> JOB2
    end

    CFG --> VAL_PY
    CFG --> FLUFF
    CFG --> RUN_SH
    ANL --> PROJ_T
    INIT --> NEG_T
    IMPL --> VAL_PY
    DOCS --> VAL_PY
    IMPL --> FLUFF
    QLIB --> FLUFF
    PROJ_T --> RUN_SH
    NEG_T --> RUN_SH
    JOB1 --> VAL_PY
    JOB1 --> FLUFF
    JOB2 --> RUN_SH

```

### 7. Repository Execution Lifecycle

From a clean environment to a fully validated state, the repository follows an 11-stage deterministic lifecycle:

 1. **Environment Preparation**: Clone repository; copy `.env.example` if overriding defaults (`MYSQL_HOST=127.0.0.1`, `MYSQL_PORT=3306`, `MYSQL_USER=root`, `MYSQL_PASSWORD=`); ensure Python 3.11+, Bash, GNU Make, and either Docker or MySQL Server 8.0.44+ (plus `sqlfluff==3.0.7` for linting) are available.

 2. **Offline Static, Privacy & Link Validation (Category A, Gates 1–4)**: Run `make test` (`PYTHONDONTWRITEBYTECODE=1 python3 -B tests/validate_repository.py`), which verifies clean workspace state (Gate 1), scans all 252 files against 10 privacy/secret rules (Gate 2), statically audits all 43 project/negative SQL scripts (Gate 3), and verifies all 237 relative Markdown links (Gate 4).

 3. **Offline SQLite Supplementary Validation (Category A, Gates 5–6)**: Inside the same `validate_repository.py` invocation, the script translates project schemas and queries into an in-memory SQLite 3 compatibility layer with Python stored-procedure and trigger shims, verifying all 84 relational assertions (`P01_T01`–`P07_T10`) and 14 negative-constraint rejections (`N01`–`N14`).

 4. **SQLFluff Static Linting**: Run `make lint` (`sqlfluff lint projects/ sql-queries/ --dialect mysql`, failing with exit code 1 if `sqlfluff` is absent; or `make lint-optional` for graceful fallback).

 5. **MySQL 8.0.44 Server Verification & Safety Guardrails**: Run `make test-mysql-docker` (`bash tests/run_mysql_tests.sh --docker-disposable`, spinning up an isolated `mysql:8.0.44` container on port `33306`) or `ALLOW_DISPOSABLE_MYSQL_TEST=1 make test-mysql`. In direct-server mode, `run_mysql_tests.sh` verifies connectivity via `mysqladmin ping` and queries `INFORMATION_SCHEMA.SCHEMATA` to abort if any `proj01_*`–`proj07_*` schema already exists (unless `ALLOW_OVERWRITE_TEST_SCHEMAS=1` is set).

 6. **Database Initialization & Schema Creation**: For each of the 7 projects in order (`01` through `07`), `run_mysql_tests.sh` executes `schema.sql`, creating `proj01_employee_analysis` through `proj07_ecommerce_reconciliation` and all `InnoDB` tables, keys, `CHECK` constraints, and Project 04's schema triggers.

 7. **Seed-Data Loading**: Executes each project's `sample_data.sql` to populate deterministic baseline and staging rows.

 8. **SQL Implementation Execution**: Sequentially executes `indexes.sql`, `views.sql`, `stored_procedures.sql`, and `analysis.sql` per project to validate DDL, view compilation, routine creation, and query execution under MySQL 8.0.44 strict SQL mode.

 9. **Live Functional & Negative Test Execution (Categories B & C)**: Executes each project's `tests/test_project.sql` (verifying 10 assertions each for Projects 01–03 and 05–07, and 24 assertions for Project 04 = **84 total `PASS` rows**), then executes `tests/test_negative_constraints.sql` (verifying **14/14** exact `MYSQL_ERRNO` matches via `GET DIAGNOSTICS CONDITION 1`).

10. **Cleanup & Teardown**: In `--docker-disposable` mode, the `EXIT` trap removes the disposable container automatically. In direct-server mode, the 7 created schemas are dropped on `EXIT` only when `ALLOW_DESTRUCTIVE_CLEANUP=1` is explicitly set.

11. **GitHub Actions CI & Final Reporting**: On every push or pull request to `main` or `master`, `.github/workflows/ci.yml` executes Job 1 (`category-a-static-privacy-and-sqlfluff`) followed by Job 2 (`categories-b-and-c-live-mysql-8-0-44`) against `mysql:8.0.44`, reporting pass/fail gate summaries directly in workflow logs.

```mermaid
flowchart TD
    S1["1. Environment Prep<br/>Python 3.11+, Bash, Make, Docker/MySQL 8.0.44, SQLFluff 3.0.7"]
    S2["2. Category A Static & Privacy Gates (1–4)<br/>python3 -B tests/validate_repository.py<br/>Integrity + 10 Privacy Rules + 43 SQL Scripts + 237 Links"]
    S3["3. Category A SQLite Supplementary Gates (5–6)<br/>84 Relational Assertions + 14 Negative Constraints"]
    S4["4. Static SQL Linting<br/>sqlfluff lint projects/ sql-queries/ --dialect mysql"]
    S5{"5. Live MySQL Mode<br/>tests/run_mysql_tests.sh"}
    S5A["--docker-disposable<br/>Start mysql:8.0.44 on :33306"]
    S5B["Direct Server Mode<br/>Require ALLOW_DISPOSABLE_MYSQL_TEST=1<br/>Check INFORMATION_SCHEMA.SCHEMATA"]
    S6["6–8. Per-Project Execution Loop (Projects 01–07)<br/>schema.sql -> sample_data.sql -> indexes.sql -><br/>views.sql -> stored_procedures.sql -> analysis.sql"]
    S7["9A. Category B Functional Tests<br/>projects/*/tests/test_project.sql (84 Assertions)"]
    S8["9B. Category C Negative Constraints<br/>tests/test_negative_constraints.sql (14 Checks, N01–N14)"]
    S9["10. Teardown & Cleanup<br/>Destroy Docker container or drop 7 schemas if ALLOW_DESTRUCTIVE_CLEANUP=1"]
    S10["11. GitHub Actions CI Reporting<br/>.github/workflows/ci.yml (Job 1 -> Job 2)"]

    S1 --> S2 --> S3 --> S4 --> S5
    S5 -->|Docker| S5A --> S6
    S5 -->|Direct| S5B --> S6
    S6 --> S7 --> S8 --> S9 --> S10

```

## PART III — INDIVIDUAL PROJECT TECHNICAL DOCUMENTATION

### 8. Complete Project Inventory

The repository contains **7 modular MySQL 8.0 projects** under [projects/](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/tree/main/projects). Every project strictly adheres to an 8-file canonical layout (`README.md`, `schema.sql`, `sample_data.sql`, `indexes.sql`, `views.sql`, `stored_procedures.sql`, `analysis.sql`, `tests/test_project.sql`).

| \# | Project Name | Directory | Business / Domain Scenario | Main Objective | Database Name | Key SQL Concepts | Testing Approach |
| ----- | ----- | ----- | ----- | ----- | ----- | ----- | ----- |
| **01** | Employee Management, Hierarchy & Salary Analysis | [projects/01-employee-salary-analysis](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/tree/main/projects/01-employee-salary-analysis) | Corporate HR compensation, org hierarchy & public salary benchmarking | Compensation rollups, tied-salary ranking, recursive org chart, merit-raise audit trail | `proj01_employee_analysis` | `WITH RECURSIVE`, `ROW_NUMBER`/`RANK`/`DENSE_RANK`, `LEFT JOIN` anti-join, `AFTER UPDATE` audit trigger, transactional merit-raise procedure | `P01_T01`–`P01_T10` (10 assertions) + `N01`, `N02` |
| **02** | Restaurant and Food Delivery Database | [projects/02-restaurant-delivery-database](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/tree/main/projects/02-restaurant-delivery-database) | Multi-city food delivery platform with customers, restaurants, menus & fleet | Reconcile missing order headers without fan-out, referral attribution, fleet audit | `proj02_restaurant_delivery` | 6-table 3NF schema, self-FK referral network, CTE pre-aggregation in view, `COALESCE`, `GROUP_CONCAT`, transactional backfill procedure | `P02_T01`–`P02_T10` (10 assertions) + `N03`, `N04` |
| **03** | E-Commerce Order & Fulfillment Management | [projects/03-ecommerce-order-management](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/tree/main/projects/03-ecommerce-order-management) | Multi-platform (Zomato/Swiggy) order management & delivery lifecycle | Hybrid catalog + immutable price snapshots, delivery-to-order sync, NULL-safe anti-joins | `proj03_ecommerce_orders` | `ON DELETE RESTRICT` vs `CASCADE` vs `SET NULL`, `AFTER UPDATE` sync trigger, `NOT EXISTS` vs `NOT IN`, staging conflict audit | `P03_T01`–`P03_T10` (10 assertions) + `N05`, `N06` |
| **04** | Banking Ledger, Transfer Integrity & KYC Compliance | [projects/04-banking-transaction-database](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/tree/main/projects/04-banking-transaction-database) | Retail banking KYC profiles, accounts, merchant debits & P2P transfers | Concurrency-safe transfers, double-entry ledger, orphan merchant & KYC risk audits | `proj04_banking_ledger` | `SELECT ... FOR UPDATE`, `LEAST`/`GREATEST` lock ordering, `NOT FOUND` & `SQLEXCEPTION` handlers, `BEFORE` triggers, failure-injection rollback test | `P04_T01`–`P04_T24` (24 assertions) + `N07`, `N08` + Category D manual |
| **05** | Retail & Regional Sales Unit-Economics Analysis | [projects/05-sales-data-analysis](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/tree/main/projects/05-sales-data-analysis) | Multi-channel retail sales, store loyalty discounts & rep incentives | Unit-economics margin modeling, running totals/moving averages, NULL-safe discounts | `proj05_sales_analytics` | `CHECK (Unit_Price >= Unit_Cost)`, `NULLIF`, window frame `ROWS BETWEEN`, `COALESCE`, bulk promotion procedure | `P05_T01`–`P05_T10` (10 assertions) + `N09`, `N10` |
| **06** | Non-Destructive SQL Data Cleaning & Bank Churn Study | [projects/06-customer-data-cleaning](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/tree/main/projects/06-customer-data-cleaning) | Dirty HR/user exports, synthetic address records & bank customer churn | Non-destructive deduplication, typo/phone/cycle repair, geographic churn KPIs | `proj06_data_cleaning_churn` | Raw vs. cleaned table pairs, `ROW_NUMBER()` dedup, `UNIQUE` business key, `REPLACE`, `CASE`, transactional rebuild procedure | `P06_T01`–`P06_T10` (10 assertions) + `N11`, `N12` |
| **07** | E-Commerce Order, Returns & Payment Reconciliation | [projects/07-ecommerce-payment-reconciliation](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/tree/main/projects/07-ecommerce-payment-reconciliation) | Apparel marketplace Order-to-Cash (orders, returns/RTO, PG settlements, PDN/PCN) | End-to-end PG cash reconciliation, duplicate/unsettled alerts, SLA & MoM analytics | `proj07_ecommerce_reconciliation` | 4-table reconciliation warehouse, conditional `SUM(CASE ...)`, `LAG()` MoM growth, `DATEDIFF` SLA, overdue SLA procedure | `P07_T01`–`P07_T10` (10 assertions) + `N13`, `N14` |

### 9. Detailed Project-by-Project Analysis

#### Project 01: Employee Management, Organizational Hierarchy & Salary Analysis

##### A. Project Overview

* **Project Name**: Employee Management, Organizational Hierarchy & Salary Analysis ([projects/01-employee-salary-analysis/](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/tree/main/projects/01-employee-salary-analysis))

* **Business Scenario**: An HR analytics and compensation platform tracking departmental payroll, multi-level manager-subordinate reporting chains, public-sector salary benchmarks, and automated salary-change auditing.

* **Problem Addressed**: Demonstrates how to preserve unmapped departmental records during reporting (`dept_id = 40`), compare ranking behavior on tied salaries, traverse arbitrary management depth without hardcoded self-joins, detect empty departments, and atomically apply and audit departmental merit increases.

* **Intended Learning Outcome**: Mastering window ranking semantics, recursive CTEs, anti-joins, `AFTER UPDATE` audit triggers, and guarded transactional procedures.

* **Database Name**: `proj01_employee_analysis`

* **MySQL Compatibility**: MySQL `8.0.44+`, `InnoDB`, `utf8mb4` / `utf8mb4_0900_ai_ci`.

##### B. Functional Requirements

1. Store departmental compensation records while permitting detection of employees assigned to unmapped department IDs (`dept_id = 40`).

2. Enforce strict positive salary validation and referential integrity on the organizational hierarchy (`emp_hierarchy` -> `dept_hierarchy` and self-referencing `manager_id`).

3. Compute departmental compensation aggregates, tied-salary rankings (`ROW_NUMBER`, `RANK`, `DENSE_RANK`), and variance from department average.

4. Traverse multi-level reporting hierarchies via `WITH RECURSIVE` and identify departments with zero assigned staff.

5. Automatically record salary mutations into `salary_audit_log` via trigger and apply validated percentage merit increases atomically.

##### C. Database Architecture

| Table | Primary Key | Foreign Keys (Referential Actions) | Unique Constraints | Check Constraints | Indexes (`indexes.sql`) |
| ----- | ----- | ----- | ----- | ----- | ----- |
| `departments` | `(dept_id)` | None | `uq_departments_name (dept_name)` | None | PK only |
| `employees` | `(emp_id)` | None *(intentional: allows auditing unmapped `dept_id = 40`)* | None | `chk_employees_salary_pos (salary > 0)` | `idx_employees_dept_salary (dept_id, salary DESC, emp_name)` |
| `dept_hierarchy` | `(dept_id)` | None | `uq_dept_hierarchy_name (dept_name)` | None | PK only |
| `emp_hierarchy` | `(emp_id)` | `fk_emp_hierarchy_dept (dept_id)` -> `dept_hierarchy(dept_id)` `ON UPDATE CASCADE`; `fk_emp_hierarchy_manager (manager_id)` -> `emp_hierarchy(emp_id)` `ON DELETE SET NULL ON UPDATE CASCADE` | `uq_emp_hierarchy_email (email)` | `chk_emp_hierarchy_salary (salary > 0)` | `idx_emp_hierarchy_manager (manager_id, emp_id)` |
| `public_salary_benchmark` | `(benchmark_id)` `AUTO_INCREMENT` | None | None | `chk_benchmark_base_salary (>= 0)`, `chk_benchmark_overtime (>= 0)`, `chk_benchmark_longevity (>= 0)` | `idx_benchmark_dept_salary (department_code, base_salary)` |
| `salary_audit_log` | `(audit_id)` `AUTO_INCREMENT` | None | None | None | PK only |

##### D. Entity Relationship Model

```mermaid
erDiagram
    departments {
        INT dept_id PK
        VARCHAR dept_name UK
    }
    employees {
        INT emp_id PK
        VARCHAR emp_name
        INT dept_id
        DECIMAL salary
        DATE hire_date
    }
    salary_audit_log {
        INT audit_id PK
        INT emp_id
        DECIMAL old_salary
        DECIMAL new_salary
        TIMESTAMP changed_at
    }
    dept_hierarchy {
        INT dept_id PK
        VARCHAR dept_name UK
    }
    emp_hierarchy {
        INT emp_id PK
        VARCHAR emp_name
        DECIMAL salary
        INT dept_id FK
        INT manager_id FK
        VARCHAR email UK
    }
    public_salary_benchmark {
        INT benchmark_id PK
        VARCHAR department_code
        VARCHAR department_name
        VARCHAR division
        CHAR gender
        DECIMAL base_salary
        DECIMAL overtime_pay
        DECIMAL longevity_pay
        VARCHAR grade
    }
    dept_hierarchy ||--o{ emp_hierarchy : "assigns (ON UPDATE CASCADE)"
    emp_hierarchy |o--o{ emp_hierarchy : "manages (ON DELETE SET NULL)"
    employees ||..o{ salary_audit_log : "trigger logs changes"

```

##### E. Table-by-Table Explanation

* **`departments` & `employees`**: Represent the payroll slice (3 departments: `10` IT, `20` HR, `30` Finance; 12 employees `101`–`112` totaling ₹740,000.00). `employees.dept_id` is intentionally unlinked by FK so `111` (Arjun) and `112` (Meera) with `dept_id = 40` demonstrate `LEFT JOIN` preservation of unmapped master-data codes.

* **`dept_hierarchy` & `emp_hierarchy`**: Represent the normalized organizational tree (5 departments including empty `5` Operations; 10 employees `101`–`110` across 4 reporting levels with roots `101` Rahul and `105` Vikas having `manager_id = NULL`). Self-referencing `ON DELETE SET NULL` prevents cascading deletion of subordinates if a manager row is removed.

* **`public_salary_benchmark`**: Stores 6 public-sector benchmark rows (`ABS`, `POL`, `FRS`) using `DECIMAL(12, 2)` for base, overtime, and longevity pay with non-negative `CHECK` constraints.

* **`salary_audit_log`**: Append-only audit table populated automatically by `trg_employees_salary_audit` whenever `employees.salary` changes.

##### F. SQL Implementation

* **Views (`views.sql`)**:

  * `vw_department_compensation_summary`: `LEFT JOIN` of `employees` and `departments` with `COALESCE`, `COUNT`, `ROUND`, `MIN`, `AVG`, `MAX`, `SUM`, `GROUP BY`.

  * `vw_employee_salary_rankings`: Computes `ROW_NUMBER()`, `RANK()`, `DENSE_RANK()`, and `ROUND(AVG(salary) OVER (PARTITION BY e.dept_id))` plus variance from department average.

* **Triggers & Stored Procedures (`stored_procedures.sql`)**:

  * `trg_employees_salary_audit` (`AFTER UPDATE ON employees FOR EACH ROW`): Logs `(NEW.emp_id, OLD.salary, NEW.salary)` into `salary_audit_log` when `OLD.salary <> NEW.salary`.

  * `sp_apply_department_merit_increase(IN p_dept_id INT, IN p_pct_increase DECIMAL(5, 2))`: Guards against `p_pct_increase <= 0 OR p_pct_increase > 50.00` via `SIGNAL SQLSTATE '45000'`, then updates `employees.salary` inside `START TRANSACTION` / `COMMIT`.

* **Analysis (`analysis.sql`)**: 6 analytical sections covering unmapped department preservation, tied-salary ranking comparisons, second-highest distinct salary (`DENSE_RANK = 2` -> `70000.00`), above-average earners, recursive org chart (`WITH RECURSIVE cte_org_chart`), and empty department anti-join (`dept_id = 5`).

##### G. Business Logic

When HR runs `CALL sp_apply_department_merit_increase(20, 10.00)`, every employee in HR (`dept_id = 20`) receives a 10% raise inside a single transaction (raising department payroll to `198000.00`), and `trg_employees_salary_audit` automatically fires per updated row to write immutable before/after audit records to `salary_audit_log`.

##### H. Data Flow

`schema.sql` initializes all 6 tables -> `sample_data.sql` seeds 3 departments, 12 employees, 5 hierarchy departments, 10 hierarchy employees, and 6 benchmarks -> `indexes.sql` adds 3 composite indexes -> `views.sql` and `stored_procedures.sql` expose analytical views and operational routines -> `analysis.sql` and `tests/test_project.sql` query and verify outputs.

##### I. Testing and Verification

* **Functional Suite (`projects/01-employee-salary-analysis/tests/test_project.sql`)**: 10 assertions:

  * `P01_T01` (12 baseline rows), `P01_T02` (`740000.00` payroll), `P01_T03` (`70000.00` 2nd distinct salary), `P01_T04` (2 employees in unmapped `dept_id = 40`), `P01_T05` (0 orphan managers), `P01_T06` (4 recursive org levels), `P01_T07` (6 employees above dept average), `P01_T08` (`dept_id = 5` Operations empty), `P01_T09` (behavioral trigger test: `50000.00->55000.00`), `P01_T10` (behavioral procedure test: Dept 20 10% raise -> `198000.00`).

* **Negative Constraint Suite (`tests/test_negative_constraints.sql`)**:

  * `N01_NEG_SALARY_CHECK`: Rejects negative salary on `employees` via `chk_employees_salary_pos` (`MYSQL_ERRNO = 3819`).

  * `N02_INVALID_MANAGER_FK`: Rejects non-existent `manager_id` on `emp_hierarchy` via `fk_emp_hierarchy_manager` (`MYSQL_ERRNO = 1452`).

##### J. Important Engineering Decisions

* **Dual Table Pairs (`employees`/`departments` vs. `emp_hierarchy`/`dept_hierarchy`)**: Separates an intentionally unlinked legacy payroll slice (demonstrating `LEFT JOIN` recovery of unmapped `dept_id = 40`) from a strictly FK-enforced hierarchy.

* **Descending Index Key (`idx_employees_dept_salary`)**: Uses `(dept_id, salary DESC, emp_name)` to align with MySQL 8.0 native descending index scans for departmental top-earner queries.

##### K. Limitations

* `sp_apply_department_merit_increase` does not declare an explicit `EXIT HANDLER FOR SQLEXCEPTION` (unlike Projects 03, 04, and 06) and does not validate that `p_dept_id` matches at least one row.

* `salary_audit_log` lacks an `emp_id` foreign key and does not capture `changed_by` user metadata or reason codes.

* Educational sample size (12 payroll rows, 10 hierarchy rows).

##### L. Skills Demonstrated

Window ranking (`ROW_NUMBER`, `RANK`, `DENSE_RANK`), `WITH RECURSIVE` hierarchy traversal, anti-joins, `AFTER UPDATE` audit triggers, `SIGNAL SQLSTATE '45000'`, and transactional bulk updates.

#### Project 02: Restaurant and Food Delivery Database

##### A. Project Overview

* **Project Name**: Restaurant and Food Delivery Database ([projects/02-restaurant-delivery-database/](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/tree/main/projects/02-restaurant-delivery-database))

* **Business Scenario**: A multi-city food delivery marketplace (Ahmedabad, Surat, Mumbai, Delhi, Pune, Jaipur) tracking customers with peer referrals, restaurants, menus, delivery partners, orders, and line items.

* **Problem Addressed**: Remediates missing foreign keys from the raw archive (`a02_*`), prevents 2x header revenue fan-out when joining `orders` to multi-item `order_items`, imputes missing `orders.total_amount` headers from line items, and audits unassigned delivery partners.

* **Intended Learning Outcome**: Multi-table 3NF relational modeling, fan-out-safe CTE pre-aggregation, self-join referral attribution, and transactional backfill procedures.

* **Database Name**: `proj02_restaurant_delivery`

* **MySQL Compatibility**: MySQL `8.0.44+`, `InnoDB`, `utf8mb4` / `utf8mb4_0900_ai_ci`.

##### B. Functional Requirements

1. Enforce referential integrity across 6 core delivery entities (`customers`, `restaurants`, `menu_items`, `delivery_partners`, `orders`, `order_items`).

2. Enforce rating bounds (`0.0` to `5.0`) and positive prices/quantities via `CHECK` constraints.

3. Reconcile orders with `NULL` header totals (`7` of `20` orders) against aggregated `order_items` without duplicating order headers.

4. Attribute referred customer revenue across the `customers.referral_id` network and audit unassigned delivery fleet orders.

##### C. Database Architecture

| Table | Primary Key | Foreign Keys (Referential Actions) | Check Constraints | Indexes (`indexes.sql`) |
| ----- | ----- | ----- | ----- | ----- |
| `customers` | `(customer_id)` | `fk_customers_referral (referral_id)` -> `customers(customer_id)` `ON DELETE SET NULL ON UPDATE CASCADE` | None | PK only |
| `restaurants` | `(restaurant_id)` | None | `chk_restaurants_rating (rating IS NULL OR (rating >= 0.0 AND rating <= 5.0))` | `idx_restaurants_city_cuisine (city, cuisine, rating)` |
| `menu_items` | `(item_id)` | `fk_menu_items_restaurant (restaurant_id)` -> `restaurants(restaurant_id)` `ON DELETE CASCADE ON UPDATE CASCADE` | `chk_menu_items_price (price > 0)` | PK only |
| `delivery_partners` | `(partner_id)` | None | `chk_partners_rating (rating IS NULL OR (rating >= 0.0 AND rating <= 5.0))` | PK only |
| `orders` | `(order_id)` | `fk_orders_customer` (`RESTRICT`/`CASCADE`), `fk_orders_restaurant` (`RESTRICT`/`CASCADE`), `fk_orders_delivery_partner` (`SET NULL`/`CASCADE`) | `chk_orders_total_nonneg (total_amount IS NULL OR total_amount >= 0)` | `idx_orders_date_restaurant (order_date, restaurant_id, total_amount)` |
| `order_items` | `(order_item_id)` | `fk_order_items_order` (`CASCADE`/`CASCADE`), `fk_order_items_menu_item` (`RESTRICT`/`CASCADE`) | `chk_order_items_qty (quantity > 0)`, `chk_order_items_price (price >= 0)` | `idx_order_items_covering (order_id, quantity, price, discount)` |

##### D. Entity Relationship Model

```mermaid
erDiagram
    customers {
        INT customer_id PK
        VARCHAR name
        VARCHAR city
        VARCHAR phone
        DATE signup_date
        INT referral_id FK
    }
    restaurants {
        INT restaurant_id PK
        VARCHAR name
        VARCHAR city
        DECIMAL rating
        VARCHAR cuisine
        DATE opening_date
    }
    menu_items {
        INT item_id PK
        INT restaurant_id FK
        VARCHAR item_name
        DECIMAL price
        VARCHAR category
        VARCHAR availability
    }
    delivery_partners {
        INT partner_id PK
        VARCHAR name
        VARCHAR city
        DECIMAL rating
        DATE joining_date
        VARCHAR vehicle_type
    }
    orders {
        INT order_id PK
        INT customer_id FK
        INT restaurant_id FK
        DATE order_date
        DECIMAL total_amount
        INT delivery_partner_id FK
    }
    order_items {
        INT order_item_id PK
        INT order_id FK
        INT item_id FK
        INT quantity
        DECIMAL price
        DECIMAL discount
    }
    customers |o--o{ customers : "refers"
    customers ||--o{ orders : "places"
    restaurants ||--o{ menu_items : "offers"
    restaurants ||--o{ orders : "fulfills"
    delivery_partners |o--o{ orders : "delivers"
    orders ||--o{ order_items : "contains"
    menu_items ||--o{ order_items : "ordered as"

```

##### E. Table-by-Table Explanation

All 6 tables contain exactly **20 rows** each (`120` rows total):

* **`customers` (`1`–`20`)**: Includes 11 referred customers (`referral_id IS NOT NULL`) and realistic `NULL` phones/signup dates.

* **`restaurants` (`101`–`120`)** & **`menu_items` (`1`–`20`)**: Model restaurant catalogs with `ON DELETE CASCADE` on menu items if a restaurant is removed, while `order_items -> menu_items` uses `ON DELETE RESTRICT` to protect historical order lines.

* **`delivery_partners` (`201`–`220`)**: Fleet split across `Bike` (handling 8 orders) and `Scooter` (handling 6 orders), leaving 6 orders unassigned (`delivery_partner_id IS NULL`).

* **`orders` (`1001`–`1020`)** & **`order_items` (`1`–`20`)**: 7 orders have `NULL` header `total_amount` (6 recoverable from `order_items`, while order `1020` has neither header nor line items). Order `1001` has multiple line items, serving as the fan-out regression test case.

##### F. SQL Implementation

* **Views (`views.sql`)**: `vw_reconciled_orders` uses a pre-aggregated CTE (`cte_line_totals`) on `order_items` before `LEFT JOIN`ing to `orders`, computing `billing_audit_status` (`IMPUTED_FROM_ITEMS`, `MISSING_HEADER_AND_ITEMS`, `EXACT_MATCH`, `HEADER_LINE_VARIANCE`).

* **Stored Procedures (`stored_procedures.sql`)**: `sp_backfill_missing_order_totals()` runs a transactional `UPDATE orders ... INNER JOIN (SELECT order_id, SUM((quantity * price) - COALESCE(discount, 0.00)) ...) ... WHERE o.total_amount IS NULL`.

* **Analysis (`analysis.sql`)**: 4 sections — Order Header vs. Line-Item Audit, Cuisine & City Revenue Leaderboard, Customer Referral Network (`GROUP_CONCAT`), and Unassigned Delivery Partner & Fleet Vehicle Split.

##### G. Business Logic

Baseline recorded header revenue across the 13 non-null orders is `5650.00`. `vw_reconciled_orders` recovers `2500.00` from `order_items` across 6 orders (raising reconciled revenue to `8150.00`) without double-counting multi-item order `1001` (`500.00` header vs. `750.00` line items). Calling `sp_backfill_missing_order_totals()` persists those 6 imputed totals directly onto `orders`.

##### H. Data Flow

`schema.sql` -> `sample_data.sql` (120 rows) -> `indexes.sql` (3 indexes including covering index `idx_order_items_covering`) -> `views.sql` (`vw_reconciled_orders`) -> `stored_procedures.sql` (`sp_backfill_missing_order_totals`) -> `analysis.sql` & `tests/test_project.sql`.

##### I. Testing and Verification

* **Functional Suite (`projects/02-restaurant-delivery-database/tests/test_project.sql`)**: 10 assertions:

  * `P02_T01` (120 total rows), `P02_T02` (7 NULL header totals), `P02_T03` (6 unassigned delivery partners), `P02_T04` (0 orphan FKs), `P02_T05` (`5650.00` pre-imputation sum), `P02_T06` (`8150.00` reconciled revenue), `P02_T07` (`500.00|750.00` no fan-out on order `1001`), `P02_T08` (11 referred customers), `P02_T09` (8 Bike orders), `P02_T10` (behavioral `sp_backfill_missing_order_totals` -> `8150.00`).

* **Negative Constraint Suite**:

  * `N03_INVALID_RATING_CHECK`: Rejects `rating > 5.0` on `restaurants` (`MYSQL_ERRNO = 3819`).

  * `N04_ORPHAN_ORDER_CUST_FK`: Rejects order with non-existent `customer_id` (`MYSQL_ERRNO = 1452`).

##### J. Important Engineering Decisions

* **Pre-Aggregating `order_items` inside a View CTE**: Eliminates row multiplication before joining `orders` to `customers`, `restaurants`, and `delivery_partners`.

* **Covering Index `idx_order_items_covering (order_id, quantity, price, discount)`**: Allows MySQL to satisfy the line-total aggregation directly from the secondary index without table lookups.

##### K. Limitations

* `menu_items.availability` is modeled as `VARCHAR(10)` (`'Yes'`/`'No'`/`NULL`) rather than `TINYINT(1)` to preserve compatibility with source dump semantics.

* `sp_backfill_missing_order_totals()` lacks an explicit `SQLEXCEPTION` rollback handler and updates all NULL orders globally rather than accepting a date-range filter.

##### L. Skills Demonstrated

6-table 3NF design, self-referencing FKs, fan-out prevention via CTEs, `COALESCE` NULL-safe billing reconciliation, covering indexes, and transactional backfill updates.

#### Project 03: E-Commerce Order & Fulfillment Management

##### A. Project Overview

* **Project Name**: E-Commerce Order Management, Historical Price Snapshots & Cascading Delivery Lifecycle ([projects/03-ecommerce-order-management/](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/tree/main/projects/03-ecommerce-order-management))

* **Business Scenario**: A multi-platform food/e-commerce fulfillment backend (Zomato & Swiggy) managing a master product catalog, historical checkout prices, cascading delivery assignments, and legacy staging reconciliation (`a03_*`, `a06_*`).

* **Problem Addressed**: Demonstrates how to prevent catalog price edits from mutating past order revenue (hybrid FK + price snapshot), block deletion of ordered products (`ON DELETE RESTRICT`), synchronize `deliveries.delivery_status` back to `orders.status`, and safely query inactive customers despite `NULL` foreign keys (`NOT EXISTS` vs. `NOT IN`).

* **Intended Learning Outcome**: Hybrid master/snapshot modeling, referential action selection (`RESTRICT` vs. `CASCADE` vs. `SET NULL`), `AFTER UPDATE` synchronization triggers, and `NULL`-safe anti-joins.

* **Database Name**: `proj03_ecommerce_orders`

* **MySQL Compatibility**: MySQL `8.0.44+`, `InnoDB`, `utf8mb4` / `utf8mb4_0900_ai_ci`.

##### B. Functional Requirements

1. Maintain normalized `customers`, `products`, `delivery_partners`, `orders`, `order_items`, and `deliveries` tables.

2. Preserve immutable checkout pricing in `order_items.price` even when `products.unit_price` is updated.

3. Automatically synchronize `orders.status` whenever `deliveries.delivery_status` changes.

4. Audit legacy `a03_*` staging tables for inactive customers and guest/orphan orders, and `a06_*` staging tables for order-vs-delivery status conflicts.

##### C. Database Architecture

| Table | Primary Key | Foreign Keys (Referential Actions) | Unique / Check Constraints | Indexes (`indexes.sql`) |
| ----- | ----- | ----- | ----- | ----- |
| `customers` | `(customer_id)` `AUTO_INCREMENT` | None | None | PK only |
| `products` | `(product_id)` `AUTO_INCREMENT` | None | `uq_products_name (product_name)`; `chk_products_price_pos (unit_price > 0)` | PK only |
| `delivery_partners` | `(partner_id)` `AUTO_INCREMENT` | None | `chk_dp_rating (rating IS NULL OR (rating >= 0.0 AND rating <= 5.0))` | PK only |
| `orders` | `(order_id)` | `fk_orders_customer` (`ON DELETE CASCADE ON UPDATE CASCADE`) | None | `idx_orders_platform_status (platform, status, order_date)` |
| `order_items` | `(item_id)` | `fk_order_items_order` (`CASCADE`/`CASCADE`); `fk_order_items_product` (`RESTRICT`/`CASCADE`) | `chk_oi_qty_pos (quantity > 0)`; `chk_oi_price_pos (price > 0)` | `idx_order_items_product_price (product_id, quantity, price)` |
| `deliveries` | `(delivery_id)` | `fk_deliveries_order` (`CASCADE`/`CASCADE`); `fk_deliveries_partner` (`SET NULL`/`CASCADE`) | None | PK only |
| `a03_customers_staging`, `a03_orders_staging`, `a06_orders_staging`, `a06_deliveries_staging` | Single-column PKs on respective IDs | None *(intentional raw staging tables)* | None | `idx_a03_orders_customer (customer_id)` |

##### D. Entity Relationship Model

```mermaid
erDiagram
    customers {
        INT customer_id PK
        VARCHAR name
        VARCHAR phone
        VARCHAR city
    }
    products {
        INT product_id PK
        VARCHAR product_name UK
        DECIMAL unit_price
        TINYINT is_active
    }
    delivery_partners {
        INT partner_id PK
        VARCHAR name
        DECIMAL rating
    }
    orders {
        INT order_id PK
        INT customer_id FK
        VARCHAR platform
        DATE order_date
        VARCHAR status
    }
    order_items {
        INT item_id PK
        INT order_id FK
        INT product_id FK
        VARCHAR product_name
        DECIMAL price
        INT quantity
    }
    deliveries {
        INT delivery_id PK
        INT order_id FK
        INT partner_id FK
        VARCHAR delivery_status
    }
    customers ||--o{ orders : "places (CASCADE)"
    orders ||--o{ order_items : "contains (CASCADE)"
    products ||--o{ order_items : "catalog ref (RESTRICT)"
    orders ||--o{ deliveries : "dispatched via (CASCADE)"
    delivery_partners |o--o{ deliveries : "assigned (SET NULL)"

```

##### E. Table-by-Table Explanation

* **Core Operational Tables**: 14 `customers`, 5 `products` (`Pizza` ₹250, `Burger` ₹150, `Pasta` ₹200, `Sandwich` ₹120, `Fries` ₹100 — un-ordered), 15 `delivery_partners`, 13 `orders` (`101`–`114`, skipping `105`), 13 `order_items`, and 13 `deliveries`.

* **Legacy Audit Staging Tables**: `a03_customers_staging` (8 rows) & `a03_orders_staging` (8 rows including 2 `NULL` `customer_id` guest orders totaling `6000.00`), plus `a06_orders_staging` (16 rows) & `a06_deliveries_staging` (16 rows containing 3 status conflicts, including order `110` marked Cancelled yet Delivered).

##### F. SQL Implementation

* **Views (`views.sql`)**: `vw_platform_fulfillment_summary`, `vw_product_catalog_vs_snapshot`, and `vw_order_delivery_status_conflicts` (classifying `CRITICAL: CANCELLED_ORDER_DELIVERED`).

* **Triggers & Stored Procedures (`stored_procedures.sql`)**:

  * `trg_deliveries_sync_order_status` (`AFTER UPDATE ON deliveries FOR EACH ROW`): Propagates `NEW.delivery_status` to `orders.status` when changed.

  * `sp_update_catalog_product_price(IN p_product_id INT, IN p_new_unit_price DECIMAL(10, 2))`: Includes `DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;`, validates `p_new_unit_price > 0`, and updates `products.unit_price` inside a transaction.

* **Analysis (`analysis.sql`)**: 5 sections covering Swiggy vs. Zomato revenue, catalog vs. snapshot variance, `NOT EXISTS` inactive customer audit (avoiding the `NOT IN` + `NULL` trap), orphan guest orders, and `a06` status desynchronization.

##### G. Business Logic

When Pizza (`product_id = 1`, 5 orders / 8 units at ₹250.00 = ₹2,000.00) is updated to ₹280.00 via `sp_update_catalog_product_price(1, 280.00)`, `vw_product_catalog_vs_snapshot` confirms historical snapshot revenue remains `2000.00` while current-catalog valuation becomes `2240.00` (`+240.00` drift). Updating `delivery_id = 2` to `'Delivered'` triggers `trg_deliveries_sync_order_status` to update `orders.status` for `order_id = 102` automatically.

##### H. Data Flow

`schema.sql` -> `sample_data.sql` -> `indexes.sql` -> `views.sql` -> `stored_procedures.sql` -> `analysis.sql` & `tests/test_project.sql` (behavioral tests `P03_T05` and `P03_T06` restore baseline values after asserting).

##### I. Testing and Verification

* **Functional Suite (`projects/03-ecommerce-order-management/tests/test_project.sql`)**: 10 assertions (`P03_T01`–`P03_T10`), verifying delivered revenue (`2790.00`), 0 orphan `product_id`s, Pizza totals (`5|8|2000.00`), un-ordered Fries (`0`), catalog price drift (`2000.00|2240.00|240.00`), delivery sync trigger (`Delivered`), `NOT EXISTS` finding 3 inactive customers, 2 orphan `a03` orders (`2|6000.00`), 3 `a06` conflicts, and order `110` (`CRITICAL: CANCELLED_ORDER_DELIVERED`).

* **Negative Constraint Suite**:

  * `N05_ORPHAN_PRODUCT_FK`: Rejects invalid `product_id` in `order_items` (`MYSQL_ERRNO = 1452`).

  * `N06_RESTRICT_PRODUCT_DELETE`: Blocks deleting ordered product Pizza from `products` via `ON DELETE RESTRICT` (`MYSQL_ERRNO = 1451`).

##### J. Important Engineering Decisions

* **`ON DELETE RESTRICT` on `order_items.product_id` paired with `products.is_active`**: Prevents hard-deleting referenced catalog items while enabling soft retirement.

* **Separate Staging Tables** (`a03_*`, `a06_*`): Isolates intentionally messy legacy data so operational tables maintain strict relational integrity.

##### K. Limitations

* `orders.status` and `deliveries.delivery_status` lack `CHECK` constraints enumerating valid status states.

* `orders.customer_id` uses `ON DELETE CASCADE`, which in a real production e-commerce system would typically be `ON DELETE RESTRICT` to preserve financial/tax records.

##### L. Skills Demonstrated

Hybrid FK + snapshot pricing, referential action design, `AFTER UPDATE` state synchronization triggers, `SQLEXCEPTION` rollback handlers, and `NOT EXISTS` NULL-safe anti-joins.

#### Project 04: Banking Ledger, Transactional Safety & KYC Compliance Audit

##### A. Project Overview

* **Project Name**: Banking Ledger, Transactional Safety & KYC Compliance Audit ([projects/04-banking-transaction-database/](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/tree/main/projects/04-banking-transaction-database))

* **Business Scenario**: An educational retail banking ledger modeling customer KYC profiles, Savings/Current accounts, merchant debits, and atomic account-to-account transfers with double-entry ledger recording.

* **Problem Addressed**: Remediates orphan `merchant_id = 204` records from raw payment logs (`transactions_raw_staging`), exposes Pending-KYC accounts that executed ₹10,500.00 in historical debits, and demonstrates deadlock-safe, idempotent, rollback-verified stored procedures.

* **Important Non-Production Disclaimer**: As documented in [SECURITY.md](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/blob/main/SECURITY.md), `proj04_banking_ledger` is an educational database engineering demonstration and **not** production financial software.

* **Database Name**: `proj04_banking_ledger`

* **MySQL Compatibility**: MySQL `8.0.44+`, `InnoDB`, `utf8mb4` / `utf8mb4_0900_ai_ci`.

##### B. Functional Requirements

1. Enforce customer KYC states (`Verified`, `Pending`, `Rejected`), account types (`Savings`, `Current`), non-negative account balances, and strict `ON DELETE RESTRICT` referential integrity across customers, accounts, merchants, transactions, transfers, and ledger entries.

2. Preserve raw staging tables (`merchants_raw_staging`, `transactions_raw_staging`) to audit orphan `merchant_id = 204` transactions (`304` and `310`, totaling ₹4,500.00) alongside a reconciled `merchants` table containing placeholder row `204` (`is_reconciled_placeholder = 1`).

3. Execute verified merchant debits (`sp_execute_verified_merchant_debit`) enforcing idempotency, ownership, KYC verification, and insufficient-funds logging.

4. Execute atomic P2P account transfers (`sp_transfer_between_accounts`) enforcing canonical `LEAST`/`GREATEST` row locking, dual-party KYC verification, idempotency, double-entry `transfer_ledger_entries` (`Debit` + `Credit` legs), and full rollback on any mid-procedure error.

##### C. Database Architecture

| Table | Primary Key | Foreign Keys (`ON DELETE RESTRICT ON UPDATE CASCADE`) | Unique / Check Constraints | Triggers (`schema.sql`) |
| ----- | ----- | ----- | ----- | ----- |
| `customer` | `(customer_id)` | None | `chk_customer_kyc (kyc_status IN ('Verified', 'Pending', 'Rejected'))` | None |
| `accounts` | `(account_id)` | `fk_accounts_customer` -> `customer(customer_id)` | `chk_accounts_type (IN ('Savings','Current'))`; `chk_accounts_balance_nonneg (balance >= 0.00)` | None |
| `merchants_raw_staging`, `transactions_raw_staging` | `(merchant_id)`, `(transaction_id)` | None *(raw audit staging)* | None | None |
| `merchants` | `(merchant_id)` | None | None | None |
| `transactions` | `(transaction_id)` | `fk_transactions_account` -> `accounts`; `fk_transactions_merchant` -> `merchants` | `chk_transactions_amount_pos (> 0.00)`; `chk_transactions_type (IN ('Debit','Credit'))`; `chk_transactions_status (IN ('Success','Failed','Pending'))` | None |
| `account_transfers` | `(transfer_id)` | `fk_transfer_customer` -> `customer`; `fk_transfer_from_acct` -> `accounts`; `fk_transfer_to_acct` -> `accounts` | `chk_transfer_amount_pos (> 0.00)`; `chk_transfer_status (IN ('Success','Failed'))` | `trg_account_transfers_distinct_accounts_bi` (`BEFORE INSERT`), `trg_account_transfers_distinct_accounts_bu` (`BEFORE UPDATE`) |
| `transfer_ledger_entries` | `(ledger_entry_id)` `AUTO_INCREMENT` | `fk_tle_transfer` -> `account_transfers`; `fk_tle_account` -> `accounts`; `fk_tle_counterparty` -> `accounts` | `uq_transfer_entry_leg (transfer_id, entry_type)`; `chk_tle_entry_type (IN ('Debit','Credit'))`; `chk_tle_amount_pos (> 0.00)`; `chk_tle_balance_nonneg (>= 0.00)` | None |

**Indexes (`indexes.sql`)**:

1. `idx_transactions_acct_status` ON `transactions (account_id, payment_status, amount)`

2. `idx_transactions_merch_status` ON `transactions (merchant_id, payment_status, amount)`

3. `idx_transactions_date_status` ON `transactions (transaction_date, payment_status)`

4. `idx_customer_kyc_city` ON `customer (kyc_status, city)`

5. `idx_transfer_ledger_acct_type` ON `transfer_ledger_entries (account_id, entry_type, amount)`

##### D. Entity Relationship Model

```mermaid
erDiagram
    customer {
        INT customer_id PK
        VARCHAR customer_name
        VARCHAR city
        VARCHAR kyc_status
    }
    accounts {
        INT account_id PK
        INT customer_id FK
        VARCHAR account_type
        DECIMAL balance
    }
    merchants {
        INT merchant_id PK
        VARCHAR merchant_name
        TINYINT is_reconciled_placeholder
    }
    transactions {
        INT transaction_id PK
        INT account_id FK
        INT merchant_id FK
        DECIMAL amount
        VARCHAR transaction_type
        VARCHAR payment_status
        DATE transaction_date
    }
    account_transfers {
        INT transfer_id PK
        INT initiating_customer_id FK
        INT from_account_id FK
        INT to_account_id FK
        DECIMAL amount
        VARCHAR transfer_status
        DATE transfer_date
    }
    transfer_ledger_entries {
        INT ledger_entry_id PK
        INT transfer_id FK
        INT account_id FK
        INT counterparty_account_id FK
        VARCHAR entry_type
        DECIMAL amount
        DECIMAL balance_after
        DATE entry_date
    }
    customer ||--o{ accounts : "owns (RESTRICT)"
    accounts ||--o{ transactions : "debits/credits (RESTRICT)"
    merchants ||--o{ transactions : "receives (RESTRICT)"
    customer ||--o{ account_transfers : "initiates (RESTRICT)"
    accounts ||--o{ account_transfers : "from/to (RESTRICT)"
    account_transfers ||--o{ transfer_ledger_entries : "records 2 legs (RESTRICT)"
    accounts ||--o{ transfer_ledger_entries : "account/counterparty (RESTRICT)"

```

##### E. Table-by-Table Explanation

* **`customer` (10 rows)** & **`accounts` (8 rows, total initial balance `74000.00`)**: 6 Verified and 4 Pending customers; customers `9` (Anjali Verma) and `10` (Rohit Jain) have no accounts.

* **`merchants_raw_staging` (6 rows)** vs. **`merchants` (7 rows)**: Raw staging omits `merchant_id = 204`; reconciled `merchants` inserts `(204, 'Unregistered Merchant 204 (Reconciled)', 1)` so `transactions` (10 rows: 6 Success = `26000.00`, 4 Failed = `18500.00`) enforces `fk_transactions_merchant` cleanly.

* **`account_transfers` & `transfer_ledger_entries` (0 initial rows)**: Populated atomically by `sp_transfer_between_accounts`; `uq_transfer_entry_leg (transfer_id, entry_type)` guarantees at most one `Debit` and one `Credit` leg per transfer.

##### F. SQL Implementation

* **View (`views.sql`)**: `vw_customer_account_kyc_ledger` left-joins `customer -> accounts -> transactions`, exposing `[No Account Opened]` for unbanked customers and settled/failed debit volumes.

* **Schema Triggers (`schema.sql`)**: `trg_account_transfers_distinct_accounts_bi` and `trg_account_transfers_distinct_accounts_bu` signal `SQLSTATE '45000'` if `NEW.from_account_id = NEW.to_account_id`.

* **Stored Procedures (`stored_procedures.sql`)**:

  1. `sp_execute_verified_merchant_debit`: Declares both `CONTINUE HANDLER FOR NOT FOUND` and `EXIT HANDLER FOR SQLEXCEPTION` (`ROLLBACK; RESIGNAL;`). Validates positive IDs/amount, locks `transactions` by PK for idempotency (`ERR_DUPLICATE_TXN_ID`), verifies merchant (`ERR_INVALID_MERCHANT`), locks `accounts JOIN customer ... FOR UPDATE`, verifies ownership (`ERR_UNAUTHORIZED_OWNER`) and KYC (`ERR_KYC_NOT_VERIFIED`), logs `'Failed'` on insufficient funds (`FAILED_INSUFFICIENT_FUNDS`), or debits balance and inserts `'Success'` (`SUCCESS`).

  2. `sp_transfer_between_accounts`: Validates inputs (`ERR_INVALID_ACCOUNT_ID`, `ERR_SAME_ACCOUNT`, `ERR_INVALID_AMOUNT`), locks `account_transfers` PK for idempotency (`ERR_DUPLICATE_TRANSFER_ID`), locks `v_first_lock = LEAST(from, to)` then `v_second_lock = GREATEST(from, to)` via direct PK `SELECT ... FOR UPDATE`, verifies ownership (`ERR_UNAUTHORIZED_TRANSFER`), both parties' KYC (`ERR_SOURCE_INELIGIBLE_KYC`, `ERR_DEST_INELIGIBLE_KYC`), and sufficient balance (`ERR_INSUFFICIENT_BALANCE`), updates both accounts verifying `ROW_COUNT() = 1`, inserts `account_transfers` header + paired `Debit` and `Credit` rows into `transfer_ledger_entries` with `balance_after`, and commits (`SUCCESS_TRANSFER`).

* **Analysis (`analysis.sql`)**: 5 sections — Customer/KYC ledger, raw staging orphan merchant audit, Pending-KYC historical debit risk audit, unbanked customers, and merchant settlement/failure scorecard.

##### G. Business Logic

In `P04_T11`–`P04_T12`, Customer `1` (Amit Shah, Verified) transfers `2500.00` from Account `101` (`15000.00`) to Account `103` (`20000.00`, Rahul Mehta, Verified). The procedure locks `101` then `103`, updates balances to `12500.00` and `22500.00`, inserts transfer `501`, and writes two ledger entries (`Debit` with `balance_after = 12500.00`, `Credit` with `balance_after = 22500.00`). Re-submitting `transfer_id = 501` (`P04_T13`) returns `ERR_DUPLICATE_TRANSFER_ID` with zero balance change.

##### H. Data Flow

`schema.sql` (8 tables + 2 distinct-account triggers) -> `sample_data.sql` (raw staging + reconciled merchants/transactions) -> `indexes.sql` (5 indexes) -> `views.sql` -> `stored_procedures.sql` -> `analysis.sql` & 24-assertion `tests/test_project.sql`.

##### I. Testing and Verification

* **Functional & Behavioral Suite (`projects/04-banking-transaction-database/tests/test_project.sql`)**: **24 assertions** (`P04_T01`–`P04_T24`):

  * Baseline & Audit (`P04_T01`–`P04_T06`): Settled/failed volumes (`6|26000.00`, `4|18500.00`), 2 raw orphan txns (`2|4500.00`), 0 reconciled orphans, Pending-KYC debits (`10500.00`), 2 unbanked customers.

  * Merchant Debit Procedure (`P04_T07`–`P04_T10`): Valid debit (`13000.00`), Pending-KYC rejection, unauthorized owner rejection, insufficient funds logging (`FAILED_INSUFFICIENT_FUNDS`).

  * Transfer Procedure (`P04_T11`–`P04_T24`): Atomic transfer + paired ledger (`P04_T11`–`T12`), idempotency (`T13`), `NOT FOUND` source/dest (`T14`–`T15`), insufficient balance (`T16`), negative/zero/NULL amounts (`T17`, `T24`), same-account (`T18`), unauthorized initiator (`T19`), Pending-KYC dest/source (`T20`, `T23`), invalid IDs (`T22`), and **genuine failure-injection rollback test (`P04_T21`)** using temporary trigger `trg_inject_credit_ledger_failure` and wrapper `sp_test_p04_t21_rollback_on_failure` to prove that a `SQLSTATE '45000'` error during the `Credit` leg rolls back balances, `account_transfers`, and the `Debit` leg cleanly (`45000|15000.00|20000.00|0|0`).

* **Negative Constraint Suite**: `N07_NEG_BALANCE_CHECK` (`MYSQL_ERRNO = 3819`), `N08_UNREGISTERED_MERCHANT_FK` (`MYSQL_ERRNO = 1452`).

##### J. Important Engineering Decisions

1. **Commit `2e74a69` — Trigger Replacement for MySQL 8.0.44 `CHECK`/`FK` Conflict**: In MySQL 8.0.16+, a `CHECK` constraint cannot reference a column used in a `FOREIGN KEY` with `ON UPDATE CASCADE` (Error 3823). Replacing `chk_transfer_distinct_accts` with `trg_account_transfers_distinct_accounts_bi` and `trg_account_transfers_distinct_accounts_bu` resolved CI Runs #1–#3 and enabled Run #4 to pass on `mysql:8.0.44`.

2. **Direct PK Locking Reads + `NOT FOUND` Handler**: Replacing `COUNT(*) ... FOR UPDATE` probes with direct PK `SELECT ... INTO ... FOR UPDATE` paired with `DECLARE CONTINUE HANDLER FOR NOT FOUND` avoids locking index gaps while catching missing rows deterministically.

3. **Canonical `LEAST -> GREATEST` Lock Ordering**: Prevents circular-wait deadlocks when two concurrent sessions transfer in opposite directions (`101 -> 103` and `103 -> 101`).

##### K. Limitations

* Educational demonstration only — lacks authentication/RBAC, multi-currency support, decimal precision beyond `DECIMAL(10, 2)`, asynchronous settlement queues, audit user/IP capture, and automated concurrent two-session test execution (Category D remains a manual two-terminal CLI test).

##### L. Skills Demonstrated

Pessimistic InnoDB locking (`SELECT ... FOR UPDATE`), deadlock prevention (`LEAST`/`GREATEST`), MySQL condition handlers (`NOT FOUND`, `SQLEXCEPTION`, `RESIGNAL`), double-entry accounting schemas, failure-injection rollback testing, and resolving MySQL 8.0.44 `CHECK`/FK engine constraints via `BEFORE` triggers.

#### Project 05: Retail and Regional Sales Unit-Economics Analysis

##### A. Project Overview

* **Project Name**: Retail and Regional Sales Unit-Economics Analysis ([projects/05-sales-data-analysis/](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/tree/main/projects/05-sales-data-analysis))

* **Business Scenario**: A multi-channel retail business tracking regional/category sales transactions, product catalog inventory valuation, store loyalty discounts, and sales representative promotion eligibility.

* **Problem Addressed**: Fixes an unconstrained legacy `store_sales` schema (originally missing a PK and containing `NULL` discounts on 5 of 8 rows that erased ₹154,000.00 / 72.99% of revenue under naive `order_amount - discount` arithmetic) and shifts reporting from gross revenue to net profit and margin percentage.

* **Intended Learning Outcome**: Unit-economics view engineering, `NULL`-safe arithmetic (`COALESCE`, `NULLIF`), window-frame running totals and moving averages, and threshold-driven bulk updates.

* **Database Name**: `proj05_sales_analytics`

* **MySQL Compatibility**: MySQL `8.0.44+`, `InnoDB`, `utf8mb4` / `utf8mb4_0900_ai_ci`.

##### B. Functional Requirements

1. Enforce primary keys and positive price/cost/quantity invariants (`Unit_Price >= Unit_Cost AND Unit_Cost > 0`) across `products`, `sales_data`, `store_sales`, and `employee_sales`.

2. Compute gross sales, COGS, net revenue, net profit, and net profit margin percentage per transaction via `vw_sales_unit_economics`.

3. Calculate chronological running totals and 3-transaction moving averages using window frames (`ROWS BETWEEN`).

4. Evaluate loyalty-tier net revenue safely across `NULL` discounts and update sales rep `performance_status` atomically via stored procedure.

##### C. Database Architecture

| Table | Primary Key | Foreign Keys | Check Constraints | Indexes (`indexes.sql`) |
| ----- | ----- | ----- | ----- | ----- |
| `products` | `(product_id)` | None | `chk_products_cost_pos (cost > 0)`; `chk_products_stock_nonneg (in_stock >= 0)` | PK only |
| `sales_data` | `(Sale_ID)` | None | `chk_sd_qty_pos (> 0)`; `chk_sd_price_pos (Unit_Price >= Unit_Cost AND Unit_Cost > 0)`; `chk_sd_amount_pos (> 0)`; `chk_sd_discount_nonneg (>= 0)` | `idx_sales_data_date_id (Sale_Date, Sale_ID)`; `idx_sales_data_cat_region (Product_Category, Region)` |
| `store_sales` | `(order_id)` | None | `chk_ss_amount_pos (> 0)`; `chk_ss_qty_pos (> 0)` | `idx_store_sales_loyalty_cat (loyalty_status, product_category)` |
| `employee_sales` | `(emp_id)` | None | `chk_es_sales_pos (sales_amount >= 0)` | PK only |

##### D. Entity Relationship Model

The 4 tables in `proj05_sales_analytics` are independent analytical fact/dimension extracts from the source archive (`a01_products`, `zero_sales_data`, `a01_store_sales`, `a01_employee_sales`) with no foreign-key relationships between them:

```mermaid
erDiagram
    products {
        INT product_id PK
        VARCHAR product_name
        DECIMAL cost
        INT in_stock
    }
    sales_data {
        INT Sale_ID PK
        DATE Sale_Date
        VARCHAR Region
        VARCHAR Sales_Rep
        VARCHAR Product_Category
        INT Quantity_Sold
        DECIMAL Unit_Price
        DECIMAL Unit_Cost
        DECIMAL Sales_Amount
        DECIMAL Discount
        VARCHAR Customer_Type
        VARCHAR Payment_Method
        VARCHAR Sales_Channel
    }
    store_sales {
        INT order_id PK
        VARCHAR customer_name
        VARCHAR product_category
        DECIMAL order_amount
        INT quantity
        INT order_year
        VARCHAR region
        DECIMAL discount
        VARCHAR loyalty_status
    }
    employee_sales {
        INT emp_id PK
        VARCHAR emp_name
        VARCHAR department
        DECIMAL sales_amount
        INT quantity_sold
        INT joining_year
        VARCHAR region
        DECIMAL incentive
        VARCHAR performance_status
    }

```

##### E. Table-by-Table Explanation

* **`products` (20 rows, 19 in stock valued at `3607000.00`)**: Catalog items (`Laptop` ₹55,000 down to `Water Bottle` ₹600).

* **`sales_data` (8 rows, `2024-01-05` to `2024-01-10`)**: Portfolio gross sales `387800.00`, COGS `280000.00`, net profit `88900.00` across Electronics (`50000.00`, `21.65%`), Furniture (`20500.00`, `22.91%`), and Clothing (`18400.00`, `38.02%` — highest margin).

* **`store_sales` (8 rows)**: `discount` is `NULL` on 5 rows and `3000.00` on 3 rows; `COALESCE(discount, 0.00)` yields `202000.00` net revenue (Gold tier: 3 orders = `78000.00`).

* **`employee_sales` (8 rows)**: Tracks rep sales and `performance_status` (`Promotion Eligible` initially set for `emp_id` 3 Rahul and 6 Sneha).

##### F. SQL Implementation

* **View (`views.sql`)**: `vw_sales_unit_economics` computes `net_revenue`, `total_cogs`, `net_profit`, and `net_profit_margin_pct` using `NULLIF(Sales_Amount - Discount, 0)` to prevent division-by-zero errors.

* **Stored Procedure (`stored_procedures.sql`)**: `sp_evaluate_sales_rep_promotions(IN p_min_sales_threshold DECIMAL(10, 2))` updates `employee_sales.performance_status` inside `START TRANSACTION` / `COMMIT` using `CASE WHEN sales_amount >= p_min_sales_threshold THEN 'Promotion Eligible' ELSE 'Standard Review' END`.

* **Analysis (`analysis.sql`)**: 4 sections — Product Category Unit Economics, Sales Rep Margin Leaderboard, Chronological Running Total (`ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`) & 3-Transaction Moving Average (`ROWS BETWEEN 2 PRECEDING AND CURRENT ROW`), and NULL-safe Loyalty Tier Discount Analysis.

##### G. Business Logic

Although Electronics drives the highest absolute net profit (`50000.00`), Clothing achieves the highest margin (`38.02%`). Executing `CALL sp_evaluate_sales_rep_promotions(25000.00)` evaluates all 8 reps and classifies 4 reps (`Rahul` 45000, `Priya` 30000, `Sneha` 70000, `Anjali` 25000) as `'Promotion Eligible'`.

##### H. Data Flow

`schema.sql` -> `sample_data.sql` (44 rows across 4 tables) -> `indexes.sql` (3 indexes) -> `views.sql` (`vw_sales_unit_economics`) -> `stored_procedures.sql` -> `analysis.sql` & `tests/test_project.sql`.

##### I. Testing and Verification

* **Functional Suite (`projects/05-sales-data-analysis/tests/test_project.sql`)**: 10 assertions (`P05_T01`–`P05_T10`) verifying gross/COGS/net profit (`387800.00|280000.00|88900.00`), Electronics/Clothing/Furniture margins, Rahul's top-rep totals (`3|174000.00|37200.00`), Online channel (`4|57500.00`), NULL-safe `store_sales` (`202000.00`), Gold tier (`3|78000.00`), catalog inventory valuation (`19|3607000.00`), and `sp_evaluate_sales_rep_promotions(25000.00)` (`4`).

* **Negative Constraint Suite**: `N09_PRICE_BELOW_COST_CHECK` (`MYSQL_ERRNO = 3819`), `N10_DUP_STORE_SALE_PK` (`MYSQL_ERRNO = 1062`).

##### J. Important Engineering Decisions

* **`idx_sales_data_date_id (Sale_Date, Sale_ID)`**: Matches the deterministic tie-broken `ORDER BY Sale_Date ASC, Sale_ID ASC` clause in the window-frame moving-average query.

* **Preserving Source Casing on `sales_data`**: `.sqlfluff` excludes `CP02` specifically to preserve source-dataset mixed-case column names (`Sale_ID`, `Unit_Price`, `Sales_Amount`) without breaking compatibility with archive traceability.

##### K. Limitations

* The 4 tables are denormalized analytical marts without shared foreign keys (e.g., `sales_data.Sales_Rep` is a string rather than an FK to `employee_sales.emp_id`).

* `sp_evaluate_sales_rep_promotions` has no `SQLEXCEPTION` handler or negative-threshold guard.

##### L. Skills Demonstrated

Unit-economics SQL modeling, `NULLIF` division-by-zero protection, `COALESCE` NULL-safe revenue recovery, window frame clauses (`ROWS BETWEEN`), and `CHECK` constraint cross-column invariants.

#### Project 06: Non-Destructive SQL Data Cleaning & Bank Churn Study

##### A. Project Overview

* **Project Name**: Non-Destructive SQL Data Cleaning & Bank Churn Study ([projects/06-customer-data-cleaning/](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/tree/main/projects/06-customer-data-cleaning))

* **Business Scenario**: An ETL data-quality remediation pipeline cleaning duplicate employee records, malformed emails, Excel-corrupted negative phone numbers, self-manager cycles, synthetic address staging records, and a European retail bank churn dataset.

* **Problem Addressed**: Demonstrates how to clean dirty raw tables **non-destructively** (preserving immutable raw staging tables while materializing constraint-hardened `*_cleaned` target tables) and how to analyze customer churn across geographies (`France`, `Spain`, `Germany`).

* **Intended Learning Outcome**: `ROW_NUMBER()` deduplication, composite `UNIQUE` business keys, deterministic string/phone/hierarchy sanitization, and transactional ETL rebuild procedures.

* **Database Name**: `proj06_data_cleaning_churn`

* **MySQL Compatibility**: MySQL `8.0.44+`, `InnoDB`, `utf8mb4` / `utf8mb4_0900_ai_ci`.

##### B. Functional Requirements

1. Preserve raw staging tables (`employee_records`, `employees_record`, `users`, `cleandata_staging`) untouched for auditability.

2. Deduplicate `employee_records` (20 -> 7 rows) and `users` (6 -> 4 rows) into `*_cleaned` tables protected by `UNIQUE` keys.

3. Repair `@gmil.com` typos, null out formula-corrupted negative phones (`-4912`, `-3393`, `-3171`), flag default `12000.00` placeholder salaries, and break self-referencing manager cycles (`emp_id = manager_id`).

4. Standardize synthetic address/date fields via `vw_cleandata_standardized` and compute geographic churn KPIs via `vw_geography_churn_kpis`.

##### C. Database Architecture

| Table | Primary Key | Unique / Check Constraints | Role |
| ----- | ----- | ----- | ----- |
| `employee_records` | None *(raw staging)* | None | Raw 20-row HR export with 13 duplicates |
| `employee_records_cleaned` | `(emp_id)` | `uq_emp_business_key (emp_name, department, city, salary, joining_date)`; `chk_emp_rec_clean_salary (salary > 0)` | Deduplicated 7-row canonical HR table |
| `employees_record` | `(emp_id)` `AUTO_INCREMENT` | None | Raw 8-row contact/hierarchy export with anomalies |
| `employees_record_cleaned` | `(emp_id)` | `uq_emp_rec_clean_email (email)` | Repaired 8-row contact table with `is_default_placeholder_salary` flag |
| `users` | `(user_id)` | None | Raw 6-row user table with duplicate emails |
| `users_cleaned` | `(user_id)` | `uq_users_cleaned_email (email)` | Deduplicated 4-row user table |
| `cleandata_staging` | None *(raw staging)* | None | 5 synthetic address rows replacing excluded PII dump |
| `customer_records` | `(CustomerId)` | `chk_customer_records_credit (CreditScore BETWEEN 300 AND 900)` | 15-row bank churn analytical dataset |

**Indexes (`indexes.sql`)**:

1. `idx_cust_geo_active_exited` ON `customer_records (Geography, IsActiveMember, Exited, Balance, CreditScore)`

2. `idx_cust_prod_card_exited` ON `customer_records (NumOfProducts, card_type, Exited)`

##### D. Entity Relationship Model

Project 06 uses a **Raw -> Cleaned ETL lineage** model rather than operational foreign keys:

```mermaid
flowchart LR
    RAW1["employee_records<br/>(20 raw rows, no PK)"] -->|"ROW_NUMBER() dedup"| CLN1["employee_records_cleaned<br/>(7 rows, PK + uq_emp_business_key)"]
    RAW2["employees_record<br/>(8 raw rows)"] -->|"Email/Phone/Cycle/Salary repair"| CLN2["employees_record_cleaned<br/>(8 rows, PK + uq_emp_rec_clean_email)"]
    RAW3["users<br/>(6 raw rows)"] -->|"ROW_NUMBER() email dedup"| CLN3["users_cleaned<br/>(4 rows, PK + uq_users_cleaned_email)"]
    RAW4["cleandata_staging<br/>(5 synthetic rows)"] -->|"View standardization"| VW1["vw_cleandata_standardized"]
    CHURN["customer_records<br/>(15 rows, PK + CreditScore CHECK)"] -->|"Geographic aggregation"| VW2["vw_geography_churn_kpis"]

```

##### E. Table-by-Table Explanation

* **`employee_records` -> `employee_records_cleaned`**: Retains the lowest `emp_id` per `(TRIM(emp_name), TRIM(department), TRIM(city), salary, joining_date)` (e.g., `emp_id = 101` for Rahul in IT).

* **`employees_record` -> `employees_record_cleaned`**: Fixes Bob Smith (`bobsmith123@gmil.com` -> `@gmail.com`), nulls 3 corrupted negative phone numbers (`Charlie`, `Ethan`, `George`), flags 2 default `12000.00` salaries (`Charlie`, `Fiona`), and breaks Alice Johnson's self-manager loop (`manager_id = 1 -> NULL`).

* **`users` -> `users_cleaned`**: Deduplicates 6 rows to 4 unique emails (`abc@gmail.com`, `xyz@gmail.com`, `test@gmail.com`, `hello@gmail.com`).

* **`cleandata_staging` & `customer_records`**: Provides 100% synthetic address records (replacing excluded `zero_cleandata.sql`) and 15 bank churn records spanning `France`, `Spain`, and `Germany`.

##### F. SQL Implementation

* **Views (`views.sql`)**: `vw_cleandata_standardized` (normalizes 5 synthetic rows into 3 valid dates + 2 `NULL` dates) and `vw_geography_churn_kpis` (aggregates total customers, churned count, churn rate %, average credit score, balance, and estimated salary by `Geography`).

* **Stored Procedure (`stored_procedures.sql`)**: `sp_rebuild_cleaned_tables(OUT p_duplicates_removed INT, OUT p_emails_repaired INT, OUT p_phones_nulled INT)` wraps full rebuilds of all 3 cleaned tables inside `START TRANSACTION` / `COMMIT` with `DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;`.

* **Analysis (`analysis.sql`)**: 5 sections auditing duplicate business keys (`GROUP_CONCAT`, `HAVING COUNT(*) > 1`), verifying cleaned tables, comparing raw vs. cleaned contact fields, inspecting `vw_cleandata_standardized`, and ranking geographies by churn rate.

##### G. Business Logic

Calling `CALL sp_rebuild_cleaned_tables(@dups, @emails, @phones)` deterministically rebuilds all cleaned tables inside a single atomic transaction and outputs exact ETL audit counters (`13|1|3`: 13 employee duplicates removed, 1 email typo fixed, 3 corrupted phone numbers nulled).

##### H. Data Flow

`schema.sql` -> `sample_data.sql` (populates raw staging + initial cleaned tables) -> `indexes.sql` -> `views.sql` -> `stored_procedures.sql` (`sp_rebuild_cleaned_tables`) -> `analysis.sql` & `tests/test_project.sql`.

##### I. Testing and Verification

* **Functional Suite (`projects/06-customer-data-cleaning/tests/test_project.sql`)**: 10 assertions (`P06_T01`–`P06_T10`) verifying `20|7` dedup, lowest `emp_id = 101`, `bobsmith123@gmail.com`, `0|5` valid phones, `NULL` resolved manager cycle, `2` placeholder salaries flagged, `6|4` users dedup, `5|3|2` standardized dates, 3 geographies in churn view, and `sp_rebuild_cleaned_tables` returning `13|1|3`.

* **Negative Constraint Suite**: `N11_DUP_BUSINESS_KEY_UQ` (`MYSQL_ERRNO = 1062`), `N12_DUP_CLEANED_USER_EMAIL` (`MYSQL_ERRNO = 1062`).

##### J. Important Engineering Decisions

* **Non-Destructive Raw/Cleaned Separation**: Allows re-running `sp_rebuild_cleaned_tables` idempotently whenever cleaning rules evolve without losing raw source evidence.

* **Privacy Replacement of `zero_cleandata.sql`**: Replaced 2,094 real personal address records with 5 clearly synthetic rows (`AARAV SYNTHETIC`, `ROHAN SYNTHETIC`) to preserve schema/view learning value with zero PII exposure.

##### K. Limitations

* `sp_rebuild_cleaned_tables` uses full-table `DELETE` + `INSERT` rebuilds rather than incremental watermarking/CDC, which is appropriate for small datasets but would require batching at scale.

* Email repair targets the specific `@gmil.com` typo pattern rather than general regex/RFC validation.

##### L. Skills Demonstrated

`ROW_NUMBER()` deduplication, composite `UNIQUE` business keys, transactional ETL rebuild procedures with `OUT` metrics and `SQLEXCEPTION` rollback, string/date standardization, and privacy-safe synthetic data engineering.

#### Project 07: E-Commerce Order, Returns & Payment Reconciliation

##### A. Project Overview

* **Project Name**: E-Commerce Order, Returns and Payment Reconciliation ([projects/07-ecommerce-payment-reconciliation/](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/tree/main/projects/07-ecommerce-payment-reconciliation))

* **Business Scenario**: An apparel marketplace Order-to-Cash financial reconciliation warehouse modeled on Myntra seller operations (`Book2.xlsm` 6 analytical zones), tracking master order lines, customer returns vs. courier RTOs, forward/reverse payment gateway (PG) settlement ledgers, and non-order commercial debit/credit notes (`PDN`/`PCN`).

* **Problem Addressed**: Replaces confidential commercial dumps (`myntra_*.sql`, 25 CSVs, `Book2.xlsm`) with a 100% synthetic public warehouse (`seller_id = 90001`, `SYNTHETIC_APPAREL_CO`), automating detection of unsettled delivered orders, duplicate forward settlements, partial settlements, return cash losses, and SLA turnaround metrics.

* **Intended Learning Outcome**: Multi-table financial reconciliation without fan-out, conditional settlement aggregation, `LAG()` MoM growth analytics, `DATEDIFF` fulfillment SLAs, and SLA-breach monitoring procedures.

* **Database Name**: `proj07_ecommerce_reconciliation`

* **MySQL Compatibility**: MySQL `8.0.44+`, `InnoDB`, `utf8mb4` / `utf8mb4_0900_ai_ci`.

##### B. Functional Requirements

1. Model a normalized 4-table marketplace warehouse (`order_master`, `returns_report`, `pg_settlement_ledger`, `non_order_settlements`) with `BIGINT` order keys and `DECIMAL` monetary columns.

2. Reconcile every order line across forward settled, forward unsettled, and reverse settled PG entries into deterministic statuses (`SETTLED_AND_VERIFIED`, `UNSETTLED_DELIVERED_ORDER`, `PARTIALLY_SETTLED_ORDER`, `RETURNED_AND_REVERSED`, `DUPLICATE_FORWARD_SETTLEMENT_ALERT`, `CANCELLED_OR_RTO`).

3. Replicate all 6 analytical zones of `Book2.xlsm` in pure SQL (monthly volume/MoM growth, brand/article unit margins, return vs. RTO rates, and packing/transit/order-to-delivery SLA turnaround days).

4. Expose an automated SLA monitoring procedure (`sp_flag_overdue_unsettled_orders`) reporting overdue unsettled order counts and monetary exposure.

##### C. Database Architecture

| Table | Primary Key | Foreign Keys (`ON DELETE CASCADE ON UPDATE CASCADE`) | Unique / Check Constraints | Indexes (`indexes.sql`) |
| ----- | ----- | ----- | ----- | ----- |
| `order_master` | `(order_line_id)` `BIGINT` | None | `chk_om_final_amount (final_amount >= 0.00)`; `chk_om_mrp (total_mrp >= final_amount)`; `chk_om_status (order_status IN ('C', 'F', 'RTO'))` | `idx_om_created_on (created_on)`; `idx_om_month_status_amt (order_month, order_status, final_amount, total_mrp)`; `idx_om_brand_article_amt (brand, article_type, final_amount, seller_price, gt_charges)` |
| `returns_report` | `(return_row_id)` `AUTO_INCREMENT` | `fk_rr_order_line (order_line_id)` -> `order_master(order_line_id)` | `uq_returns_order_line (order_line_id)`; `chk_rr_status (status IN ('Return', 'RTO'))` | PK + Unique FK |
| `pg_settlement_ledger` | `(settlement_id)` `AUTO_INCREMENT` | `fk_pg_order_line (order_line_id)` -> `order_master(order_line_id)` | `chk_pg_flow (flow_type IN ('Forward', 'Reverse'))`; `chk_pg_state (settlement_state IN ('Settled', 'Unsettled'))` | `idx_pg_line_flow_state (order_line_id, flow_type, settlement_state, net_settled_amount)` |
| `non_order_settlements` | `(nos_id)` `AUTO_INCREMENT` | None | `chk_nos_type (settlement_type IN ('credit', 'debit'))` | PK only |

##### D. Entity Relationship Model

```mermaid
erDiagram
    order_master {
        BIGINT order_line_id PK
        BIGINT order_release_id
        INT seller_id
        DATETIME created_on
        VARCHAR order_month
        VARCHAR brand
        VARCHAR article_type
        VARCHAR order_status
        DECIMAL final_amount
        DECIMAL total_mrp
        DECIMAL seller_price
        DECIMAL gt_charges
    }
    returns_report {
        INT return_row_id PK
        BIGINT order_line_id FK
        BIGINT order_id
        VARCHAR status
        VARCHAR return_reason
        TINYINT is_refunded
        DATE return_created_date
    }
    pg_settlement_ledger {
        INT settlement_id PK
        VARCHAR report_month
        VARCHAR flow_type
        VARCHAR settlement_state
        BIGINT order_line_id FK
        DECIMAL seller_product_amount
        DECIMAL commission_deduction
        DECIMAL logistics_deduction
        DECIMAL net_settled_amount
        VARCHAR bank_utr_no
    }
    non_order_settlements {
        INT nos_id PK
        VARCHAR report_month
        VARCHAR seller_name
        DECIMAL settlement_amount
        VARCHAR settlement_type
        VARCHAR utr
        VARCHAR invoice_ref
        DATETIME settlement_date
    }
    order_master ||--o| returns_report : "0 or 1 return/RTO (UNIQUE FK)"
    order_master ||--o{ pg_settlement_ledger : "0..N forward/reverse legs"

```

##### E. Table-by-Table Explanation

* **`order_master` (5 synthetic rows, `19000000001`–`19000000005`)**: Total `final_amount = 2945.00`, `total_mrp = 8295.00` across January, February, and March 2026 (`3` Completed `'C'`, `1` `'RTO'`, `1` Failed/Cancelled `'F'`).

* **`returns_report` (2 rows)**: 1 refunded customer Return (`19000000003`, `'I did not like the fit'`) and 1 unrefunded courier RTO (`19000000004`). Enforcing `UNIQUE (order_line_id)` guarantees a 1:0..1 relationship so joining `returns_report` never multiplies rows.

* **`pg_settlement_ledger` (4 rows)**: Forward Settled for `19000000001` (`+371.43`), Forward Unsettled for `19000000002` (`799.00` exposure), and paired Forward Settled (`+457.87`) + Reverse Settled (`-639.00`) for returned order `19000000003` (net cash `-181.13`).

* **`non_order_settlements` (3 rows)**: Commercial PDN/PCN adjustments (`+5000.00`, `-1200.00`, `+2500.00` = `+6300.00` net credit).

##### F. SQL Implementation

* **View (`views.sql`)**: `vw_order_to_cash_reconciliation` joins `order_master` with `returns_report` and `pg_settlement_ledger` grouped at the `order_line_id` grain, computing unit margin, 3 `DATEDIFF` SLA metrics, forward/reverse settled and unsettled cash totals, and the 6-state `payment_reconciliation_status` `CASE` classifier.

* **Stored Procedure (`stored_procedures.sql`)**: `sp_flag_overdue_unsettled_orders(IN p_as_of_date DATE, IN p_max_settlement_days INT, OUT p_overdue_count INT, OUT p_overdue_exposure DECIMAL(12, 2))` queries `vw_order_to_cash_reconciliation` for `UNSETTLED_DELIVERED_ORDER` or `PARTIALLY_SETTLED_ORDER` exceeding `p_max_settlement_days`.

* **Analysis (`analysis.sql`)**: 5 query blocks covering Zones 1–2 (MoM growth via `LAG() OVER (ORDER BY month_num)`), Zones 3–4 (Brand & Article margin leaderboard), Zone 5 (Return vs. RTO rate), Zone 6 (SLA turnaround days ordered via `FIELD(order_month, 'January', 'February', 'March')`), and Section 7 (Full Order-to-Cash audit).

##### G. Business Logic

For returned order `19000000003`, forward settlement credits `+457.87` while reverse settlement deducts `-639.00` (customer refund plus reverse logistics), resulting in `-181.13` net realized cash (`RETURNED_AND_REVERSED`). For delivered order `19000000002` (created `2026-02-07`), calling `sp_flag_overdue_unsettled_orders('2026-03-31', 14, @ov_cnt, @ov_exp)` flags `1` overdue order with `799.00` unsettled exposure.

##### H. Data Flow

`schema.sql` -> `sample_data.sql` (14 synthetic rows across 4 tables) -> `indexes.sql` (4 sargable/covering indexes) -> `views.sql` (`vw_order_to_cash_reconciliation`) -> `stored_procedures.sql` -> `analysis.sql` & `tests/test_project.sql`.

##### I. Testing and Verification

* **Functional Suite (`projects/07-ecommerce-payment-reconciliation/tests/test_project.sql`)**: 10 assertions (`P07_T01`–`P07_T10`) verifying order totals (`5|2945.00|8295.00`), unsettled detection (`1|799.00`), return cash loss (`457.87|-639.00|-181.13`), settled payout (`SETTLED_AND_VERIFIED|371.43`), RTO/Failed classification (`2|0.00`), SLA sum (`3|14` days, avg `4.67`), returns breakdown (`1|1`), non-order settlements (`3|6300.00`), **behavioral duplicate settlement alert (`P07_T09`)** inserting and cleaning up a duplicate forward row (`DUPLICATE_FORWARD_SETTLEMENT_ALERT`), and `sp_flag_overdue_unsettled_orders` (`1|799.00`).

* **Negative Constraint Suite**: `N13_MRP_BELOW_FINAL_CHECK` (`MYSQL_ERRNO = 3819`), `N14_ORPHAN_PG_SETTLEMENT_FK` (`MYSQL_ERRNO = 1452`).

##### J. Important Engineering Decisions

* **`UNIQUE KEY uq_returns_order_line (order_line_id)` on `returns_report`**: Guarantees joining `returns_report` to `order_master` never inflates `pg_settlement_ledger` sums.

* **Sargable `idx_om_created_on (created_on)`**: Supports index range scans on `DATETIME` filters instead of wrapping `created_on` in functions.

* **100% Synthetic Public Data**: Protects real commercial marketplace seller IDs, UTRs, and invoices while preserving exact analytical reconciliation semantics.

##### K. Limitations

* `vw_order_to_cash_reconciliation` groups on 17 columns; at high row volumes, pre-aggregating `pg_settlement_ledger` in a derived table or CTE before joining `order_master` would reduce sort/temp-table overhead.

* `returns_report` and `pg_settlement_ledger` use `ON DELETE CASCADE` on `order_master`, whereas financial audit ledgers in production typically use `ON DELETE RESTRICT`.

##### L. Skills Demonstrated

Order-to-Cash multi-ledger reconciliation, conditional `SUM(CASE ...)` pivoting, `LAG()` MoM window analytics, `DATEDIFF` SLA computation, duplicate-settlement anomaly detection, and `BIGINT`/`DECIMAL` financial schema design.

## PART IV — SQL LEARNING MATERIALS, QUERY LIBRARY & SUPPORTING ASSETS

### 10. SQL Learning Modules (`learning/`)

The [learning/](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/tree/main/learning) directory contains **22 progressive modules** (**44 files**: 1 `README.md` + 1 `examples.sql` per module), aligned with [documentation/MYSQL_LEARNING_ROADMAP.md](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/blob/main/documentation/MYSQL_LEARNING_ROADMAP.md) and transparently mapped to original vs. supplementary provenance in [LEARNING_PROGRESS.md](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/blob/main/LEARNING_PROGRESS.md).

| Stage | Modules | Directory Range | Focus & Progression |
| ----- | ----- | ----- | ----- |
| **Phase 1: Foundations & DDL** | 01–07 | `01-database-fundamentals` to `07-data-manipulation` | Relational fundamentals, MySQL Workbench setup, data types, DDL table creation, SQL command categories (`DDL`/`DML`/`DQL`/`DCL`/`TCL`), constraints/keys, and `INSERT`/`UPDATE`/`DELETE`/`REPLACE` |
| **Phase 2: Querying & Analytics** | 08–16 | `08-select-and-filtering` to `16-sql-functions` | `SELECT`/filtering, aggregates & `GROUP BY`/`HAVING`, `CASE`/`COALESCE`/`NULLIF`, all join types, scalar/correlated/`EXISTS` subqueries, `UNION`/`UNION ALL`, `WITH` & `WITH RECURSIVE` CTEs, window functions, and string/numeric/date functions |
| **Phase 3: Data Engineering & Design** | 17–19 | `17-data-cleaning` to `19-indexes-and-optimization` | SQL data cleaning on `zero_*`/`a06_users` patterns, 1NF–3NF normalization, InnoDB B-Tree indexes & `EXPLAIN` |
| **Phase 4: Transactions & Advanced MySQL** | 20–22 | `20-transactions-and-security` to `22-advanced-mysql` | ACID transactions, isolation levels, database security, stored programs & triggers *(explicitly marked supplementary)*, and advanced MySQL concepts |

### 11. Categorized SQL Query Library (`sql-queries/`) & Interview Preparation (`sql-interview-preparation/`)

* **SQL Query Library ([sql-queries/](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/tree/main/sql-queries), 41 files)**: Organized into **20 topic folders** (`01-database-basics` through `20-advanced-sql`), each containing a `README.md` and a standalone, SQLFluff-linted SQL script (`q01_01_database_basics.sql` through `q20_20_advanced_sql.sql`, spanning 15–43 lines each). Unlike `learning/` (which teaches concepts progressively), `sql-queries/` acts as a quick-reference pattern catalog directly linted in CI (`sqlfluff lint projects/ sql-queries/ --dialect mysql`).

* **SQL Interview Preparation ([sql-interview-preparation/](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/tree/main/sql-interview-preparation), 6 files)**: Comprises `README.md`, three conceptual Q&A guides (`beginner/README.md`, `intermediate/README.md`, `advanced/README.md`), and `practical-problems/` (`README.md` with 15 verified problems + `practical_solutions.sql`).

### 12. Database Design Artifacts, Datasets & Preserved Archive

* **`database-design/` (4 files)**: Contains `README.md`, `data-dictionaries/complete_data_dictionary.md` (documenting all 68 tables across the original schemas), `er-diagrams/er_diagrams_all_projects.md`, and `schemas/consolidated_project_schemas.sql`.

* **`datasets/` (6 files)**: Contains `dataset-documentation/README.md`, 1 sanitized summary CSV (`datasets/sanitized/public_benchmark_summaries.csv`), and 4 synthetic CSVs (`myntra_order_master_synthetic.csv`, `myntra_pg_settlement_synthetic.csv`, `myntra_returns_synthetic.csv`, `zero_cleandata_synthetic.csv`) replacing excluded private/commercial data.

* **`learning-archive/` (65 files)**: Preserves **61 publicly safe original `.sql` dumps** in `learning-archive/original-sql-files/` (`a01_*` through `a06_*`, `zero_*`, `sys_*`) alongside 4 provenance READMEs documenting the 8 excluded SQL dumps, 25 excluded CSVs, and `Book2.xlsm`.

## PART V — TESTING, VALIDATION, CI/CD & ENGINEERING AUDIT

### 13. Four-Category Verification Framework & Evidence Reconciliation

The repository implements a transparent **4-category verification model** ([tests/README.md](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/blob/main/tests/README.md), [documentation/TESTING_REPORT.md](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/blob/main/documentation/TESTING_REPORT.md)):

| Category | Tool / Entry Point | Scope | Verification Status & Evidence Source |
| ----- | ----- | ----- | ----- |
| **Category A** | `python3 -B tests/validate_repository.py` (`make test`) | 6 offline gates: integrity, 10-rule privacy scan (252 files), static MySQL 8.0 DDL audit (43 SQL scripts), 237 Markdown links, 84 SQLite assertions (`P01_T01`–`P07_T10`), 14 SQLite constraint checks (`N01`–`N14`) | **Independently Verified PASS** — executed directly on the repository archive during this audit: **6/6 gates PASS, 84/84 assertions PASS, 14/14 constraints PASS, 0 privacy findings**. Also passed in GitHub Actions Run #4. |
| **Category B** | `bash tests/run_mysql_tests.sh` (`make test-mysql-docker` or CI) | Live MySQL `8.0.44` execution of all 7 projects (`schema -> sample_data -> indexes -> views -> stored_procedures -> analysis -> tests/test_project.sql`: **84 assertions**) | **Verified PASS in GitHub Actions CI & Owner-Reported** — GitHub Actions Run #4 (`MySQL 8.0.44 Release Engineering & Integration CI`, commit `2e74a69`, duration `1m 7s`) observed as **Success** on GitHub; also reported passing by the repository owner. Not re-run locally in this offline sandbox (no local MySQL daemon). |
| **Category C** | `tests/test_negative_constraints.sql` (invoked by `run_mysql_tests.sh`) | 14 live MySQL `8.0.44` negative constraint tests (`N01`–`N14`) verifying exact `MYSQL_ERRNO` via `GET DIAGNOSTICS CONDITION 1`: `3819` (`N01, N03, N07, N09, N13`), `1452` (`N02, N04, N05, N08, N14`), `1451` (`N06`), `1062` (`N10, N11, N12`) | **Verified PASS in GitHub Actions CI & Owner-Reported** — executed inside Job 2 of GitHub Actions Run #4 (commit `2e74a69`, **Success**); also reported passing by the owner. |
| **Category D** | Manual two-terminal MySQL 8.0 CLI procedure (Project 04 README) | Live two-session concurrency & deadlock-free lock-ordering verification (`SELECT ... FOR UPDATE`, `LEAST -> GREATEST`) | **Documented / Manual Only** — not automated in CI or `run_mysql_tests.sh`. |

#### 10-Rule Content Privacy Scanner (`tests/validate_repository.py`, Gate 2)

Scans all 252 text/doc/code/data files across `RULE_01_RESTRICTED_SELLER_ID`, `RULE_02_RESTRICTED_BRAND_ID`, `RULE_03_REAL_BANK_UTR`, `RULE_04_REAL_TAX_INVOICE`, `RULE_05_REAL_COURIER_TRACKING`, `RULE_06_PERSONAL_ADDRESS_RECORD`, `RULE_07_INDIAN_GSTIN`, `RULE_08_PRIVATE_KEY_BLOCK`, `RULE_09_API_KEY_OR_SECRET_TOKEN`, and `RULE_10_HARDCODED_DB_PASSWORD`, reporting only file path, line number, and rule ID without echoing matched substrings.

### 14. Static Linting, Build Automation & GitHub Actions CI/CD

* **SQLFluff `3.0.7` ([.sqlfluff](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/blob/main/.sqlfluff), [SQLFLUFF_REVIEW_NOTES.md](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/blob/main/SQLFLUFF_REVIEW_NOTES.md))**: Configured for `dialect = mysql`, `templater = raw`, `max_line_length = 120`, 4-space indentation, uppercase keywords/functions, and explicit exclusions (`L031,L034,CP02,CP03,RF04`) to preserve source-dataset casing and MySQL `CALL`/alias semantics. `SQLFLUFF_REVIEW_NOTES.md` documents the remediation of 710 baseline findings across 47 files from commit `6293960`, including narrowly scoped `-- noqa: disable=PRS,LXR` guards around `DELIMITER $$`.

* **Makefile ([Makefile](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/blob/main/Makefile))**: Exposes `help`, `test`, `test-static`, `test-mysql-docker`, `test-mysql`, `check-links`, `check-privacy`, `lint` (strict: exits `1` if `sqlfluff` is missing), and `lint-optional` (falls back to `validate_repository.py`).

* **GitHub Actions CI ([.github/workflows/ci.yml](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/blob/main/.github/workflows/ci.yml))**:

  * **Triggers**: `push` and `pull_request` on `main` and `master`.

  * **Job 1 (`category-a-static-privacy-and-sqlfluff`)**: Runs on `ubuntu-latest` with Python `3.11` and `sqlfluff==3.0.7`, executing `--privacy-only`, `--links-only`, full `validate_repository.py`, and `sqlfluff lint projects/ sql-queries/ --dialect mysql`.

  * **Job 2 (`categories-b-and-c-live-mysql-8-0-44`, `needs: category-a-static-privacy-and-sqlfluff`)**: Boots a `mysql:8.0.44` service container with healthcheck (`mysqladmin ping`), waits for readiness, and runs `bash tests/run_mysql_tests.sh` with `ALLOW_DISPOSABLE_MYSQL_TEST=1` and `ALLOW_DESTRUCTIVE_CLEANUP=1`.

  * **Observed CI History**: Runs #1 (`6293960`), #2 (`6f743fb`), and #3 (`4149453`) failed prior to resolving the MySQL 8.0.44 `CHECK`/FK incompatibility in Project 04; **Run #4 (`2e74a69`, `Fix MySQL 8.0.44 banking schema compatibility`) passed in `1m 7s`**.

### 15. Existing Documentation Audit & Engineering Remediation History

The repository already maintains strong supporting documentation (`README.md`, `PROJECT_INDEX.md`, `FINAL_DELIVERY_REPORT.md`, `CHANGELOG.md`, `GITHUB_RELEASE_CHECKLIST.md`, `CONTRIBUTING.md`, `LEARNING_PROGRESS.md`, `SECURITY.md`, `LINKEDIN_PROJECT_DESCRIPTIONS.md`, `SQLFLUFF_REVIEW_NOTES.md`, and 9 files in `documentation/`).

#### Verified Engineering Remediations (Source Audit Trail)

Per [documentation/REPOSITORY_ENGINEERING_AUDIT.md](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/blob/main/documentation/REPOSITORY_ENGINEERING_AUDIT.md), [CHANGELOG.md](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/blob/main/CHANGELOG.md), and [FINAL_DELIVERY_REPORT.md](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/blob/main/FINAL_DELIVERY_REPORT.md), the repository systematically resolved:

* **W-01 to W-08**: Missing `CREATE DATABASE`/`USE` (`Error 1046`), missing Project 02 FKs, incomplete Project 03 loading, orphan `merchant_id = 204` in Project 04, missing `store_sales` PK in Project 05, missing `customer_records` in Project 06, stubbed consolidated schema, and absence of automated tests/linting/CI.

* **v2.4.0 & Commit `2e74a69`**: Added `DECLARE CONTINUE HANDLER FOR NOT FOUND` and direct PK locking reads in Project 04, built genuine failure-injection rollback test `P04_T21`, upgraded `test_negative_constraints.sql` to assert exact `MYSQL_ERRNO` via `GET DIAGNOSTICS`, enforced strict `make lint`, and replaced `chk_transfer_distinct_accts` with `BEFORE INSERT`/`BEFORE UPDATE` triggers to satisfy MySQL 8.0.44.

#### Documentation Inconsistencies Identified During This Audit *(Source Preserved Unmodified)*

In accordance with read-only audit discipline, the following minor discrepancies in existing docs are documented here for future cleanup without modifying source files:

1. **Assertion Count Typo in [CONTRIBUTING.md](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/blob/main/CONTRIBUTING.md) (Line 13)**: States that `make test` runs `81` SQLite assertions, whereas `tests/validate_repository.py`, `README.md`, and `FINAL_DELIVERY_REPORT.md` all verify **`84` assertions** (`P01_T01`–`P07_T10`, including 24 in Project 04).

2. **Scanned File Count Drift (`251` vs. `252`)**: `README.md`, `GITHUB_RELEASE_CHECKLIST.md`, and `documentation/TESTING_REPORT.md` reference `251` scanned files, whereas live execution of `tests/validate_repository.py` on the current repository scans **`252` files** (including all 9 files in `documentation/` such as `DATABASE_GLOSSARY.md`).

3. **Unchecked External CI Boxes in [GITHUB_RELEASE_CHECKLIST.md](https://www.google.com/search?q=https://github.com/Akshay-Budarapu/MySQL-Learning-Projects/blob/main/GITHUB_RELEASE_CHECKLIST.md) (Section 2)**: The 4 external verification checkboxes (live MySQL integration, negative tests, SQLFluff lint, GitHub Actions CI) remain unchecked (`[ ]`), even though GitHub Actions Run #4 on commit `2e74a69` has now passed all four checks.

### 16. Known Limitations, Non-Production Boundaries & Future Recommendations

#### Known Limitations & Non-Production Boundaries

1. **Educational & Portfolio Scope Only**: None of the 7 schemas—particularly Project 04 (`proj04_banking_ledger`)—are production financial, healthcare, or enterprise software. They omit authentication/RBAC least-privilege grants, encryption at rest/in transit, secret managers, backup/PITR automation, and high-availability replication.

2. **Small Synthetic & Sample Data Volumes**: Seed datasets range from 5 to 120 rows per project, meaning `indexes.sql` B-Tree designs are structurally sound and verified syntactically, but have not been benchmarked under million-row cardinality or production `EXPLAIN ANALYZE` profiling.

3. **Inconsistent Exception Handlers in Simpler Procedures**: Projects 03, 04, and 06 declare `DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;`, whereas Projects 01, 02, and 05 omit explicit `SQLEXCEPTION` handlers in their simpler single-statement procedures.

4. **Manual-Only Concurrency Verification (Category D)**: Two-session concurrent `SELECT ... FOR UPDATE` and deadlock-avoidance testing is documented manually rather than automated via a multi-connection Python/MySQL test harness.

5. **SQLite Compatibility Engine Scope**: Gate 5 & Gate 6 of `tests/validate_repository.py` rely on Python shims to emulate MySQL stored procedures and triggers in SQLite; they serve strictly as an offline pre-flight check and do not replace live MySQL 8.0.44 execution in Categories B and C.

#### Prioritized Future Recommendations

1. **Reconcile the 3 Minor Documentation Counts**: Update `CONTRIBUTING.md` (`81` -> `84`), sync the `251` -> `252` file count in `README.md`/`TESTING_REPORT.md`, and check off Section 2 of `GITHUB_RELEASE_CHECKLIST.md` referencing Run #4 (`2e74a69`).

2. **Automate Category D Concurrency Testing**: Add a two-connection Python (`mysql-connector-python` or `pymysql`) test in CI Job 2 executing opposite-direction transfers (`101 -> 103` and `103 -> 101`) concurrently to prove deadlock-free execution automatically.

3. **Standardize `SQLEXCEPTION` Handlers Across All Procedures**: Add `DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;` to `sp_apply_department_merit_increase` (Project 01), `sp_backfill_missing_order_totals` (Project 02), and `sp_evaluate_sales_rep_promotions` (Project 05).

4. **Add `EXPLAIN ANALYZE` & Larger Synthetic Load Option**: Provide an optional scale-up generator script for Projects 04 and 07 to demonstrate index selectivity and query plan improvements quantitatively.
