-- =============================================================================
-- Project 06: Comprehensive Functional & Behavioral Test Suite (10 Assertions)
-- Tests raw duplicate detection, deduplicated target counts, email typo repair,
-- corrupted phone remediation, self-manager cycle fix, placeholder salary flag,
-- users deduplication, cleandata view standardization, churn KPIs, and procedure.
-- =============================================================================

USE proj06_data_cleaning_churn;

-- P06_T01: Verify raw employee_records contains 20 rows while employee_records_cleaned contains 7 unique rows
SELECT
    'P06_T01' AS test_id,
    '06-customer-data-cleaning' AS project,
    'Verify deduplication reduces 20 raw employee_records rows to 7 canonical rows' AS description,
    '20|7' AS expected_result,
    CONCAT((SELECT COUNT(*) FROM employee_records), '|', COUNT(*)) AS actual_result,
    CASE WHEN (SELECT COUNT(*) FROM employee_records) = 20 AND COUNT(*) = 7 THEN 'PASS' ELSE 'FAIL' END AS status
FROM employee_records_cleaned;

-- P06_T02: Verify canonical lowest emp_id is retained for 4x duplicated Rahul (emp_id = 101)
SELECT
    'P06_T02' AS test_id,
    '06-customer-data-cleaning' AS project,
    'Verify lowest canonical emp_id (101) is retained for duplicated Rahul in IT' AS description,
    '101' AS expected_result,
    CAST(emp_id AS CHAR) AS actual_result,
    CASE WHEN emp_id = 101 THEN 'PASS' ELSE 'FAIL' END AS status
FROM employee_records_cleaned WHERE emp_name = 'Rahul' AND department = 'IT';

-- P06_T03: Verify email domain typo repair on Bob Smith (emp_id = 2: bobsmith123@gmil.com -> bobsmith123@gmail.com)
SELECT
    'P06_T03' AS test_id,
    '06-customer-data-cleaning' AS project,
    'Verify @gmil.com domain typo is repaired to bobsmith123@gmail.com' AS description,
    'bobsmith123@gmail.com' AS expected_result,
    email AS actual_result,
    CASE WHEN email = 'bobsmith123@gmail.com' THEN 'PASS' ELSE 'FAIL' END AS status
FROM employees_record_cleaned WHERE emp_id = 2;

-- P06_T04: Verify all 3 Excel subtraction-corrupted negative phone strings (-4912, -3393, -3171) are set to NULL
SELECT
    'P06_T04' AS test_id,
    '06-customer-data-cleaning' AS project,
    'Verify 3 corrupted negative phone numbers are safely nulled and 5 valid phones remain' AS description,
    '0|5' AS expected_result,
    CONCAT(SUM(CASE WHEN phone LIKE '-%' THEN 1 ELSE 0 END), '|', COUNT(phone)) AS actual_result,
    CASE WHEN SUM(CASE WHEN phone LIKE '-%' THEN 1 ELSE 0 END) = 0 AND COUNT(phone) = 5 THEN 'PASS' ELSE 'FAIL' END
        AS status
FROM employees_record_cleaned;

-- P06_T05: Verify self-referencing root manager loop on Alice Johnson (emp_id = 1) is resolved to NULL
SELECT
    'P06_T05' AS test_id,
    '06-customer-data-cleaning' AS project,
    'Verify self-manager cycle (emp_id=1, manager_id=1) is resolved to manager_id IS NULL' AS description,
    'NULL' AS expected_result,
    COALESCE(CAST(manager_id AS CHAR), 'NULL') AS actual_result,
    CASE WHEN manager_id IS NULL THEN 'PASS' ELSE 'FAIL' END AS status
FROM employees_record_cleaned WHERE emp_id = 1;

-- P06_T06: Verify default placeholder salary (12000.00) is flagged on 2 employees (Charlie Brown & Fiona Green)
SELECT
    'P06_T06' AS test_id,
    '06-customer-data-cleaning' AS project,
    'Verify 2 employees with default 12000.00 salary are flagged' AS description,
    '2' AS expected_result,
    CAST(SUM(is_default_placeholder_salary) AS CHAR) AS actual_result,
    CASE WHEN SUM(is_default_placeholder_salary) = 2 THEN 'PASS' ELSE 'FAIL' END AS status
FROM employees_record_cleaned;

-- P06_T07: Verify users email deduplication (6 raw rows -> 4 unique emails)
SELECT
    'P06_T07' AS test_id,
    '06-customer-data-cleaning' AS project,
    'Verify users table deduplicates from 6 rows to 4 unique emails' AS description,
    '6|4' AS expected_result,
    CONCAT((SELECT COUNT(*) FROM users), '|', COUNT(*)) AS actual_result,
    CASE WHEN (SELECT COUNT(*) FROM users) = 6 AND COUNT(*) = 4 THEN 'PASS' ELSE 'FAIL' END AS status
FROM users_cleaned;

-- P06_T08: Verify vw_cleandata_standardized trims leading spaces and normalizes body_build.
-- The test also verifies empty dates are converted to NULL.
SELECT
    'P06_T08' AS test_id,
    '06-customer-data-cleaning' AS project,
    'Verify vw_cleandata_standardized normalizes 5 rows with 3 valid dates and 2 NULL dates' AS description,
    '5|3|2' AS expected_result,
    CONCAT(COUNT(*), '|', COUNT(report_date), '|', SUM(CASE WHEN report_date IS NULL THEN 1 ELSE 0 END))
        AS actual_result,
    CASE WHEN COUNT(*) = 5 AND COUNT(report_date) = 3 THEN 'PASS' ELSE 'FAIL' END AS status
FROM vw_cleandata_standardized;

-- P06_T09: Verify vw_geography_churn_kpis aggregates across 3 countries (France, Germany, Spain)
SELECT
    'P06_T09' AS test_id,
    '06-customer-data-cleaning' AS project,
    'Verify vw_geography_churn_kpis covers 3 distinct geographies' AS description,
    '3' AS expected_result,
    CAST(COUNT(*) AS CHAR) AS actual_result,
    CASE WHEN COUNT(*) = 3 AND SUM(total_customers) >= 15 THEN 'PASS' ELSE 'FAIL' END AS status
FROM vw_geography_churn_kpis;

-- P06_T10: Behavioral Test of sp_rebuild_cleaned_tables() stored procedure
CALL sp_rebuild_cleaned_tables(@dups_rem, @emails_rep, @phones_null);
SELECT
    'P06_T10' AS test_id,
    '06-customer-data-cleaning' AS project,
    'Behavioral test: sp_rebuild_cleaned_tables reports 13 duplicates removed, 1 email fixed, 3 phones nulled'
        AS description,
    '13|1|3' AS expected_result,
    CONCAT(@dups_rem, '|', @emails_rep, '|', @phones_null) AS actual_result,
    CASE WHEN @dups_rem = 13 AND @emails_rep = 1 AND @phones_null = 3 THEN 'PASS' ELSE 'FAIL' END AS status;
