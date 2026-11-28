# Part 5: Final MySQL-Specific Bug Fixes & Pre-Release Verification Report

## 1. Summary of Part 5 Technical Bug Fixes

1. **Critical Fix — Project 04 MySQL `NOT FOUND` (`SQLSTATE '02000'`) Handling (`projects/04-banking-transaction-database/stored_procedures.sql`)**:
   - In MySQL 8.0, a non-aggregated `SELECT ... INTO` that matches zero rows raises `SQLSTATE '02000'` (`NOT FOUND`, Error `1329`). Without an explicit `NOT FOUND` handler, calling `sp_transfer_between_accounts` or `sp_execute_verified_merchant_debit` with a missing source or destination account ID would abort before reaching the `IF v_from_owner_id IS NULL` / `IF v_to_owner_id IS NULL` branches.
   - Added `DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN SET v_not_found = 1; END;` to both `sp_execute_verified_merchant_debit` and `sp_transfer_between_accounts`.
   - Follow-up correction during the final independent review: replaced aggregate `COUNT(*) ... FOR UPDATE` probes with direct primary-key `SELECT account_id INTO ... FOR UPDATE` locking reads in canonical ascending order (`LEAST` then `GREATEST`). Each lock read resets and checks the explicit `NOT FOUND` flag, returns the appropriate missing-source or missing-destination result, and rolls back before leaving the procedure.
   - Replaced the duplicate-transfer aggregate locking read with a direct `SELECT transfer_id INTO ... FOR UPDATE` unique-key lookup. The unique key remains the final duplicate safeguard if concurrent requests race.
   - Reset `SET v_not_found = 0;` immediately before each account/owner lookup and checked the flag plus the fetched owner ID, executing `ROLLBACK;` before setting `ERR_SOURCE_ACCOUNT_NOT_FOUND` or `ERR_DEST_ACCOUNT_NOT_FOUND` and leaving the procedure.
   - Applied the same direct unique-key locking-read pattern to duplicate transaction detection in `sp_execute_verified_merchant_debit`.

2. **Replaced `P04_T21` with a Genuine Stored-Procedure Failure-Injection Rollback Test (`projects/04-banking-transaction-database/tests/test_project.sql`)**:
   - Replaced the manual `START TRANSACTION ... ROLLBACK` test in `P04_T21` with a real procedure failure-injection harness:
     - Creates a controlled test trigger `trg_inject_credit_ledger_failure` (`BEFORE INSERT ON transfer_ledger_entries`) that raises `SIGNAL SQLSTATE '45000'` specifically when `NEW.transfer_id = 509 AND NEW.entry_type = 'Credit'` — i.e., *after* `sp_transfer_between_accounts` has already debited Account `101`, credited Account `103`, inserted row `509` into `account_transfers`, and inserted the `Debit` leg into `transfer_ledger_entries`.
     - Invokes `CALL sp_transfer_between_accounts(509, 1, 101, 103, 1000.00, v_rc, v_rm)` inside a temporary wrapper procedure `sp_test_p04_t21_rollback_on_failure` whose `DECLARE CONTINUE HANDLER FOR SQLEXCEPTION` captures `RETURNED_SQLSTATE` (`'45000'`) and `MYSQL_ERRNO` (`1644`) re-raised by `sp_transfer_between_accounts`'s `EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;`.
     - Drops the test trigger `trg_inject_credit_ledger_failure` and wrapper procedure `sp_test_p04_t21_rollback_on_failure` immediately after execution and verifies `'45000|15000.00|20000.00|0|0'` (SQLSTATE `'45000'` caught, Account `101` unchanged at `15000.00`, Account `103` unchanged at `20000.00`, `0` rows in `account_transfers` for `509`, and `0` rows in `transfer_ledger_entries` for `509`).

3. **Expanded Transfer Test Coverage to 14 Transfer Tests (`P04_T11`–`P04_T24`, `24` Project 04 Assertions, `84` Total Assertions)**:
   - Added `P04_T22`: Rejects invalid/zero transfer and account IDs (`transfer_id = 0`, `from_account_id = 0`, `to_account_id = -5`) with `ERR_INVALID_ACCOUNT_ID`.
   - Added `P04_T23`: Rejects outbound transfer from an ineligible `Pending`-KYC source account (`Customer 2`, `Account 102`) with `ERR_SOURCE_INELIGIBLE_KYC`.
   - Added `P04_T24`: Rejects both zero (`0.00`) and `NULL` transfer amounts with `ERR_INVALID_AMOUNT`.

