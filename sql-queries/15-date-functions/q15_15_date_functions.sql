-- Topic: Date and Time Functions
-- Difficulty: Intermediate
-- Purpose: Replicate Book2.xlsm's SLA turnaround metrics (packing_days, transit_days, order_to_delivery_days) in SQL.
-- Original Archive Reference: myntra_order_master.sql (4,807 rows) & Book2.xlsm ('master' worksheet)
-- Provenance: SQL implementation of Book2.xlsm SLA formulas verified against myntra_order_master.

SELECT
    order_month,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN delivered_on IS NOT NULL THEN 1 ELSE 0 END) AS delivered_orders,
    ROUND(AVG(DATEDIFF(packed_on, created_on)), 2) AS avg_packing_days,
    ROUND(AVG(DATEDIFF(shipped_on, packed_on)), 2) AS avg_handover_days,
    ROUND(AVG(DATEDIFF(delivered_on, shipped_on)), 2) AS avg_courier_transit_days,
    ROUND(AVG(DATEDIFF(delivered_on, created_on)), 2) AS avg_order_to_delivery_days
FROM myntra_order_master
WHERE order_status = 'C'
GROUP BY order_month
ORDER BY FIELD(order_month, 'January', 'February', 'March');
