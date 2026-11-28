-- Module 02: MySQL Workbench & Environment Diagnostics
-- Target: MySQL 8.0+

-- 1. Check current active database, user, and connection port
SELECT
    DATABASE() AS current_database,
    USER() AS connected_user,
    @@hostname AS server_host,
    @@port AS server_port,
    @@sql_safe_updates AS safe_updates_enabled;

-- 2. Inspect tables and row counts in the active schema using INFORMATION_SCHEMA
SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    ENGINE,
    TABLE_ROWS AS estimated_rows,
    TABLE_COLLATION
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = DATABASE();
