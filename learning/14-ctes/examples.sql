-- Module 14: Common Table Expressions (WITH, Multiple CTEs, and WITH RECURSIVE)
-- Target: MySQL 8.0+
-- Note: Newly developed supplementary queries verified against a02, a03_emp, and a04_employee

-- 1. Multiple Chained CTEs: Reconcile header total_amount in a02_orders against line items in a02_order_items
WITH cte_line_totals AS (
    SELECT
        order_id,
        COUNT(*) AS line_count,
        SUM(quantity * price) AS gross_item_amount,
        SUM(COALESCE(discount, 0)) AS total_item_discount,
        SUM((quantity * price) - COALESCE(discount, 0)) AS computed_net_total
    FROM a02_order_items
    GROUP BY order_id
),
cte_order_comparison AS (
    SELECT
        o.order_id,
        o.customer_id,
        o.restaurant_id,
        o.total_amount AS header_total_amount,
        lt.computed_net_total,
        (o.total_amount - lt.computed_net_total) AS discrepancy
    FROM a02_orders o
    LEFT JOIN cte_line_totals lt ON o.order_id = lt.order_id
)
SELECT
    order_id,
    header_total_amount,
    computed_net_total,
    CASE
        WHEN header_total_amount IS NULL THEN 'Missing Header Total (Can Impute from Items)'
        WHEN discrepancy = 0 THEN 'Exact Match'
        ELSE 'Header vs Line Item Discrepancy'
    END AS audit_status
FROM cte_order_comparison
ORDER BY order_id;

-- 2. Recursive CTE: Full organizational hierarchy and reporting path on a04_employee (6 rows)
WITH RECURSIVE cte_org_chart AS (
    -- Anchor member: top-level manager (manager_id IS NULL)
    SELECT
        emp_id,
        emp_name,
        manager_id,
        1 AS org_level,
        CAST(emp_name AS CHAR(255)) AS reporting_path
    FROM a04_employee
    WHERE manager_id IS NULL

    UNION ALL

    -- Recursive member: direct reports at each subsequent level
    SELECT
        e.emp_id,
        e.emp_name,
        e.manager_id,
        oc.org_level + 1 AS org_level,
        CONCAT(oc.reporting_path, ' -> ', e.emp_name) AS reporting_path
    FROM a04_employee e
    INNER JOIN cte_org_chart oc ON e.manager_id = oc.emp_id
)
SELECT
    emp_id,
    emp_name,
    manager_id,
    org_level,
    reporting_path
FROM cte_org_chart
ORDER BY org_level, emp_id;
