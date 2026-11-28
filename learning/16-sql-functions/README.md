# Module 16: String, Numeric and Date Functions

## 1. Essential String Functions
- **`CONCAT(s1, s2, ...)`**: Concatenates strings (returns `NULL` if **any** argument is `NULL`).
- **`CONCAT_WS(separator, s1, s2, ...)`**: Concatenate **W**ith **S**eparator (safely skips `NULL` arguments without nullifying the result!).
- **`LENGTH(str)` vs. `CHAR_LENGTH(str)`**: `LENGTH()` returns **byte count** (a 3-byte UTF-8 Rupee symbol `₹` has `LENGTH = 3`), whereas `CHAR_LENGTH()` returns **character count** (`1`).
- **`UPPER(str)` / `LOWER(str)`**: Converts case for standardized comparisons.
- **`TRIM(str)` (`LTRIM`, `RTRIM`)**: Strips leading/trailing spaces (e.g., `' RAJESH KUMAR'` -> `'RAJESH KUMAR'` in `cleandata_staging`).
- **`REPLACE(str, from_str, to_str)`**: Replaces substrings (e.g., fixing `'bobsmith123@gmil.com'` -> `'bobsmith123@gmail.com'` in `zero_employees_record`).
- **`SUBSTRING(str, pos, len)` / `LEFT(str, len)` / `RIGHT(str, len)`**: Extracts parts of SKU codes or invoice references (`LEFT(myntra_sku_code, 4)` -> `'KTIE'`).

## 2. Essential Numeric Functions
- **`ROUND(x, d)`**: Rounds `x` to `d` decimal places.
- **`CEIL(x)` (`CEILING`) / `FLOOR(x)`**: Rounds up to the smallest integer $\ge x$ or down to the largest integer $\le x$.
- **`ABS(x)`**: Absolute value (useful when inspecting negative adjustments like `-5932.0` in non-order settlements).
- **`MOD(x, y)` (`x % y`)**: Remainder of `x` divided by `y`.

## 3. Essential Date & Time Functions
- **`CURDATE()` / `NOW()`**: Returns current date (`YYYY-MM-DD`) or current date and time (`YYYY-MM-DD HH:MM:SS`).
- **`YEAR(d)`, `MONTH(d)`, `DAY(d)`, `DAYNAME(d)`**: Extracts date components (replicates `Book2.xlsm`'s `Month`, `Days`, and `Days_name` columns from `created_on` in `myntra_order_master`).
- **`DATE_FORMAT(d, '%Y-%m')`**: Formats dates as custom strings (`'2026-03'`, `'March 2026'`).
- **`DATEDIFF(end_date, start_date)`**: Returns `end_date - start_date` in calendar **days** (replicates `Book2.xlsm`'s `order to delivery` and `packing_days` calculations!).
- **`TIMESTAMPDIFF(unit, start_dt, end_dt)`**: Returns difference in `HOUR`, `MINUTE`, `DAY`, `MONTH`, or `YEAR`.
- **`DATE_ADD(d, INTERVAL n DAY)` / `DATE_SUB(d, INTERVAL n DAY)`**: Adds or subtracts time intervals (e.g., computing `promised_delivery_date = DATE_ADD(created_on, INTERVAL 5 DAY)`).
