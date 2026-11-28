# Module 03: SQL Data Types

## 1. Comprehensive MySQL 8.0 Data Type Guide

Choosing the exact data type improves storage efficiency, query indexing speed, and data integrity.

### A. Numeric Data Types

| Data Type | Storage | Range / Precision | Where & Why Used | Archive Example |
| :--- | :---: | :--- | :--- | :--- |
| **`INT`** | 4 bytes | `-2,147,483,648` to `2,147,483,647` | Standard integer IDs, quantities, headcount, prices without decimals. | `customer_id INT` in `a02_customers.sql` |
| **`BIGINT`** | 8 bytes | $\pm 9.22 \times 10^{18}$ | High-volume transaction or marketplace order line IDs exceeding 2.14 billion. | `order_release_id BIGINT` (`9017901818`), `order_line_id BIGINT` (`11018181072`) in `myntra_order_master.sql` |
| **`SMALLINT`** | 2 bytes | `-32,768` to `32,767` | Small integer ranges like student ages or year offsets. | `age SMALLINT` in `a01_students.sql` |
| **`BOOLEAN` / `TINYINT(1)`** | 1 byte | `0` (`FALSE`) to `1` (`TRUE`) (or `-128` to `127`) | Binary flags (`is_active`, `has_cr_card`, `exited`). In MySQL, `BOOLEAN` is an alias for `TINYINT(1)`. | Binary flags in `zero_customer_records.sql` |
| **`DECIMAL(p, s)`** | Variable | Exact fixed-point (`p` total digits, `s` decimals) | **Mandatory for currency, salaries, balances, and ratings** where rounding errors are unacceptable. | `balance DECIMAL(10,2)` in `a04_accounts.sql`, `rating DECIMAL(2,1)` in `a02_restaurants.sql` |
| **`FLOAT` / `DOUBLE`** | 4 / 8 bytes | Approximate IEEE-754 floating-point | Scientific measurements; **avoid for financial amounts** due to binary floating-point precision drift (`0.1 + 0.2 != 0.3`). | `Base_Salary DOUBLE` in `a01_es.sql` (auto-inferred by CSV import wizard; improved to `DECIMAL(12,2)` in our cleaned schema) |

### B. String Data Types

| Data Type | Storage & Behavior | Where & Why Used | Archive Example |
| :--- | :--- | :--- | :--- |
| **`CHAR(n)`** | Fixed-length string (`0` to `255` chars), right-padded with spaces | Fixed-length codes (ISO country codes `'IN'`, state codes, fixed hashes). | `ADDRESS CHAR(25)` in `a01_customers.sql` (note: variable-length addresses are better stored as `VARCHAR`) |
| **`VARCHAR(n)`** | Variable-length string (up to `65,535` bytes), stores only actual characters + 1–2 byte length prefix | Names, emails, cities, phone numbers, status strings that vary in length. | `name VARCHAR(50)` in `a02_customers.sql`, `variable VARCHAR(128)` in `sys_sys_config.sql` |
| **`TEXT` / `MEDIUMTEXT`** | Variable-length large text stored off-page (`TEXT` up to 64 KB; `MEDIUMTEXT` up to 16 MB) | Long descriptions, product reviews, JSON payloads. Cannot have a full-length B-Tree index without a prefix length. | `myntra_order_master.sql` uses `MEDIUMTEXT` from Workbench wizard defaults; improved to `VARCHAR` in normalized DDL. |
| **`ENUM('v1','v2',...)`** | 1–2 bytes integer index mapped to predefined string list | Columns with a strict, static set of allowed values (`'Pending'`, `'Delivered'`, `'Cancelled'`). | Demonstrated in `examples.sql` as an improvement over unconstrained `VARCHAR(20)` status columns. |

### C. Date & Time Data Types

| Data Type | Format & Range | Timezone Behavior | Archive Example |
| :--- | :--- | :--- | :--- |
| **`DATE`** | `'YYYY-MM-DD'` (`1000-01-01` to `9999-12-31`, 3 bytes) | Calendar date without time (birthdays, signup dates, daily order dates). | `signup_date DATE` in `a02_customers.sql`, `order_date DATE` in `a05_orders.sql` |
| **`TIME`** | `'HH:MM:SS'` (`-838:59:59` to `838:59:59`, 3 bytes) | Time of day or elapsed duration between two events. | Demonstrated in `examples.sql` for delivery shift windows |
| **`DATETIME`** | `'YYYY-MM-DD HH:MM:SS'` (`1000-01-01` to `9999-12-31`, 5–8 bytes) | Stores literal calendar date and time without timezone conversion. | `created_on DATETIME`, `packed_on DATETIME`, `delivered_on DATETIME` in `myntra_order_master.sql` |
| **`TIMESTAMP`** | `'YYYY-MM-DD HH:MM:SS'` (`1970-01-01 00:00:01` UTC to `2038-01-19 03:14:07` UTC, 4 bytes) | Converts from session timezone to UTC on storage and back on retrieval; supports automatic audit tracking. | `set_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` in `sys_sys_config.sql` |

### D. Understanding `NULL`
- `NULL` is **not** a data type — it is a special marker indicating an **unknown, missing, or inapplicable value**.
- `NULL` is different from `0` (numeric zero) and `''` (empty string).
- Any arithmetic (`500 - NULL`) or standard comparison (`discount = NULL`) involving `NULL` evaluates to `NULL` (`UNKNOWN`). Always use `IS NULL`, `IS NOT NULL`, `COALESCE()`, or `IFNULL()`.
