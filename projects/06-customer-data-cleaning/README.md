# Project 06: Non-Destructive SQL Data Cleaning & Bank Customer Churn Analysis

## 1. Project Overview
Extracted from `zero_employee_records.sql`, `zero_employees_record.sql`, `a06_users.sql`, `zero_cleandata.sql`, and `zero_customer_records.sql`, this project implements a non-destructive data-cleaning pipeline that remediates four classic data ingestion defects while analyzing customer churn drivers across European retail banking cohorts (`France`, `Germany`, `Spain`).

## 2. Business Problem
1. **Duplicate Business Keys with Distinct Surrogate IDs (`zero_employee_records`)**: 20 imported rows contain only 7 distinct employees (`Rahul`, `Neha`, and `Karan` appear 4 times each under different `emp_id` values `101..120`). Because `emp_id` differs, `SELECT DISTINCT *` fails to deduplicate them.
2. **Spreadsheet-Corrupted Phone Numbers & Domain Typos (`zero_employees_record`)**: Unquoted phone numbers like `555-5467` were evaluated by Excel as subtraction (`=555-5467 -> -4912`, `-3393`, `-3171`) prior to database import, alongside email domain typos (`bobsmith123@gmil.com`) and a root manager self-loop (`emp_id = 1, manager_id = 1`).
3. **High Customer Churn in Specific Banking Geographies (`zero_customer_records`, 9,999 rows)**: Overall bank churn is `20.38%` (`2,038 / 9,999`), requiring multi-factor cohort segmentation to identify high-risk customer groups.

## 3. Objectives
- Preserve all raw tables (`employee_records`, `employees_record`, `users`, `cleandata_staging`) for audit provenance and build constraint-enforced target tables (`employee_records_cleaned`, `employees_record_cleaned`, `users_cleaned`) with `PRIMARY KEY` and `UNIQUE` constraints.
- Make the project 100% self-contained (`schema.sql` + `sample_data.sql` seed all tables including `customer_records`, fixing the Phase 1 standalone dependency gap).

## 4. Technology Requirements
- **Database**: MySQL Server 8.0.44+ (`InnoDB`, `utf8mb4_0900_ai_ci`)

## 5. Database Architecture
| File | Responsibility |
| :--- | :--- |
| [`schema.sql`](./schema.sql) | Creates `proj06_data_cleaning_churn`, raw staging tables, cleaned target tables (with `UNIQUE` business keys), and `customer_records`. |
| [`sample_data.sql`](./sample_data.sql) | Seeds the raw dirty tables, runs the non-destructive cleaning `INSERT ... SELECT` transformations, and seeds `customer_records`. |
| [`indexes.sql`](./indexes.sql) | Creates `idx_cust_geo_active_exited` and `idx_cust_prod_card_exited`. |
| [`views.sql`](./views.sql) | Defines `vw_cleandata_standardized` and `vw_geography_churn_kpis`. |
| [`stored_procedures.sql`](./stored_procedures.sql) | Defines `sp_run_data_quality_audit`. |
| [`analysis.sql`](./analysis.sql) | Queries auditing duplicates, comparing raw vs. cleaned records, and analyzing churn cohorts. |
| [`tests/test_project.sql`](./tests/test_project.sql) | 10 functional & behavioral assertions (`T01`–`T10`). |

## 6. ER Diagram & Data Cleaning Pipeline Flow
```mermaid
flowchart LR
    A[employee_records<br/>20 Raw Rows / No PK] -->|ROW_NUMBER PARTITION BY Business Key| B[employee_records_cleaned<br/>7 Unique Rows + PK + UNIQUE]
    C[employees_record<br/>8 Raw Rows / Typos & -Phones] -->|REPLACE + CASE Validation| D[employees_record_cleaned<br/>8 Standardized Rows + UNIQUE Email]
    E[users<br/>6 Raw Rows / Dup Emails] -->|ROW_NUMBER PARTITION BY Email| F[users_cleaned<br/>4 Unique Rows + UNIQUE Email]
```

