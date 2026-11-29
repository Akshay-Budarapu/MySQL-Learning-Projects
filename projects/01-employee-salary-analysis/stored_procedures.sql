-- =============================================================================
-- Project 01: Employee Management and Salary Analysis - Stored Procedures & Triggers
-- =============================================================================

USE proj01_employee_analysis;

DROP TRIGGER IF EXISTS trg_employees_salary_audit;
DROP PROCEDURE IF EXISTS sp_apply_department_merit_increase;

-- noqa: disable=PRS,LXR
DELIMITER $$

-- 1. AFTER UPDATE Trigger: Log all salary modifications automatically
CREATE TRIGGER trg_employees_salary_audit
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    IF OLD.salary <> NEW.salary THEN
        INSERT INTO salary_audit_log (emp_id, old_salary, new_salary)
        VALUES (NEW.emp_id, OLD.salary, NEW.salary);
    END IF;
END$$

-- 2. Stored Procedure: Apply a transactional percentage raise to a department with validation
CREATE PROCEDURE sp_apply_department_merit_increase(
    IN p_dept_id INT,
    IN p_pct_increase DECIMAL(5, 2)
)
BEGIN
    IF p_pct_increase <= 0 OR p_pct_increase > 50.00 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid merit increase percentage: must be between 0.01 and 50.00';
    END IF;

    START TRANSACTION;
    UPDATE employees
    SET salary = ROUND(salary * (1 + (p_pct_increase / 100.0)), 2)
    WHERE dept_id = p_dept_id;
    COMMIT;
END$$

DELIMITER ;
-- noqa: enable=PRS,LXR
