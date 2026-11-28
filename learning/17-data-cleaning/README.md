# Module 17: Data Cleaning with SQL (`zero_*` & `a06_users` Datasets)

## 1. Real Data Quality Defects Found in the Archive

The `zero` and `a06` schemas contain realistic data-cleaning challenges that every data analyst faces:

| Source File & Table | Verified Data Quality Issues Found | SQL Cleaning Technique Applied |
| :--- | :--- | :--- |
| **`zero_employee_records.sql`** (`20` rows, no Primary Key) | **13 duplicate rows** across 7 distinct employees (`Rahul` IT 4x, `Neha` HR 4x, `Karan` HR 4x, `Amit` IT 2x, `Amit` Finance 2x, `Pooja` Finance 2x, `Sneha` IT 2x). Note that `emp_id` differs across duplicates (`101, 105, 111, 117` are all `Rahul, IT, Delhi, 60000, 2022-03-15`). | Deduplicate into a new table `employee_records_cleaned` using `ROW_NUMBER() OVER (PARTITION BY emp_name, department, city, salary, joining_date ORDER BY emp_id)` keeping `row_num = 1` (retaining the 7 canonical records while preserving the raw table). |
| **`a06_users.sql`** (`6` rows, PK `user_id`) | Duplicate email addresses: `abc@gmail.com` (`user_id` 1 and 3) and `xyz@gmail.com` (`user_id` 2 and 5). | Identify duplicates via `GROUP BY email HAVING COUNT(*) > 1` and keep lowest `user_id` via self-join or `ROW_NUMBER()`. |
| **`zero_employees_record.sql`** (`8` rows, PK `emp_id`) | 1. Email typo: `'bobsmith123@gmil.com'` (`emp_id = 2`).<br>2. Corrupt negative phone strings (`'-4912'`, `'-3393'`, `'-3171'` on rows `3, 5, 7`), caused by Excel evaluating unquoted `555-5412` as subtraction (`555 - 5467 = -4912`) before CSV import!<br>3. Fallback placeholder salary `12000.00` on rows `3` and `6`. | Fix email domain with `REPLACE()`; flag or reconstruct corrupted phone numbers (`555` minus negative value or set to `NULL` if invalid); flag placeholder default salaries. |
| **`zero_cleandata.sql`** (`2,094` rows) | 1. Leading spaces in `Relative` (`' RAJESH KUMAR'`, `' SURESH VERMA'`).<br>2. Leading commas and repeated spaces in `Address` (`',  , FLAT 14 SECTOR 10...'`).<br>3. Concatenated `Built` strings (`'normalmedium'`).<br>4. Empty string `''` in `Date` instead of `NULL`. | Clean with `TRIM(BOTH ',' FROM TRIM(Address))`, `REGEXP_REPLACE(TRIM(Relative), ' +', ' ')`, and `STR_TO_DATE(NULLIF(TRIM(Date), ''), '%d-%m-%Y')`. |

## 2. Non-Destructive Cleaning Rule
Never overwrite the raw source table in place first. Always:
1. Keep the raw imported table (`zero_employee_records`) untouched for audit traceability.
2. Create a separate cleaned table (`zero_employee_records_cleaned`) or view with explicit constraints (`PRIMARY KEY`, `UNIQUE`, `NOT NULL`).
