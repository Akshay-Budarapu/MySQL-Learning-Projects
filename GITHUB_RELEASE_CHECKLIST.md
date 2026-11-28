# Final GitHub Release Checklist (`GITHUB_RELEASE_CHECKLIST.md`)

Last independent offline review: 2026-11-29. This checklist separates verified repository checks from live-MySQL/CI execution and owner-dependent approvals. Passing the offline checks does not by itself mean the repository is approved for public release.

## 1. Automated Technical & Repository Verification (Completed in Repository)

- [x] **Repository audit completed**: All 251 repository files, 7 projects, 22 learning modules, 20 query categories, 68-table data dictionary, and interview solutions audited and reconciled ([`documentation/PROJECT_AUDIT.md`](./documentation/PROJECT_AUDIT.md), [`documentation/REPOSITORY_ENGINEERING_AUDIT.md`](./documentation/REPOSITORY_ENGINEERING_AUDIT.md)).
- [x] **All seven projects reviewed**: Projects 01–07 follow the canonical 8-file modular structure (`schema.sql`, `sample_data.sql`, `indexes.sql`, `views.sql`, `stored_procedures.sql`, `analysis.sql`, `tests/test_project.sql`, `README.md`) with zero duplicate combined scripts.
- [x] **Project 04 transfer defect & MySQL `NOT FOUND` handling fixed**: [`sp_transfer_between_accounts`](./projects/04-banking-transaction-database/stored_procedures.sql) and [`sp_execute_verified_merchant_debit`](./projects/04-banking-transaction-database/stored_procedures.sql) declare `DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_not_found = 1;`, use direct primary-key `SELECT account_id INTO ... FOR UPDATE` reads for canonical ascending lock ordering (`LEAST` -> `GREATEST`), with explicit missing-row handling, explicitly verify both source and destination accounts exist before any `UPDATE`, enforce ownership and `Verified` KYC eligibility on both accounts, record paired `Debit` and `Credit` rows in `transfer_ledger_entries`, and include `DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;`. Covered by 14 dedicated transfer assertions (`P04_T11`–`P04_T24`, including `P04_T21`'s trigger-based mid-procedure failure injection and rollback verification).
- [x] **Privacy review completed**: Gate 2 of [`tests/validate_repository.py`](./tests/validate_repository.py) (`make check-privacy`) scans all 251 text/documentation/code/data files (`.md`, `.sql`, `.csv`, `.py`, `.sh`, `.yml`, config files) across 10 privacy and secret rules with `0` findings ([`documentation/DATA_PRIVACY_REPORT.md`](./documentation/DATA_PRIVACY_REPORT.md)).
- [x] **README reviewed**: Root [`README.md`](./README.md) and all 7 project READMEs provide an accurate architectural overview, verified dataset metrics, honest test category distinctions, and setup instructions without marketing hype or fabricated badges.
- [x] **All relative links validated**: Gate 4 of [`tests/validate_repository.py`](./tests/validate_repository.py) (`make check-links`) verified 100% of relative Markdown links (`237 / 237`) across all 82 Markdown files with `0` broken links.
- [x] **No generated artifacts**: `0` `__pycache__` directories, `.pyc` files, `.sqlite` databases, `.tmp`/`.log` files, or redundant `01_schema_and_data.sql` / `02_analytical_queries.sql` scripts exist in the repository.
- [x] **No credentials or secrets**: `.env.example` contains only blank local template variables (`MYSQL_PASSWORD=`), and all 251 files pass secret/token/key scanning.
- [x] **Final ZIP inspected**: `MySQL-Learning-Projects.zip` inspected via `unzip -t` and extracted successfully; all 251 archive entries are present.

## 2. External Execution Verification (Requires Docker / Live MySQL 8.0.44 / SQLFluff / GitHub Actions Runner)

*Important: The current build environment does not have a running `mysqld` daemon, Docker daemon, or `sqlfluff` binary installed. Do not mark the repository as fully release-verified until these checks have been run on a live MySQL 8.0.44 instance or in GitHub Actions CI:*

- [ ] **Real MySQL integration tests completed** *(Not executed in sandbox — run `make test-mysql-docker` or push to GitHub Actions CI to execute all 7 project builds and 84 functional assertions, including `P04_T11`–`P04_T24`, natively on live MySQL 8.0.44)*.
- [ ] **MySQL negative tests completed** *(Not executed on live `mysqld` in sandbox — `14/14` verified in Category A SQLite supplementary constraint checks; run `make test-mysql-docker` to execute [`tests/test_negative_constraints.sql`](./tests/test_negative_constraints.sql) natively on MySQL 8.0.44 with `GET DIAGNOSTICS CONDITION 1 v_errno = MYSQL_ERRNO` verifying exact error numbers `3819`, `1452`, `1451`, and `1062`)*.
- [ ] **SQLFluff passes** *(Not executed in sandbox because `sqlfluff` is not installed in the offline VM and `make lint` strictly fails with exit code `1` when `sqlfluff` is absent — run `pip install sqlfluff==3.0.7 && make lint` locally or in GitHub Actions CI)*.
- [ ] **GitHub Actions CI passes** *(Requires pushing the repository to GitHub so [`.github/workflows/ci.yml`](./.github/workflows/ci.yml) runs both the Category A job and the disposable `mysql:8.0.44` service container job)*.

## 3. Repository Owner Manual Confirmations (Requires Explicit Owner Sign-Off)

*Do not mark these items completed until the repository owner (**Akshay Budarapu**) explicitly confirms them:*

- [ ] **Commercial data publication approved**: Confirm that excluding the raw Tier 4 commercial marketplace files via `.gitignore` while publishing high-level aggregate Q1 analytical findings (with all seller, warehouse, and brand names redacted) in Project 07 documentation is approved by the data owner.
- [ ] **License authority confirmed**: Confirm that **Akshay Budarapu** has full authority to distribute all included repository contents under the **[MIT License](./LICENSE)** (noting that Tier 2 public benchmark dumps in `learning-archive/original-sql-files/` retain their original open-data provenance).
- [ ] **Author attribution confirmed**: Confirm that `Copyright (c) 2026 Akshay Budarapu` and `Author: Akshay Budarapu` across [`LICENSE`](./LICENSE) and project READMEs match your desired public attribution.
- [ ] **GitHub username and links confirmed**: Replace the `<your-username>` placeholder in [`LINKEDIN_PROJECT_DESCRIPTIONS.md`](./LINKEDIN_PROJECT_DESCRIPTIONS.md) with your actual GitHub username before publishing LinkedIn project links.
- [ ] **Public release approved**: Final sign-off by **Akshay Budarapu** after completing Section 2 live MySQL/CI runs and Section 3 owner confirmations.


## 4. Release Decision

**Current status: NOT YET APPROVED FOR PUBLIC RELEASE.**

The offline repository checks pass, but the following are release gates, not optional polish:

1. Execute the live MySQL 8.0.44 integration and negative-constraint suites and retain the successful logs.
2. Execute SQLFluff and resolve any reported lint violations.
3. Obtain a successful GitHub Actions run.
4. Complete the owner and data-publication approvals in Section 3.
5. Confirm the repository's public author identity, license rights, and final GitHub URL before sharing the repository.

The offline SQLite compatibility tests are supplementary checks. They do not prove that stored procedures, triggers, InnoDB locking, MySQL diagnostics, or concurrent transfers work on a real MySQL server.