## 7. Database Setup
```sql
SOURCE projects/06-customer-data-cleaning/schema.sql;
SOURCE projects/06-customer-data-cleaning/sample_data.sql;
SOURCE projects/06-customer-data-cleaning/indexes.sql;
SOURCE projects/06-customer-data-cleaning/views.sql;
SOURCE projects/06-customer-data-cleaning/stored_procedures.sql;
-- Optional: Load all 9,999 benchmark rows from the archive:
-- SOURCE learning-archive/original-sql-files/zero_customer_records.sql;
```

## 8. Dataset Description
- `employee_records` (`20` raw rows -> `7` cleaned), `employees_record` (`8` rows), `users` (`6` raw rows -> `4` cleaned), `cleandata_staging` (`5` synthetic rows matching `datasets/synthetic/zero_cleandata_synthetic.csv`), and `customer_records` (`15` seeded sample rows in `sample_data.sql`; `9,999` full benchmark rows in `learning-archive/original-sql-files/zero_customer_records.sql`).

## 9. Important SQL Implementations
- **Window Deduplication + Composite `UNIQUE KEY` (`employee_records_cleaned`)**: After keeping `rn = 1` via `ROW_NUMBER() OVER (PARTITION BY TRIM(emp_name), TRIM(department), TRIM(city), salary, joining_date ORDER BY emp_id ASC)`, adding `UNIQUE KEY uq_emp_business_key (emp_name, department, city, salary, joining_date)` permanently prevents duplicate business records from re-entering the table.

## 10. Analytical Questions Answered
1. Which employee records are duplicated across distinct `emp_id`s, and which canonical `emp_id` should be retained?
2. Which contact records suffer from domain typos, Excel formula phone corruption, or circular self-management?
3. How do we strip leading commas/whitespace and convert text dates (`DD-MM-YYYY`) into SQL `DATE` values on `cleandata`?
4. Across the 9,999-row bank churn dataset, how do churn rates vary by `Geography`, `Age`, `IsActiveMember`, and `NumOfProducts`?

## 11. Key Findings (Verified)
- **Data Cleaning Summary**:
  - `13` duplicate employee rows removed (`20 -> 7` rows in `employee_records_cleaned`).
  - `1` email domain typo repaired (`bobsmith123@gmil.com -> bobsmith123@gmail.com`), `3` negative phone numbers (`-4912`, `-3393`, `-3171`) safely nulled, and `1` self-manager cycle (`emp_id = 1`) resolved.
  - `2` duplicate user emails removed (`6 -> 4` unique emails in `users_cleaned`).
- **Full 9,999-Row Bank Customer Churn Findings (`zero_customer_records.sql`)**:
  - **Germany**: `2,509` customers, **`814` churned (`32.44%`)**, avg balance **`€119,730.12`**.
  - **Spain**: `2,476` customers, **`413` churned (`16.68%`)**, avg balance **`€61,843.11`**.
  - **France**: `5,014` customers, **`811` churned (`16.17%`)**, avg balance **`€62,092.64`**.

## 12. Performance Considerations
- `idx_cust_geo_active_exited (Geography, IsActiveMember, Exited, Balance, CreditScore)` acts as a covering index for geographic and membership churn aggregations across all 9,999 rows.

## 13. Testing Instructions
Run `SOURCE projects/06-customer-data-cleaning/tests/test_project.sql;` or `make test`.

## 14. Limitations
- Raw `zero_cleandata.sql` (2,094 rows) contains real residential addresses in Delhi and is excluded from public GitHub distribution in favor of `cleandata_staging` (`zero_cleandata_synthetic.csv`).

## 15. Future Improvements
- Add a `BEFORE INSERT` validation trigger on `employees_record_cleaned` rejecting phone numbers that do not match `^[0-9+()-]{7,20}$`.

**Author**: Akshay Budarapu
