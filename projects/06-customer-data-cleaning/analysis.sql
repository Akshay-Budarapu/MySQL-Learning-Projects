-- =============================================================================
-- Project 06: Data Cleaning and Bank Customer Churn Analysis - Analytical Queries
-- =============================================================================

USE proj06_data_cleaning_churn;

-- Section 1: Audit Duplicate Business Keys in Raw employee_records (20 rows -> 7 distinct employees)
SELECT
    emp_name,
    department,
    city,
    salary,
    joining_date,
    COUNT(*) AS duplicate_occurrences,
    MIN(emp_id) AS canonical_emp_id,
    GROUP_CONCAT(emp_id ORDER BY emp_id SEPARATOR ', ') AS all_raw_emp_ids
FROM employee_records
GROUP BY emp_name, department, city, salary, joining_date
HAVING COUNT(*) > 1
ORDER BY duplicate_occurrences DESC, canonical_emp_id ASC;

-- Section 2: Verify Cleaned Deduplicated Table (employee_records_cleaned - 7 rows)
SELECT * FROM employee_records_cleaned ORDER BY emp_id;  -- noqa: AM04

-- Section 3: Compare Raw vs Cleaned Contact & Hierarchy Fields in employees_record
SELECT
    r.emp_id,
    r.name,
    r.email AS raw_email,
    c.email AS cleaned_email,
    r.phone AS raw_phone,
    c.phone AS cleaned_phone,
    r.manager_id AS raw_manager_id,
    c.manager_id AS cleaned_manager_id,
    c.is_default_placeholder_salary
FROM employees_record AS r
INNER JOIN employees_record_cleaned AS c ON r.emp_id = c.emp_id
ORDER BY r.emp_id;

-- Section 4: Inspect Standardized Address & Date View (vw_cleandata_standardized)
SELECT * FROM vw_cleandata_standardized;  -- noqa: AM04

-- Section 5: Geographic Customer Churn & Balance Analysis
SELECT * FROM vw_geography_churn_kpis ORDER BY churn_rate_pct DESC;  -- noqa: AM04