4. **Upgraded Negative Constraint Suite with `GET DIAGNOSTICS` Error Code Verification (`tests/test_negative_constraints.sql`)**:
   - Captures `GET DIAGNOSTICS CONDITION 1 v_errno = MYSQL_ERRNO, v_sqlstate = RETURNED_SQLSTATE;` inside `sp_run_all_negative_constraint_tests()` and asserts the exact MySQL error number for every negative test:
     - `3819` (`ER_CHECK_CONSTRAINT_VIOLATED`) for `N01`, `N03`, `N07`, `N09`, `N13`.
     - `1452` (`ER_NO_REFERENCED_ROW_2`) for child foreign-key violations `N02`, `N04`, `N05`, `N08`, `N14`.
     - `1451` (`ER_ROW_IS_REFERENCED_2`) for parent `ON DELETE RESTRICT` violation `N06`.
     - `1062` (`ER_DUP_ENTRY`) for `PRIMARY KEY` and `UNIQUE` violations `N10`, `N11`, `N12`.
   - Includes defensive cleanup (`DELETE`/`UPDATE`) after each negative test statement so the suite remains isolated and repeatable even if a constraint were ever misconfigured.

5. **Strict `make lint` Behavior (`Makefile`)**:
   - Updated `make lint` so it never silently succeeds when `sqlfluff` is absent: if `sqlfluff` is not installed, `make lint` prints installation instructions (`pip install sqlfluff==3.0.7`) and exits with code `1`. Added `make lint-optional` as an explicitly named fallback target for offline environments.

## 2. Independent Verification Results (Executed in Build Sandbox)

| Command / Check | Execution Status | Exit Code | Exact Result |
| :--- | :--- | :---: | :--- |
| `make test` (`python3 -B tests/validate_repository.py`) | **Executed (Category A)** | `0` | **PASSED**: Gate 1 (`0` artifacts/duplicates), Gate 2 (`251` files scanned, `0` privacy/secret leaks), Gate 3 (`43` SQL scripts statically audited incl. `NOT FOUND` & `GET DIAGNOSTICS`), Gate 4 (`237 / 237` relative Markdown links verified), Gate 5 (`84 / 84` SQLite supplementary assertions `PASS`), Gate 6 (`14 / 14` SQLite constraint checks `PASS`) |
| `make check-privacy` (`python3 -B tests/validate_repository.py --privacy-only`) | **Executed** | `0` | **PASSED**: `251` text/Markdown/SQL/CSV/code/config files scanned across `10` rules (`0` leaks) |
| `make check-links` (`python3 -B tests/validate_repository.py --links-only`) | **Executed** | `0` | **PASSED**: `237 / 237` relative Markdown links verified (`0` broken links) |
| `bash -n tests/run_mysql_tests.sh` | **Executed** | `0` | **PASSED**: `0` shell syntax errors |
| `make lint` (`sqlfluff lint projects/ sql-queries/ --dialect mysql`) | **Attempted — Binary Unavailable in Offline Sandbox** | `1` *(by design)* | `ERROR: 'sqlfluff' is not installed in this environment.` (Fails honestly rather than silently passing; must be run in an environment with `sqlfluff==3.0.7` or via GitHub Actions CI) |
| `make test-mysql-docker` (`bash tests/run_mysql_tests.sh --docker-disposable`) | **Attempted — Docker / MySQL Unavailable in Offline Sandbox** | `1` *(by design)* | `ERROR: 'docker' is not installed or not on PATH.` (Fails honestly; must be run on a machine with Docker/MySQL 8.0.44 or via GitHub Actions CI) |

## 3. List of Files Modified in Part 5

