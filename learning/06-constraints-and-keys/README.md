# Module 06: Constraints and Keys

## 1. What Are Constraints?
Constraints are rules enforced by the MySQL engine at the column or table level to prevent invalid, inconsistent, or duplicate data from entering a database.

## 2. Complete Inventory of Constraints Demonstrated in the Archive

Unlike many SQL concepts that required supplementary scripts, **constraints and keys are directly demonstrated across the original SQL dumps**:

| Constraint / Key | Purpose | Original Archive File Demonstrating It | Exact DDL from Original Archive |
| :--- | :--- | :--- | :--- |
| **`PRIMARY KEY`** | Uniquely identifies each row (`NOT NULL` + `UNIQUE`). | `a01_customers.sql`, `a02_*.sql`, `a03_customers.sql`, `a04_*.sql`, `a05_*.sql` | `PRIMARY KEY (\`ID\`)` in `a01_customers.sql` |
| **`FOREIGN KEY` (Basic)** | Enforces referential integrity between child and parent tables. | `a03_o.sql`, `a04_orders.sql`, `a04_order_items.sql`, `a04_employee.sql` | `CONSTRAINT \`orders_ibfk_1\` FOREIGN KEY (\`customer_id\`) REFERENCES \`customers\` (\`customer_id\`)` in `a04_orders.sql` |
| **`FOREIGN KEY` (`ON DELETE CASCADE ON UPDATE CASCADE`)** | Automatically deletes or updates dependent child rows when the parent key is deleted or updated. | `a05_orders.sql`, `a05_order_items.sql`, `a05_deliveries.sql` | `CONSTRAINT \`deliveries_ibfk_1\` FOREIGN KEY (\`order_id\`) REFERENCES \`orders\` (\`order_id\`) ON DELETE CASCADE ON UPDATE CASCADE` in `a05_deliveries.sql` |
| **`FOREIGN KEY` (`ON DELETE SET NULL ON UPDATE CASCADE`)** | Sets the child foreign key column to `NULL` if the referenced delivery partner is deleted, preserving delivery history. | `a05_deliveries.sql` | `CONSTRAINT \`deliveries_ibfk_2\` FOREIGN KEY (\`partner_id\`) REFERENCES \`delivery_partners\` (\`partner_id\`) ON DELETE SET NULL ON UPDATE CASCADE` |
| **`UNIQUE`** | Prevents duplicate values in a non-primary-key column (allows multiple `NULL` values in MySQL). | `a01_students.sql` | `UNIQUE KEY \`name\` (\`name\`)` in `a01_students.sql` |
| **`NOT NULL`** | Rejects `NULL` values during `INSERT` or `UPDATE`. | `a01_customers.sql`, `a01_students.sql`, `zero_employees_record.sql` | `\`city\` varchar(20) NOT NULL` in `a01_students.sql` |
| **`DEFAULT`** | Provides an automatic fallback value when an `INSERT` omits the column. | `zero_employees_record.sql`, `sys_sys_config.sql` | `\`salary\` decimal(10,2) DEFAULT (12000.00)` in `zero_employees_record.sql` |
| **`CHECK`** | Validates that column values satisfy a Boolean expression (enforced in MySQL 8.0.16+). | `a01_sales.sql` | `CONSTRAINT \`sales_chk_1\` CHECK ((\`amount\` > 0))` in `a01_sales.sql` |
| **`AUTO_INCREMENT`** | Automatically generates sequential integer primary keys. | `a06_customers.sql`, `a06_orders.sql`, `a06_order_items.sql`, `a06_deliveries.sql`, `a06_delivery_partners.sql`, `zero_employees_record.sql` | `\`customer_id\` int NOT NULL AUTO_INCREMENT` in `a06_customers.sql` |

## 3. Additional Key Concepts (Composite Keys & Candidate Keys)
- **Candidate Key**: Any minimal attribute (or attribute set) that can uniquely identify a row — e.g., in an employee table, both `emp_id` and `email` (when `NOT NULL UNIQUE`) are candidate keys. One is chosen as the `PRIMARY KEY` (`emp_id`), and the other becomes an alternate `UNIQUE KEY` (`email`).
- **Composite Primary Key**: A primary key composed of two or more columns — e.g., `PRIMARY KEY (order_id, product_id)` on a junction table `order_items` so the same product cannot be listed twice as separate line items on the exact same order.
