# Contributing & Verification Guidelines (`CONTRIBUTING.md`)

## 1. Repository Quality Gates
Every contribution or modification to `MySQL-Learning-Projects` must pass the repository verification checks before commit:

1. **Full-Repository Content Privacy & Confidentiality Check (`make check-privacy`)**:
   - No real customer PII, residential addresses (`zero_cleandata.sql`), or restricted commercial seller files (`Book2.xlsm`, `order_master.csv`, `Jan/`, `Feb/`, `March/`, `myntra_*.sql`, `a06_order_jan.sql`, `a06_rrm.sql`) may be staged or committed.
   - No Markdown documentation file or code comment may include literal confidential seller names, brand names, bank UTRs, tax invoice numbers, courier tracking IDs, or personal residential addresses.
2. **Schema & SQL Standards Check**:
   - All project DDL must target MySQL 8.0.44+ (`ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci`), define explicit `PRIMARY KEY`s, and comply with [`documentation/SQL_STYLE_GUIDE.md`](./documentation/SQL_STYLE_GUIDE.md).
3. **Executable Test Suites (`make test` and `make test-mysql-docker`)**:
   - Run `make test` (`PYTHONDONTWRITEBYTECODE=1 python3 -B tests/validate_repository.py`) for Category A offline static, link, privacy, and SQLite supplementary relational/constraint checks (`81` assertions + `14` constraint checks).
   - Run `make test-mysql-docker` (`bash tests/run_mysql_tests.sh --docker-disposable`) for Categories B & C live MySQL 8.0.44 integration (`84` assertions) and negative constraint (`14` checks) verification inside an isolated disposable container.
4. **Documentation Link Integrity (`make check-links`)**:
   - Every relative Markdown link (`[Label](./path/to/file.md)`) must resolve to an existing file in the repository.

## 2. Branch Naming & Pull Request Workflow
- Use descriptive branch names such as `fix/proj04-transfer-integrity`, `docs/privacy-redaction`, or `test/mysql-negative-constraints`.
- Ensure GitHub Actions CI ([`.github/workflows/ci.yml`](./.github/workflows/ci.yml)) completes both the Category A job and the disposable MySQL 8.0.44 service container job before merging.
