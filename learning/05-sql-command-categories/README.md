# Module 05: SQL Command Categories (`DDL`, `DML`, `DQL`, `DCL`, `TCL`)

## 1. The Five Standard SQL Command Categories

A common interview mistake is confusing data definition (`DDL`), data manipulation (`DML`), and data querying (`DQL`). Memorize this classification table:

| Category | Full Name | Commands | Purpose | Auto-Commit Behavior in MySQL |
| :--- | :--- | :--- | :--- | :--- |
| **1. DDL** | **Data Definition Language** | `CREATE`, `ALTER`, `DROP`, `TRUNCATE`, `RENAME` | Defines, alters, or removes database objects (schemas, tables, indexes, views). | **Auto-commits immediately**; cannot be undone with `ROLLBACK`. |
| **2. DML** | **Data Manipulation Language** | `INSERT`, `UPDATE`, `DELETE`, `REPLACE` | Inserts, modifies, or deletes data rows inside existing tables. | Respects active transactions (`START TRANSACTION` ... `COMMIT`/`ROLLBACK`). |
| **3. DQL** | **Data Query Language** | `SELECT` | Retrieves and computes result sets from one or more tables or views. | Read-only (unless using locking reads `SELECT ... FOR UPDATE`). |
| **4. DCL** | **Data Control Language** | `GRANT`, `REVOKE` | Controls user permissions and security privileges on database objects. | Takes effect immediately and auto-commits. |
| **5. TCL** | **Transaction Control Language** | `START TRANSACTION` (`BEGIN`), `COMMIT`, `ROLLBACK`, `SAVEPOINT`, `SET TRANSACTION` | Groups multiple DML statements into an atomic unit of work. | Explicitly commits or rolls back active transaction changes. |

## 2. Practical Scenarios from the Archive
1. **DDL in the Archive**: Every `.sql` dump in `a01_the.zip` begins with `DROP TABLE IF EXISTS ...;` and `CREATE TABLE ... (...);` (DDL).
2. **DML in the Archive**: Populating the tables uses `INSERT INTO ... VALUES (...);` (DML).
3. **DQL in Portfolio Projects**: Answering business questions like *"Which restaurant in `a02` generated the highest revenue?"* or *"Which orders in `a04_transactions` failed?"* uses `SELECT` (DQL).
4. **TCL in Banking (`a04_accounts` & `a04_transactions`)**: Moving ₹5,000 from Account `101` to Account `102` requires debiting `101`, crediting `102`, and logging a transaction inside a single `START TRANSACTION ... COMMIT` block (TCL).
5. **DCL in Production Readiness**: Creating a read-only reporting role (`GRANT SELECT ON myntra_reconciliation.* TO 'bi_analyst'@'localhost';`) prevents accidental table deletions (DCL).
