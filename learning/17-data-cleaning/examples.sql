-- Module 17: Data Cleaning with SQL - Verified Cleaning Pipeline on zero_* and a06_users
-- Target: MySQL 8.0+
-- Note: Preserves original tables and creates separate *_cleaned tables

-- 1. Detect exact business-key duplicates in zero_employee_records (20 rows -> 7 unique employees)
SELECT
    emp_name,
    department,
    city,
    salary,
    joining_date,
    COUNT(*) AS occurrence_count,
    MIN(emp_id) AS canonical_emp_id,
    GROUP_CONCAT(emp_id ORDER BY emp_id) AS all_duplicate_emp_ids
FROM zero_employee_records
GROUP BY emp_name, department, city, salary, joining_date
HAVING COUNT(*) > 1
ORDER BY occurrence_count DESC, canonical_emp_id;

-- 2. Create a separate deduplicated table without modifying the original zero_employee_records table
CREATE TABLE IF NOT EXISTS zero_employee_records_cleaned AS
WITH cte_dedup AS (
    SELECT
        emp_id,
        TRIM(emp_name) AS emp_name,
        TRIM(department) AS department,
        TRIM(city) AS city,
        salary,
        joining_date,
        ROW_NUMBER() OVER (
            PARTITION BY TRIM(emp_name), TRIM(department), TRIM(city), salary, joining_date
            ORDER BY emp_id ASC
        ) AS rn
    FROM zero_employee_records
)
SELECT
    emp_id,
    emp_name,
    department,
    city,
    salary,
    joining_date
FROM cte_dedup
WHERE rn = 1;

-- 3. Clean email typos, Excel subtraction-corrupted phone numbers, and self-manager cycles in zero_employees_record
SELECT
    emp_id,
    TRIM(name) AS clean_name,
    LOWER(REPLACE(TRIM(email), '@gmil.com', '@gmail.com')) AS clean_email,
    phone AS raw_phone,
    CASE
        WHEN phone LIKE '-%' THEN NULL -- Corrupted by Excel formula evaluation (e.g., =555-5467 -> -4912)
        ELSE TRIM(phone)
    END AS validated_phone,
    department,
    salary,
    CASE
        WHEN manager_id = emp_id THEN NULL -- Fix self-referencing root manager cycle (Alice Johnson emp_id=1, manager_id=1)
        ELSE manager_id
    END AS clean_manager_id,
    hire_date
FROM zero_employees_record
ORDER BY emp_id;
