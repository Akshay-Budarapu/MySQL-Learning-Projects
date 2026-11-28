# Module 14: Common Table Expressions (`WITH` & `WITH RECURSIVE`)

## 1. What is a CTE?
Introduced in **MySQL 8.0**, a **Common Table Expression (CTE)** is a named temporary result set defined using the `WITH` clause that exists for the duration of a single statement.
- **Why CTEs Are Better Than Nested Derived Tables**:
  1. **Top-to-Bottom Readability**: Complex multi-stage logic reads like a sequential pipeline (`step_1 -> step_2 -> final_select`) rather than an inside-out nested pyramid.
  2. **Reusability**: A single CTE can be referenced multiple times in the main query (e.g., joining department totals against individual rows).
  3. **Recursion (`WITH RECURSIVE`)**: Enables hierarchical tree traversal (org charts, referral chains) and calendar series generation in pure SQL.

## 2. Practical Applications on Archive Schemas
1. **Multi-CTE Financial Pipeline**: Pre-aggregating `a02_order_items` per order in `cte_item_totals` and comparing against `a02_orders.total_amount` to detect the 7 missing/mismatched order totals without fan-out.
2. **Recursive CTE (`WITH RECURSIVE`) on Employee Hierarchy (`a04_employee` / `a03_emp` / `a06_emp`)**: Traversing `manager_id -> emp_id` from the top manager (`manager_id IS NULL`) down through every management level (`hierarchy_level = 1, 2, 3`) and constructing the full reporting path (`'Raj Manager -> Amit Dev -> Rahul QA'`).
