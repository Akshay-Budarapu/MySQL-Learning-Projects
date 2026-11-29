-- =============================================================================
-- Project 06: Data Cleaning and Bank Customer Churn Analysis - Stored Procedures
-- =============================================================================

USE proj06_data_cleaning_churn;

DROP PROCEDURE IF EXISTS sp_rebuild_cleaned_tables;

-- noqa: disable=PRS,LXR
DELIMITER $$

-- Idempotent non-destructive data cleaning procedure that rebuilds all cleaned tables from raw staging
CREATE PROCEDURE sp_rebuild_cleaned_tables(
    OUT p_duplicates_removed INT,
    OUT p_emails_repaired INT,
    OUT p_phones_nulled INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    DELETE FROM employee_records_cleaned;
    INSERT INTO employee_records_cleaned (emp_id, emp_name, department, city, salary, joining_date)
    SELECT emp_id, emp_name, department, city, salary, joining_date
    FROM (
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
        FROM employee_records
    ) AS cte_dedup
    WHERE rn = 1;

    DELETE FROM employees_record_cleaned;
    INSERT INTO employees_record_cleaned
    SELECT
        emp_id,
        TRIM(name) AS name,
        LOWER(REPLACE(TRIM(email), '@gmil.com', '@gmail.com')) AS email,
        CASE WHEN phone LIKE '-%' THEN NULL ELSE TRIM(phone) END AS phone,
        TRIM(department) AS department,
        salary,
        CASE WHEN salary = 12000.00 THEN 1 ELSE 0 END AS is_default_placeholder_salary,
        CASE WHEN manager_id = emp_id THEN NULL ELSE manager_id END AS manager_id,
        hire_date
    FROM employees_record;

    DELETE FROM users_cleaned;
    INSERT INTO users_cleaned (user_id, email)
    SELECT user_id, email
    FROM (
        SELECT
            user_id,
            LOWER(TRIM(email)) AS email,
            ROW_NUMBER() OVER (PARTITION BY LOWER(TRIM(email)) ORDER BY user_id ASC) AS rn
        FROM users
    ) AS cte_u
    WHERE rn = 1;

    SELECT (SELECT COUNT(*) FROM employee_records) - (SELECT COUNT(*) FROM employee_records_cleaned)
    INTO p_duplicates_removed;

    SELECT COUNT(*) INTO p_emails_repaired
    FROM employees_record WHERE email LIKE '%@gmil.com';

    SELECT COUNT(*) INTO p_phones_nulled
    FROM employees_record WHERE phone LIKE '-%';

    COMMIT;
END$$

DELIMITER ;
-- noqa: enable=PRS,LXR
