-- Topic: Indexes and Query Optimization
-- Difficulty: Advanced
-- Purpose: Add composite covering indexes and rewrite non-sargable queries for index range scans.
-- Original Archive Reference: myntra_order_master.sql (4,807 rows, 0 indexes in original dump)
-- Provenance: Newly developed performance optimization script.

-- 1. Create purposeful indexes (explained in Module 19)
-- CREATE INDEX idx_om_created_on ON myntra_order_master (created_on);
-- CREATE INDEX idx_om_status_month ON myntra_order_master (order_status, order_month, final_amount);

-- 2. Verify index usage with EXPLAIN on sargable date range predicate
EXPLAIN
SELECT
    order_status,
    COUNT(*) AS order_count,
    ROUND(SUM(final_amount), 2) AS revenue
FROM myntra_order_master
WHERE
    created_on >= '2026-03-01 00:00:00'
    AND created_on < '2026-04-01 00:00:00'
GROUP BY order_status;
