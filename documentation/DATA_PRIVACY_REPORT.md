# Data Privacy, Confidentiality & Publication Governance Report

## 1. Executive Summary
Before preparing `MySQL-Learning-Projects` for public GitHub distribution and LinkedIn portfolio showcasing, every SQL dump (`69` files), CSV dataset (`25` files), and Excel workbook (`1` file, `Book2.xlsm`) in the source archive was audited for:
1. **Personally Identifiable Information (PII)** — private customer names, personal residential addresses, relatives' names, private phone numbers, email addresses, and delivery pincodes.
2. **Confidential Commercial & Financial Data** — restricted commercial seller identifiers, legal entity names, tax registration numbers (GSTINs), sensitive payment identifiers (bank UTR settlement references), tax invoice identifiers, courier tracking identifiers, and proprietary unit-level pricing/settlement records.
3. **Authentication & Infrastructure Secrets** — API keys, database credentials, private keys, and connection tokens.

**Important Privacy Policy**: This report and all repository documentation use **neutral category descriptions** (*restricted commercial source data*, *confidential marketplace records*, *private customer address records*, *sensitive payment identifiers*) so that the audit report itself never leaks or repeats any private or confidential values.

## 2. Complete 69-File SQL Archive & Dataset Privacy Classification

| Privacy Tier | Archive Files & Exact Count | Audit Finding (Neutral Description) | Public Repository Governance Decision |
| :--- | :--- | :--- | :--- |
| **Tier 1: Synthetic Classroom Practice Datasets (Publicly Safe)** | `a01` (`8` files: all except `a01_es.sql`), `a02` (`6` files), `a03` (`8` files: all except `a03_employee_salaries.sql`), `a04` (`10` files), `a05` (`5` files), `a06` (`14` files: all except `a06_order_jan.sql` and `a06_rrm.sql`), `zero` (`5` files: `zero_employee.sql`, `zero_employee_records.sql`, `zero_employees.sql`, `zero_employees_record.sql`, `zero_sales_data.sql`) (**56 SQL files**) | Small educational tables (`3` to `20` rows) using generic first names (`Amit`, `Neha`, `Rahul`), dummy phone strings (`9876543210`, `555-1234`), and synthetic `@gmail.com` / `@example.com` addresses. | **Included in public repository** (`learning-archive/original-sql-files/` and seeded across Projects 01–06). |
| **Tier 2: Public Open-Data Benchmarks (Publicly Safe)** | `a01_es.sql` (`10,291` rows), `a03_employee_salaries.sql` (`122` rows), `zero_customer_records.sql` (`9,999` rows) (**3 SQL files**) | Standard open-data benchmarks: anonymized public government payroll statistics (gender, grade, department, salary; no employee names) and the standard European bank customer churn benchmark dataset (fictitious customer IDs and surnames). | **Included in public repository** with data provenance attribution (`learning-archive/original-sql-files/` and `datasets/sanitized/`). |
| **Tier 5: MySQL System Schema Exports (Publicly Safe Reference)** | `sys_routines.sql`, `sys_sys_config.sql` (**2 SQL files**) | Standard MySQL 8.0 `sys` schema metadata dumps containing zero user or commercial data. | **Included in public repository** (`learning-archive/original-sql-files/`). |
| **Tier 3: Private Customer & Personal Address Records (Restricted — Excluded)** | `zero_cleandata.sql` (`2,094` rows) (**1 SQL file**) | Contains private personal records including individual names, relatives' names, and personal residential address records. Publishing individual names and residential addresses in a public GitHub portfolio poses personal privacy risks. | **Excluded from public repository** via `.gitignore`. Replaced in Project 06 and `datasets/synthetic/` with a **100% synthetic dataset** (`zero_cleandata_synthetic.csv`, `5` rows) that replicates the schema and formatting anomalies (leading commas, untrimmed spaces, mixed-case text, blank dates) using fictitious `SYNTHETIC` records. |
| **Tier 4: Restricted Commercial Marketplace Records (Restricted — Excluded)** | `myntra_order_init.sql`, `myntra_order_master.sql`, `myntra_orf.sql`, `myntra_orj.sql`, `myntra_orm.sql`, `a06_order_jan.sql`, `a06_rrm.sql` (**7 SQL files**), `order_master.csv`, all `24` monthly CSVs in `Jan/`, `Feb/`, `March/` (**25 CSV files**), and `Book2.xlsm` (**1 Excel workbook**) | Contains confidential commercial marketplace records for an active commercial seller account, including restricted commercial seller identifiers, proprietary brand and SKU data, customer delivery details, tax registration identifiers, sensitive payment identifiers (bank settlement references), tax invoice identifiers, courier tracking identifiers, and commercial settlement deductions. | **Strictly excluded from public GitHub distribution** via `.gitignore`. Replaced in `projects/07-ecommerce-payment-reconciliation/` and `datasets/synthetic/` with **100% synthetic sample datasets** (`myntra_order_master_synthetic.csv`, `myntra_returns_synthetic.csv`, `myntra_pg_settlement_synthetic.csv`) using synthetic IDs (`seller_id = 90001`, `SYNTHETIC_APPAREL_CO`, `SYN_BRAND_A`, `SYN-INV-0001`, `UTR-SYN-2026-0001`). |

