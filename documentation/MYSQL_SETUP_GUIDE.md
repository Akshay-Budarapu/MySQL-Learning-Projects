# Complete MySQL 8.0 & MySQL Workbench Setup Guide (Windows / macOS / Linux)

## 1. Version Compatibility

All original database exports in this repository were generated with:
- **MySQL Server**: `8.0.44` (`Win64 (x86_64)`)
- **MySQL Dump Utility**: `mysqldump 10.13`
- **Character Set & Collation**: `utf8mb4` / `utf8mb4_0900_ai_ci`
- **Storage Engine**: `InnoDB`

> **Compatibility Note**: MySQL 8.0+ is required for full support of `utf8mb4_0900_ai_ci` collation, enforced `CHECK` constraints (`MySQL 8.0.16+`, used in `a01_sales.sql`), Common Table Expressions (`WITH` / `WITH RECURSIVE`), and Window Functions (`ROW_NUMBER()`, `RANK()`, `DENSE_RANK()`, `LAG()`, `LEAD()`). If importing into MySQL 5.7 or MariaDB, replace `utf8mb4_0900_ai_ci` with `utf8mb4_unicode_ci`.

## 2. Installing MySQL Server 8.0 & MySQL Workbench on Windows

1. **Download MySQL Installer**:
   - Download the **MySQL Installer for Windows** (`mysql-installer-community-8.0.xx.msi`) from the official MySQL Community Downloads page.
2. **Select Products**:
   - Choose **Custom** or **Full** setup and select:
     - `MySQL Server 8.0.x (x64)`
     - `MySQL Workbench 8.0.x (x64)`
     - `MySQL Shell 8.0.x (x64)`
3. **Configure MySQL Server**:
   - **Config Type**: `Development Computer`
   - **Connectivity**: TCP/IP Port `3306` (default)
   - **Authentication Method**: `Use Strong Password Encryption for Authentication (RECOMMENDED)`
   - **Accounts and Roles**: Set a strong `root` password and optionally add a local developer account (`dev_user` on `localhost`).
   - **Windows Service**: Configure MySQL80 as a Windows Service starting at system boot.

## 3. Safe Database Import Workflow (Preventing Accidental Table Overwrites)

Many original `.sql` files in `learning-archive/original-sql-files/` are table-level dumps containing `DROP TABLE IF EXISTS \`customers\`;` or `DROP TABLE IF EXISTS \`orders\`;`. Because multiple exercises use identical table names (`customers`, `orders`, `order_items`, `employees`), **never import all original `.sql` files into a single shared schema**.

### Recommended Schema Isolation Setup

Execute the following initialization script in MySQL Workbench or the MySQL CLI before importing original dumps:

```sql
-- Create isolated schemas matching the original archive databases
CREATE DATABASE IF NOT EXISTS a01_practice CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS a02_restaurant CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS a03_ecommerce CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS a04_banking CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS a05_delivery CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS a06_practice CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS zero_cleaning CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS myntra_reconciliation CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
```

### Mandatory Foreign-Key Import Order

When importing tables with explicit `FOREIGN KEY` constraints (`a03`, `a04`, `a05`), parent tables must be imported **before** child tables:

1. **Schema `a03`**:
   - Import `a03_customers.sql` -> `a03_products.sql` -> `a03_o.sql` -> `a03_orders.sql` -> `a03_order_items.sql`.
2. **Schema `a04`**:
   - E-commerce: Import `a04_customers.sql` -> `a04_products.sql` -> `a04_orders.sql` -> `a04_order_items.sql`.
   - Hierarchy: Import `a04_employees.sql` -> `a04_employee.sql`.
   - Banking: Import `a04_customer.sql` -> `a04_accounts.sql` -> `a04_merchants.sql` -> `a04_transactions.sql`.
3. **Schema `a05`**:
   - Import `a05_customers.sql` -> `a05_delivery_partners.sql` -> `a05_orders.sql` -> `a05_order_items.sql` -> `a05_deliveries.sql`.

## 4. Importing Semicolon-Delimited vs. Comma-Delimited CSV Files

- For standard comma-delimited CSV files (`datasets/synthetic/*.csv`):
  ```sql
  LOAD DATA LOCAL INFILE '/path/to/myntra_returns_synthetic.csv'
  INTO TABLE myntra_returns
  FIELDS TERMINATED BY ','
  ENCLOSED BY '"'
  LINES TERMINATED BY '\n'
  IGNORE 1 ROWS;
  ```
- For semicolon-delimited files (`order_master.csv` or `myntra_order_master_synthetic.csv`):
  ```sql
  LOAD DATA LOCAL INFILE '/path/to/order_master.csv'
  INTO TABLE order_master
  FIELDS TERMINATED BY ';'
  ENCLOSED BY '"'
  LINES TERMINATED BY '\n'
  IGNORE 1 ROWS;
  ```

## 6. Safe Local Test Execution (Protecting Existing Developer Databases)
Because every project `schema.sql` uses fixed schema names (`proj01_employee_analysis` through `proj07_ecommerce_reconciliation`) and `DROP TABLE IF EXISTS` statements within those schemas, `tests/run_mysql_tests.sh` enforces strict safety guardrails so it can never accidentally overwrite a developer's working databases:

1. **Recommended Isolated Execution (Disposable MySQL 8.0.44 Docker Container)**:
   ```bash
   make test-mysql-docker
   # Equivalent to: bash tests/run_mysql_tests.sh --docker-disposable
   ```
   This launches a temporary `mysql:8.0.44` container bound to `127.0.0.1:33306`, runs all 7 project builds, 84 functional assertions (including the 14 Project 04 transfer tests), and 14 live MySQL negative constraint checks (`tests/test_negative_constraints.sql`), and destroys the container via an `EXIT` trap even if a test fails.
2. **Direct Execution Against a Dedicated Test MySQL 8.0 Server**:
   ```bash
   ALLOW_DISPOSABLE_MYSQL_TEST=1 ALLOW_DESTRUCTIVE_CLEANUP=1 make test-mysql
   ```
   Without `ALLOW_DISPOSABLE_MYSQL_TEST=1`, `tests/run_mysql_tests.sh` aborts immediately before connecting. It also checks `INFORMATION_SCHEMA.SCHEMATA` before running and aborts if any `proj01_*`–`proj07_*` schema already exists unless `ALLOW_OVERWRITE_TEST_SCHEMAS=1` is explicitly provided.
