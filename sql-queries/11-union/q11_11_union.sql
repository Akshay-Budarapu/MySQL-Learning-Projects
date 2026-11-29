-- Topic: Set Operations (UNION ALL)
-- Difficulty: Intermediate
-- Purpose: Combine January (orj), February (orf), and March (orm) order tables into a unified Q1 summary.
-- Original Archive Reference: myntra_orj.sql (1057 rows), myntra_orf.sql (1389 rows), myntra_orm.sql (2520 rows)
-- Provenance: Reproduces the exact 4,966-row consolidation in myntra_order_init.sql.

SELECT
    '2026-01 (January)' AS period,
    COUNT(*) AS order_lines,
    ROUND(SUM(`final amount`), 2) AS gross_revenue  -- noqa: RF05
FROM myntra_orj
UNION ALL
SELECT
    '2026-02 (February)' AS period,
    COUNT(*) AS order_lines,
    ROUND(SUM(`final amount`), 2) AS gross_revenue  -- noqa: RF05
FROM myntra_orf
UNION ALL
SELECT
    '2026-03 (March)' AS period,
    COUNT(*) AS order_lines,
    ROUND(SUM(`final amount`), 2) AS gross_revenue  -- noqa: RF05
FROM myntra_orm;
