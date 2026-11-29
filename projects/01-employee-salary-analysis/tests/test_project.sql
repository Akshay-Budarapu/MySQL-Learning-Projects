-- =============================================================================
-- Project 01: Comprehensive Functional & Behavioral Test Suite (10 Assertions)
-- Tests schema, primary/foreign keys, views, window rankings, orphan detection,
-- trg_employees_salary_audit trigger behavior, and sp_apply_department_merit_increase.
-- =============================================================================

USE proj01_employee_analysis;

-- P01_T01: Verify baseline employees row count (12)
SELECT
    'P01_T01' AS test_id,
    '01-employee-salary-analysis' AS project,
    'Verify employees table contains 12 baseline rows' AS description,
    '12' AS expected_result,
    CAST(COUNT(*) AS CHAR) AS actual_result,
    CASE WHEN COUNT(*) = 12 THEN 'PASS' ELSE 'FAIL' END AS status
FROM employees;

-- P01_T02: Verify baseline total payroll across 12 employees (Rs. 740,000.00)
SELECT
    'P01_T02' AS test_id,
    '01-employee-salary-analysis' AS project,
    'Verify total baseline payroll across all 12 employees' AS description,
    '740000.00' AS expected_result,
    CAST(ROUND(SUM(salary), 2) AS CHAR) AS actual_result,
    CASE WHEN ROUND(SUM(salary), 2) = 740000.00 THEN 'PASS' ELSE 'FAIL' END AS status
FROM employees;

-- P01_T03: Verify second-highest distinct company salary via DENSE_RANK (Rs. 70,000.00)
WITH cte_rnk AS (
    SELECT
        salary,
        DENSE_RANK() OVER (ORDER BY salary DESC) AS dr
    FROM employees
)

SELECT
    'P01_T03' AS test_id,
    '01-employee-salary-analysis' AS project,
    'Verify second-highest distinct salary using DENSE_RANK' AS description,
    '70000.00' AS expected_result,
    CAST(ROUND(MAX(salary), 2) AS CHAR) AS actual_result,
    CASE WHEN ROUND(MAX(salary), 2) = 70000.00 THEN 'PASS' ELSE 'FAIL' END AS status
FROM cte_rnk WHERE dr = 2;

-- P01_T04: Verify unmapped department detection (dept_id = 40 has 2 employees)
SELECT
    'P01_T04' AS test_id,
    '01-employee-salary-analysis' AS project,
    'Verify LEFT JOIN detects 2 employees in unmapped dept_id 40' AS description,
    '2' AS expected_result,
    CAST(COUNT(*) AS CHAR) AS actual_result,
    CASE WHEN COUNT(*) = 2 THEN 'PASS' ELSE 'FAIL' END AS status
FROM employees AS e LEFT JOIN departments AS d ON e.dept_id = d.dept_id WHERE d.dept_id IS NULL;

-- P01_T05: Verify self-referencing FK integrity on emp_hierarchy (0 invalid manager_ids)
SELECT
    'P01_T05' AS test_id,
    '01-employee-salary-analysis' AS project,
    'Verify zero orphan manager_id references in emp_hierarchy' AS description,
    '0' AS expected_result,
    CAST(COUNT(*) AS CHAR) AS actual_result,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM emp_hierarchy AS e LEFT JOIN emp_hierarchy AS m ON e.manager_id = m.emp_id
WHERE e.manager_id IS NOT NULL AND m.emp_id IS NULL;

-- P01_T06: Verify recursive CTE hierarchy depth (max depth = 4 levels: Rahul -> Amit -> Neha -> Pooja)
WITH RECURSIVE cte_depth AS (
    SELECT
        emp_id,
        manager_id,
        1 AS lvl
    FROM emp_hierarchy WHERE manager_id IS NULL
    UNION ALL
    SELECT
        e.emp_id,
        e.manager_id,
        d.lvl + 1 AS lvl
    FROM emp_hierarchy AS e INNER JOIN cte_depth AS d ON e.manager_id = d.emp_id
)

SELECT
    'P01_T06' AS test_id,
    '01-employee-salary-analysis' AS project,
    'Verify recursive CTE traverses 4 management levels across 10 employees' AS description,
    '4' AS expected_result,
    CAST(MAX(lvl) AS CHAR) AS actual_result,
    CASE WHEN MAX(lvl) = 4 AND COUNT(*) = 10 THEN 'PASS' ELSE 'FAIL' END AS status
FROM cte_depth;

-- P01_T07: Verify vw_employee_salary_rankings view counts 6 employees earning above dept average
SELECT
    'P01_T07' AS test_id,
    '01-employee-salary-analysis' AS project,
    'Verify 6 employees earn strictly above their department average' AS description,
    '6' AS expected_result,
    CAST(COUNT(*) AS CHAR) AS actual_result,
    CASE WHEN COUNT(*) = 6 THEN 'PASS' ELSE 'FAIL' END AS status
FROM vw_employee_salary_rankings WHERE variance_from_dept_avg > 0;

-- P01_T08: Verify empty department detection in dept_hierarchy (Operations, dept_id = 5)
SELECT
    'P01_T08' AS test_id,
    '01-employee-salary-analysis' AS project,
    'Verify dept_id 5 (Operations) is detected with 0 employees' AS description,
    '5' AS expected_result,
    CAST(dh.dept_id AS CHAR) AS actual_result,
    CASE WHEN dh.dept_id = 5 THEN 'PASS' ELSE 'FAIL' END AS status
FROM dept_hierarchy AS dh LEFT JOIN emp_hierarchy AS eh ON dh.dept_id = eh.dept_id WHERE eh.emp_id IS NULL;

-- P01_T09: Behavioral Test of AFTER UPDATE Trigger (trg_employees_salary_audit)
-- Update emp_id = 101 salary from 50000.00 to 55000.00 and verify salary_audit_log captures the change
UPDATE employees SET salary = 55000.00 WHERE emp_id = 101;
SELECT
    'P01_T09' AS test_id,
    '01-employee-salary-analysis' AS project,
    'Behavioral test: trg_employees_salary_audit logs old and new salary on UPDATE' AS description,
    '50000.00->55000.00' AS expected_result,
    CONCAT(ROUND(MAX(old_salary), 2), '->', ROUND(MAX(new_salary), 2)) AS actual_result,
    CASE WHEN COUNT(*) = 1 AND MAX(old_salary) = 50000.00 AND MAX(new_salary) = 55000.00 THEN 'PASS' ELSE 'FAIL' END
        AS status
FROM salary_audit_log WHERE emp_id = 101;
-- Restore baseline state
UPDATE employees SET salary = 50000.00 WHERE emp_id = 101;
DELETE FROM salary_audit_log WHERE emp_id = 101;

-- P01_T10: Behavioral Test of Merit Increase Logic (10% raise on Dept 20 HR: 180000.00 -> 198000.00)
CALL sp_apply_department_merit_increase(20, 10.00);
SELECT
    'P01_T10' AS test_id,
    '01-employee-salary-analysis' AS project,
    'Behavioral test: sp_apply_department_merit_increase applies 10% raise to Dept 20' AS description,
    '198000.00' AS expected_result,
    CAST(ROUND(SUM(salary), 2) AS CHAR) AS actual_result,
    CASE WHEN ROUND(SUM(salary), 2) = 198000.00 THEN 'PASS' ELSE 'FAIL' END AS status
FROM employees WHERE dept_id = 20;
-- Restore baseline state for Dept 20
UPDATE employees SET salary = ROUND(salary / 1.10, 2) WHERE dept_id = 20;
DELETE FROM salary_audit_log WHERE emp_id IN (105, 106, 107);
