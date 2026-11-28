# Project 01: Employee Management, Organizational Hierarchy & Salary Analysis

## 1. Project Overview
This case study builds a normalized HR compensation and organizational hierarchy analytics database in MySQL 8.0, synthesizing the employee and payroll schemas from the archive (`a06_employees.sql`, `a06_departments.sql`, `a06_emp.sql`, `a06_dept.sql`, `a01_employee.sql`, `a03_employees.sql`, `a03_emp.sql`, `a04_employee.sql`, and the 10,291-row public-sector payroll benchmark `a01_es.sql`).

## 2. Business Problem
HR analytics and finance teams face three common data engineering problems when analyzing workforce compensation:
1. **Unconstrained Legacy Tables & Orphan Department Codes**: Raw HR exports (`a01_employee`, `a03_employees`, `a06_employees`) often lack primary keys and include employees assigned to newly created department IDs (`dept_id = 40` for `Arjun` and `Meera`) not yet registered in the master `departments` table (`10, 20, 30`). Using an `INNER JOIN` silently drops those employees from company payroll totals.
2. **Tied Salaries in Leaderboard Rankings**: Multiple employees share identical salaries (`Ravi` and `Priya` tied at `₹65,000.00` in IT; `Vikas` and `Anjali` tied at `₹80,000.00` in Finance). Naive `LIMIT/OFFSET` or `ROW_NUMBER()` queries produce arbitrary rankings or miss the true second-highest distinct salary.
3. **Multi-Level Reporting Hierarchies**: Managers and individual contributors reside in the same table (`emp_hierarchy`), requiring recursive traversal to map reporting depth and span of control.

