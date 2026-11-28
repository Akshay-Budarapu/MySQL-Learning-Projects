# MySQL & Relational Database Glossary

| Term | Category | Clear Technical Definition |
| :--- | :--- | :--- |
| **ACID** | Transactions | Atomicity, Consistency, Isolation, and Durability — the four guarantees ensuring database transactions execute reliably even during crashes or concurrent access. |
| **AUTO_INCREMENT** | Constraints | MySQL column attribute that automatically generates a sequential integer ID whenever a new row is inserted without an explicit value (used in `a06_customers`, `a06_orders`, `zero_employees_record`). |
| **Candidate Key** | Database Design | Any column (or minimal combination of columns) that uniquely identifies every row in a table. One candidate key is chosen as the Primary Key; others become Unique Keys. |
| **Cardinality** | Database Design | Watching the numerical relationship between rows of two entities (`1:1`, `1:N`, or `M:N`), or in query optimization, the number of distinct values in an indexed column. |
| **Clustered Index** | Indexing (InnoDB) | In MySQL InnoDB, the table data rows themselves are stored inside the leaf nodes of the `PRIMARY KEY` B-Tree index, making primary-key lookups the fastest access path. |
| **Composite Key / Index** | Indexing & Keys | A primary key or index defined across two or more columns (e.g., `(order_id, product_id)`), evaluated from left to right (the leftmost prefix rule). |
| **Correlated Subquery** | Querying | An inner subquery that references a column from the outer query and logically re-evaluates for each candidate outer row (e.g., finding employees earning above their own department's average). |
| **CTE (Common Table Expression)** | Querying | A named temporary result set defined with the `WITH` clause at the start of a query, improving readability and enabling recursion (`WITH RECURSIVE`). |
| **DDL (Data Definition Language)** | SQL Categories | Commands that define or modify database structures (`CREATE`, `ALTER`, `DROP`, `TRUNCATE`, `RENAME`). Auto-commits transactions in MySQL. |
| **DML (Data Manipulation Language)** | SQL Categories | Commands that insert, modify, or remove row data (`INSERT`, `UPDATE`, `DELETE`, `REPLACE`). Can be rolled back inside a transaction. |
| **DQL (Data Query Language)** | SQL Categories | The `SELECT` statement used to retrieve and compute result sets from one or more tables. |
| **DCL (Data Control Language)** | SQL Categories | Commands that manage user permissions and access control (`GRANT`, `REVOKE`). |
| **TCL (Transaction Control Language)** | SQL Categories | Commands that manage transaction boundaries (`START TRANSACTION`, `COMMIT`, `ROLLBACK`, `SAVEPOINT`). |
| **EXPLAIN** | Performance | MySQL diagnostic prefix (`EXPLAIN SELECT ...` or `EXPLAIN ANALYZE`) that displays the optimizer's execution plan, access type (`ALL`, `ref`, `range`, `const`), key chosen, and estimated rows examined. |
| **Fan-Out (Join Trap)** | Joins | Duplication of header-level metrics (such as `orders.total_amount`) when joining a parent table (`orders`) to one or more child tables (`order_items`, `deliveries`) without pre-aggregating. |
| **Foreign Key (FK)** | Constraints | A column or set of columns in a child table referencing the `PRIMARY KEY` (or `UNIQUE` key) of a parent table to enforce referential integrity. |
| **Junction (Bridge) Table** | Database Design | An intermediate table (such as `order_items`) that resolves a many-to-many (`M:N`) relationship between two entities (`orders` and `products`) into two `1:N` relationships. |
| **Normalization (1NF, 2NF, 3NF)** | Database Design | Progressive rules for organizing relational tables to eliminate repeating groups (1NF), partial key dependencies (2NF), and transitive non-key dependencies (3NF). |
| **NULL** | Data Types | A special marker representing an unknown, missing, or inapplicable value — distinct from zero (`0`) or an empty string (`''`). Requires `IS NULL` / `IS NOT NULL` rather than `=`. |
| **Primary Key (PK)** | Constraints | A column (or set of columns) that uniquely identifies each row in a table; implicitly `NOT NULL` and `UNIQUE`. |
| **Referential Integrity** | Constraints | The guarantee that every non-null foreign key value in a child table matches an existing primary key value in the referenced parent table. |
| **Sargable Predicate** | Performance | **S**earch **ARG**ument **ABLE** — a `WHERE` condition (like `created_on >= '2026-03-01' AND created_on < '2026-04-01'`) that allows MySQL to use an index range scan, as opposed to wrapping the indexed column in a function (`MONTH(created_on) = 3`). |
| **Window Function** | Analytical SQL | A function (`ROW_NUMBER()`, `RANK()`, `DENSE_RANK()`, `LAG()`, `LEAD()`, `SUM() OVER()`) that computes a value across a related window of rows without collapsing the output rows like `GROUP BY`. |
