-- Topic: String Functions
-- Difficulty: Intermediate
-- Purpose: Clean email typos ('@gmil.com') and extract username and domain components in zero_employees_record.
-- Original Archive Reference: zero_employees_record.sql (8 rows)
-- Provenance: Newly developed data standardization query verified against zero_employees_record.

SELECT
    emp_id,
    TRIM(name) AS employee_name,
    email AS original_email,
    REPLACE(LOWER(TRIM(email)), '@gmil.com', '@gmail.com') AS cleaned_email,
    SUBSTRING_INDEX(REPLACE(LOWER(TRIM(email)), '@gmil.com', '@gmail.com'), '@', 1) AS email_user,
    SUBSTRING_INDEX(REPLACE(LOWER(TRIM(email)), '@gmil.com', '@gmail.com'), '@', -1) AS email_domain
FROM zero_employees_record
ORDER BY emp_id;
