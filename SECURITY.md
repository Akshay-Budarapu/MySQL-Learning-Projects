# Security & Data Privacy Policy (`SECURITY.md`)

## 1. Educational Scope & Non-Production Disclaimer
`MySQL-Learning-Projects` is an educational MySQL 8.0 engineering, database architecture, and data analytics portfolio authored by **Akshay Budarapu**. All schemas, stored procedures, triggers, and datasets — including `projects/04-banking-transaction-database` (`proj04_banking_ledger`) — are educational engineering demonstrations and are **not** production financial, banking, or payment-processing software.

## 2. Data Privacy & Confidential Source Protection
1. **Strict Exclusion of Restricted Commercial & Personal Source Files**:
   - The 8 restricted `.sql` dumps (`zero_cleandata.sql`, `myntra_order_init.sql`, `myntra_order_master.sql`, `myntra_orf.sql`, `myntra_orj.sql`, `myntra_orm.sql`, `a06_order_jan.sql`, `a06_rrm.sql`), 25 commercial `.csv` files (`order_master.csv`, `Jan/`, `Feb/`, `March/`), and `Book2.xlsm` are excluded from the public repository via [`.gitignore`](./.gitignore).
   - Public projects that model those schemas (`projects/06-customer-data-cleaning` and `projects/07-ecommerce-payment-reconciliation`) run against **100% synthetic datasets** in [`datasets/synthetic/`](./datasets/dataset-documentation/README.md) (`seller_id = 90001`, `SYNTHETIC_APPAREL_CO`, `UTR-SYN-2026-0001`).
2. **Automated Content-Based Privacy & Secret Scanning**:
   - Gate 2 of [`tests/validate_repository.py`](./tests/validate_repository.py) (`make check-privacy`) scans every text file in the repository (including `.md`, `.sql`, `.csv`, `.py`, `.sh`, `.yml`, and configuration files) across 10 rules for restricted commercial seller/brand identifiers, sensitive payment identifiers, tax invoice numbers, courier tracking numbers, personal residential address fragments, Indian GSTINs, PEM private keys, API tokens, and hardcoded database passwords.
   - If a rule is triggered, the scanner reports only the file path, line number, and rule identifier without echoing the matched sensitive value to terminal output or CI logs.

## 3. Safe Database Testing Policy
- `tests/run_mysql_tests.sh` never runs destructive SQL against a developer's default MySQL connection without explicit opt-in (`ALLOW_DISPOSABLE_MYSQL_TEST=1`) or isolated Docker execution (`make test-mysql-docker` / `bash tests/run_mysql_tests.sh --docker-disposable`).
- Before executing any DDL on a direct server connection, the runner queries `INFORMATION_SCHEMA.SCHEMATA` and aborts if any `proj01_*`–`proj07_*` schema already exists (unless `ALLOW_OVERWRITE_TEST_SCHEMAS=1` is explicitly set on a dedicated test instance).

## 4. Reporting a Security or Privacy Issue
If you identify an accidental privacy exposure, SQL vulnerability, or security concern in this repository:
1. Open a GitHub security advisory or issue in the repository without posting sensitive values publicly.
2. Run `PYTHONDONTWRITEBYTECODE=1 python3 -B tests/validate_repository.py --privacy-only` to verify that any proposed fix passes all 10 content-based privacy rules.