1. `projects/04-banking-transaction-database/stored_procedures.sql` — Added `DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_not_found = 1;`, direct primary-key `SELECT account_id INTO ... FOR UPDATE` ascending lock acquisition, and `v_not_found` reset/checks before source and destination `SELECT ... INTO` queries.
2. `projects/04-banking-transaction-database/tests/test_project.sql` — Replaced `P04_T21` with trigger-injected procedure rollback test (`trg_inject_credit_ledger_failure` + `sp_test_p04_t21_rollback_on_failure`) and added `P04_T22` (invalid/zero IDs), `P04_T23` (ineligible source KYC), and `P04_T24` (zero/NULL amounts) (`24` assertions total).
3. `projects/04-banking-transaction-database/README.md` — Documented `NOT FOUND` handling and updated Project 04 test coverage (`24` assertions, `P04_T01`–`P04_T24`).
4. `tests/test_negative_constraints.sql` — Added `GET DIAGNOSTICS CONDITION 1 v_errno = MYSQL_ERRNO, v_sqlstate = RETURNED_SQLSTATE;` and exact MySQL error number assertions (`3819`, `1452`, `1451`, `1062`).
5. `Makefile` — Updated `make lint` to fail with exit code `1` if `sqlfluff` is missing and added `make lint-optional`.
6. `tests/run_mysql_tests.sh` — Updated Project 04 expected assertion count to `24` (`84` total functional assertions across Projects 01–07).
7. `tests/validate_repository.py` — Updated Project 04 assertion count to `24` (`84` total), added static checks for `DECLARE CONTINUE HANDLER FOR NOT FOUND`, `trg_inject_credit_ledger_failure`, and `GET DIAGNOSTICS CONDITION 1`, and updated the SQLite supplementary shim for `P04_T21`–`P04_T24`.
8. `.github/workflows/ci.yml` — Updated step descriptions for `84` assertions (`14` Project 04 transfer tests) and `14` negative constraint tests.
9. `README.md`, `tests/README.md`, `documentation/TESTING_REPORT.md`, `PROJECT_INDEX.md`, `CHANGELOG.md`, `GITHUB_RELEASE_CHECKLIST.md`, `FINAL_DELIVERY_REPORT.md` — Reconciled all test counts (`84` assertions + `14` negative constraint checks), exact link count (`237` relative Markdown links), `P04_T21` description, and honest execution status.

## 4. Remaining External Verifications & Owner Approvals Before Public Release

The repository is **not** claimed to be fully release-verified until the following external MySQL/CI runs and owner sign-offs in [`GITHUB_RELEASE_CHECKLIST.md`](./GITHUB_RELEASE_CHECKLIST.md) are completed outside this offline sandbox:
1. **Live MySQL 8.0.44 Execution (`make test-mysql-docker`)**: Execute all 7 project builds, `84` functional assertions (including native MySQL execution of `sp_transfer_between_accounts` and `P04_T21`–`P04_T24`), and `14` `GET DIAGNOSTICS` negative constraint checks on a live MySQL 8.0.44 instance or via GitHub Actions CI.
2. **SQLFluff Linting (`make lint`)**: Run `pip install sqlfluff==3.0.7 && make lint` locally or in GitHub Actions CI.
3. **GitHub Actions CI Run**: Push to GitHub and confirm both jobs in [`.github/workflows/ci.yml`](./.github/workflows/ci.yml) succeed.
4. **Owner Confirmations (`Akshay Budarapu`)**: Confirm authority to publish under the MIT License, approve publishing aggregate redacted Q1 findings in Project 07 docs (while keeping all raw commercial files excluded via `.gitignore`), confirm author attribution, and replace `<your-username>` in [`LINKEDIN_PROJECT_DESCRIPTIONS.md`](./LINKEDIN_PROJECT_DESCRIPTIONS.md).

## 5. Privacy & Clean Artifact Confirmation
- **No Private Source Files Added**: All 8 restricted `.sql` files (`zero_cleandata.sql`, `myntra_*.sql`, `a06_order_jan.sql`, `a06_rrm.sql`), 25 commercial `.csv` files, and `Book2.xlsm` are excluded from the repository and ZIP archive.
- **No Credentials or Secrets Added**: Verified by Gate 2 across all `251` repository files (`0` findings).
- **No Generated Artifacts Added**: Verified by Gate 1 and `unzip -l` (`0` `__pycache__`, `.pyc`, `.sqlite`, `.tmp`, or `.log` files in the repository or `MySQL-Learning-Projects.zip`).


## 6. Final Independent Review Addendum (2026-11-29)

The final ZIP was extracted and reviewed independently after Part 5. The following checks were rerun against the actual repository contents:

| Check | Result |
| :--- | :--- |
| ZIP integrity and extraction | Passed; 251 archive entries, no ZIP corruption |
| `python3 -B tests/validate_repository.py` | Passed; all 6 gates |
| Privacy scan | Passed; 251 files, 10 rules, 0 findings |
| Static SQL audit | Passed; 43 SQL scripts |
| Relative Markdown links | Passed; 237/237 across 82 Markdown files |
| SQLite supplementary assertions | Passed; 84/84 |
| SQLite supplementary constraint checks | Passed; 14/14 |
| `bash -n tests/run_mysql_tests.sh` | Passed |

The Project 04 procedures were further hardened to use direct primary-key/unique-key `SELECT ... FOR UPDATE` locking reads rather than aggregate locking reads. Documentation was reconciled to the verified current totals.

**Not verified in this environment:** live MySQL 8.0.44 execution, SQLFluff, Docker disposable-container execution, GitHub Actions, and multi-session concurrency. These remain mandatory before describing the repository as fully release-verified. Owner confirmation of data publication rights, MIT licensing authority, and author attribution also remains outstanding.
