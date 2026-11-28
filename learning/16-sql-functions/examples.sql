-- Module 16: String, Numeric, and Date Functions
-- Target: MySQL 8.0+
-- Note: Newly developed supplementary queries verified against zero_employees_record and myntra_order_master

-- 1. String & Numeric functions on zero_employees_record
SELECT
    emp_id,
    UPPER(TRIM(name)) AS standardized_name,
    REPLACE(email, '@gmil.com', '@gmail.com') AS corrected_email,
    SUBSTRING_INDEX(REPLACE(email, '@gmil.com', '@gmail.com'), '@', -1) AS email_domain,
    CHAR_LENGTH(name) AS name_char_count,
    ROUND(salary / 12, 2) AS monthly_salary_rounded,
    CEIL(salary / 12) AS monthly_salary_ceil,
    FLOOR(salary / 12) AS monthly_salary_floor
FROM zero_employees_record
ORDER BY emp_id;

-- 2. Date functions replicating Book2.xlsm SLA columns (Month, Days, Days_name, packing_days, order_to_delivery)
-- on myntra_order_master
SELECT
    order_line_id,
    created_on,
    packed_on,
    delivered_on,
    MONTHNAME(created_on) AS order_month_name,
    DAY(created_on) AS order_day_of_month,
    DAYNAME(created_on) AS order_weekday,
    DATEDIFF(packed_on, created_on) AS packing_days,
    DATEDIFF(delivered_on, packed_on) AS transit_days,
    DATEDIFF(delivered_on, created_on) AS order_to_delivery_days,
    ROUND(TIMESTAMPDIFF(HOUR, created_on, delivered_on) / 24.0, 2) AS exact_delivery_days
FROM myntra_order_master
WHERE delivered_on IS NOT NULL
  AND packed_on IS NOT NULL
LIMIT 10;
