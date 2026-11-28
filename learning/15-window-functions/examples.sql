-- Module 15: Window Functions (Ranking, LAG/LEAD, FIRST_VALUE/LAST_VALUE, Running Totals & Moving Averages)
-- Target: MySQL 8.0+
-- Note: Newly developed supplementary queries verified against a06_employees, a06_students, and zero_sales_data

-- 1. Compare ROW_NUMBER(), RANK(), and DENSE_RANK() on a06_employees (12 rows, with salary ties at 65000 and 55000)
SELECT
    emp_id,
    emp_name,
    dept_id,
    salary,
    ROW_NUMBER() OVER (PARTITION BY dept_id ORDER BY salary DESC, emp_id ASC) AS row_num,
    RANK()       OVER (PARTITION BY dept_id ORDER BY salary DESC) AS rnk,
    DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS dense_rnk,
    FIRST_VALUE(emp_name) OVER (PARTITION BY dept_id ORDER BY salary DESC) AS highest_paid_in_dept,
    LAST_VALUE(emp_name)  OVER (
        PARTITION BY dept_id ORDER BY salary DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS lowest_paid_in_dept
FROM a06_employees
ORDER BY dept_id, salary DESC, emp_id;

-- 2. Running Total, 3-Sale Moving Average, and LAG/LEAD comparison on zero_sales_data (8 rows)
SELECT
    Sale_ID,
    Sale_Date,
    Region,
    Sales_Rep,
    Sales_Amount,
    LAG(Sales_Amount, 1)  OVER (ORDER BY Sale_Date, Sale_ID) AS prev_sale_amount,
    LEAD(Sales_Amount, 1) OVER (ORDER BY Sale_Date, Sale_ID) AS next_sale_amount,
    SUM(Sales_Amount) OVER (
        ORDER BY Sale_Date, Sale_ID
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_running_total,
    ROUND(
        AVG(Sales_Amount) OVER (
            ORDER BY Sale_Date, Sale_ID
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS moving_avg_3_sales
FROM zero_sales_data
ORDER BY Sale_Date, Sale_ID;