### Archive SQL File Count Reconciliation
- **Publicly Safe SQL Dumps Preserved in `learning-archive/original-sql-files/`**: `56` (Tier 1) + `3` (Tier 2) + `2` (Tier 5) = **`61` `.sql` files**.
- **Restricted SQL Dumps Excluded via `.gitignore`**: `1` (Tier 3) + `7` (Tier 4) = **`8` `.sql` files**.
- **Total Original SQL Files Audited**: `61 + 8 =` **`69` `.sql` files** (plus `25` restricted `.csv` files and `1` restricted `.xlsm` workbook = **`95` total source archive files**).

## 3. Content-Based Automated Privacy Scanner (`tests/validate_repository.py`)
In addition to blocking restricted filenames and extensions, Gate 2 of `tests/validate_repository.py` scans the **full text content of every text file across the entire repository** — including `.md` (READMEs and documentation), `.sql`, `.csv`, `.py`, `.sh`, `.yml`, `.yaml`, `.example`, `.editorconfig`, `.sqlfluff`, `.gitignore`, `Makefile`, and `LICENSE` — against 12 privacy and security detection rules:
1. `RULE_01_RESTRICTED_SELLER_ID`: Restricted commercial seller identifiers and legal entity names.
2. `RULE_02_RESTRICTED_BRAND_ID`: Confidential commercial brand identifiers from restricted source files.
3. `RULE_03_REAL_BANK_UTR`: Real bank UTR settlement reference patterns.
4. `RULE_04_REAL_TAX_INVOICE`: Real marketplace tax invoice identifier patterns.
5. `RULE_05_REAL_COURIER_TRACKING`: Real courier tracking identifier patterns.
6. `RULE_06_PERSONAL_ADDRESS_RECORD`: Personal residential address fragments and individual names from restricted Tier 3 data.
7. `RULE_07_INDIAN_GSTIN`: Real 15-character Indian GSTIN tax registration numbers.
8. `RULE_08_PRIVATE_KEY_BLOCK`: PEM/RSA/OpenSSH private key headers.
9. `RULE_09_API_KEY_TOKEN`: Hardcoded API keys, bearer tokens, or cloud secret keys (`AKIA...`, `ghp_...`, `sk-...`).
10. `RULE_10_DB_PASSWORD_ASSIGNMENT`: Non-empty hardcoded database passwords in configuration or scripts.
11. `RULE_11_PRIVATE_EMAIL_DOMAIN`: Non-synthetic personal email addresses outside approved classroom domains (`@gmail.com`, `@gmil.com`, `@example.com`).
12. `RULE_12_RESTRICTED_ARCHIVE_PATH`: Accidental embedded dumps of restricted Tier 3 or Tier 4 records.

When a rule triggers, the scanner reports the **file path, line number, and rule ID/description** without printing the sensitive substring to standard output or CI logs.