## 3. Objectives
- Enforce entity and domain integrity using `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, and `CHECK (salary > 0)` constraints.
- Construct tie-safe departmental and company-wide salary rankings using `DENSE_RANK()`, `RANK()`, and `ROW_NUMBER()`.
- Implement a recursive Common Table Expression (`WITH RECURSIVE`) to generate the complete reporting chain (`CEO/VP -> Manager -> Lead -> Analyst`).
- Automate salary change auditing via an `AFTER UPDATE` trigger (`trg_employees_salary_audit`) and a transactional merit-increase procedure (`sp_apply_department_merit_increase`).

## 4. Technology Requirements
- **Database**: MySQL Server 8.0.44+ (`InnoDB`, `utf8mb4_0900_ai_ci`)
- **Required MySQL 8.0 Features**: Window Functions (`DENSE_RANK`, `AVG() OVER()`), Recursive CTEs (`WITH RECURSIVE`), enforced `CHECK` constraints (`MySQL 8.0.16+`).

## 5. Database Architecture
| File | Responsibility |
| :--- | :--- |
| [`schema.sql`](./schema.sql) | Creates `proj01_employee_analysis` and defines `departments`, `employees`, `dept_hierarchy`, `emp_hierarchy`, `public_salary_benchmark`, and `salary_audit_log`. |
| [`sample_data.sql`](./sample_data.sql) | Seeds the verified employee, department, hierarchy, and public benchmark records. |
| [`indexes.sql`](./indexes.sql) | Creates covering composite index `idx_employees_dept_salary (dept_id, salary DESC, emp_name)` and hierarchy lookup indexes. |
| [`views.sql`](./views.sql) | Defines `vw_department_compensation_summary` and `vw_employee_salary_rankings`. |
| [`stored_procedures.sql`](./stored_procedures.sql) | Defines `trg_employees_salary_audit` and `sp_apply_department_merit_increase`. |
| [`analysis.sql`](./analysis.sql) | Production analytical query suite across 6 sections. |
| [`tests/test_project.sql`](./tests/test_project.sql) | Executable assertion tests verifying row counts, rank logic, orphan detection, and self-FK integrity. |

## 6. ER Diagram & Relationship Explanation
```mermaid
erDiagram
    DEPARTMENTS ||--o{ EMPLOYEES : "maps_to (Left Join preserves dept_id=40)"
    DEPT_HIERARCHY ||--o{ EMP_HIERARCHY : "employs (Explicit FK)"
    EMP_HIERARCHY ||--o{ EMP_HIERARCHY : "manages (Explicit Self-FK manager_id)"
    EMPLOYEES ||--o{ SALARY_AUDIT_LOG : "audited_by (AFTER UPDATE Trigger)"

    DEPARTMENTS {
        int dept_id PK
        varchar dept_name UK
    }
    EMPLOYEES {
        int emp_id PK
        varchar emp_name
        int dept_id
        decimal salary
        date hire_date
    }
    DEPT_HIERARCHY {
        int dept_id PK
        varchar dept_name UK
    }
    EMP_HIERARCHY {
        int emp_id PK
        varchar emp_name
        decimal salary
        int dept_id FK
        int manager_id FK
        varchar email UK
    }
```

## 7. Database Setup
```sql
SOURCE projects/01-employee-salary-analysis/schema.sql;
SOURCE projects/01-employee-salary-analysis/sample_data.sql;
SOURCE projects/01-employee-salary-analysis/indexes.sql;
SOURCE projects/01-employee-salary-analysis/views.sql;
SOURCE projects/01-employee-salary-analysis/stored_procedures.sql;
```

## 8. Dataset Description
- **`employees` (12 rows) & `departments` (3 rows)**: Derived from `a06_employees.sql` and `a06_departments.sql`. Includes intentional salary ties (`65000.00`, `55000.00`, `80000.00`) and unmapped `dept_id = 40` (`emp_id 111, 112`).
- **`emp_hierarchy` (10 rows) & `dept_hierarchy` (5 rows)**: Derived from `a06_emp.sql` and `a06_dept.sql`. Models a 4-level reporting tree rooted at `Rahul` (`101`) and `Vikas` (`105`), with `dept_id = 5` (`Operations`) having zero employees.
- **`public_salary_benchmark`**: Schema-upgraded table (`DECIMAL(12,2)`) compatible with the full 10,291-row `learning-archive/original-sql-files/a01_es.sql` public payroll dataset.

## 9. Important SQL Implementations
- **Single-Pass Window Comparison (`vw_employee_salary_rankings`)**: Computes each employee's department rank and variance from their department's average salary in a single window pass (`e.salary - AVG(e.salary) OVER (PARTITION BY e.dept_id)`) without requiring a self-join or correlated subquery scan.
- **Recursive Hierarchy Traversal (`WITH RECURSIVE cte_org_chart`)**: Uses `manager_id IS NULL` as the anchor member and iteratively joins direct reports while building the breadcrumb string `reporting_path`.

## 10. Analytical Questions Answered
1. What are the headcount, total payroll, and average/min/max salaries per department (including unmapped departments)?
2. Who are the highest-paid employees in each department when ties are included?
3. What is the second-highest distinct salary across the organization?
4. Which employees earn strictly more than their own department's average salary?
5. What is the full multi-level reporting chain for every employee, and which departments currently have zero headcount?

## 11. Key Findings (Verified)
- **Department Payroll Breakdown (`employees`, 12 rows, `₹740,000.00` total payroll)**:
  - **Finance (`dept_id = 30`)**: 3 employees, highest average salary at **`₹76,666.67`**, top earners tied at `₹80,000.00` (`Vikas`, `Anjali`).
  - **HR (`dept_id = 20`)**: 3 employees, average salary **`₹60,000.00`**, top earner `Amit` (`₹70,000.00`).
  - **IT (`dept_id = 10`)**: 4 employees, average salary **`₹56,250.00`**, top earners tied at `₹65,000.00` (`Ravi`, `Priya`).
  - **Unmapped (`dept_id = 40`)**: 2 employees (`Arjun` `₹50,000.00`, `Meera` `₹55,000.00`; total **`₹105,000.00`** payroll that would be lost if queried via `INNER JOIN`).
- **Second-Highest Distinct Salary**: **`₹70,000.00`** (`Amit` in HR and `Rohit` in Finance).
- **Public Payroll Benchmark (`a01_es.sql`, 10,291 rows)**: Across 42 departments, average base salary is **`$90,312.17`** (range `$11,147.24` to `$292,000.00`).

## 12. Performance Considerations
- **Covering Index for Window Partitioning**: `idx_employees_dept_salary (dept_id, salary DESC, emp_name)` pre-sorts rows by `(dept_id, salary DESC)`, allowing MySQL 8.0 to evaluate `PARTITION BY dept_id ORDER BY salary DESC` via an ordered index scan without a separate `filesort` pass.
- **Window Function vs. Correlated Subquery**: Replacing `WHERE e1.salary > (SELECT AVG(e2.salary) FROM employees e2 WHERE e2.dept_id = e1.dept_id)` with `AVG(salary) OVER (PARTITION BY dept_id)` reduces table evaluation from $O(N \cdot M)$ repeated partition scans to a single pass.

## 13. Testing Instructions
Run `SOURCE projects/01-employee-salary-analysis/tests/test_project.sql;` in MySQL 8.0 (or execute `make test` from the repository root) to verify all 10 functional and behavioral assertions (`P01_T01`–`P01_T10`).

## 14. Limitations
- `employees` intentionally leaves `dept_id` without a strict foreign key so that `dept_id = 40` can be demonstrated as an orphan audit case; in a strict production schema, `dept_id = 40` must be inserted into `departments` first (as enforced in `emp_hierarchy` and `dept_hierarchy`).

## 15. Future Improvements
- Add effective-dated compensation history (`effective_from`, `effective_to`) to support historical point-in-time payroll queries and promotion velocity analysis.

**Author**: Akshay Budarapu
