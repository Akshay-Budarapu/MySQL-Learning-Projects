# Module 20: Transactions (`ACID`, Isolation Levels) and Database Security

## 1. Transactions & ACID Properties
A **transaction** is a sequence of SQL operations treated as a single atomic unit of work (`START TRANSACTION`, `COMMIT`, `ROLLBACK`, `SAVEPOINT`).
- **Atomicity**: All statements inside the transaction succeed together, or none take effect (`ROLLBACK`).
- **Consistency**: The transaction moves the database from one valid state satisfying all constraints (`PRIMARY KEY`, `FOREIGN KEY`, `CHECK (balance >= 0)`) to another valid state.
- **Isolation**: Concurrent transactions do not interfere with each other's intermediate states.
- **Durability**: Once `COMMIT` returns success, changes are persisted to InnoDB's redo log on disk and survive power loss.

## 2. Transaction Isolation Levels in MySQL InnoDB

| Isolation Level | Dirty Read? | Non-Repeatable Read? | Phantom Read? | MySQL InnoDB Note |
| :--- | :---: | :---: | :---: | :--- |
| **`READ UNCOMMITTED`** | Possible | Possible | Possible | Reads uncommitted changes from other sessions; rarely safe. |
| **`READ COMMITTED`** | Prevented | Possible | Possible | Each `SELECT` sees a fresh snapshot of committed data as of that statement. |
| **`REPEATABLE READ`** *(MySQL Default)* | Prevented | Prevented | Prevented in InnoDB via MVCC + Next-Key Locks | Default in MySQL 8.0; consistent snapshot established at the first read in the transaction. |
| **`SERIALIZABLE`** | Prevented | Prevented | Prevented | Converts plain `SELECT`s into locking reads; highest isolation, lowest concurrency. |

## 3. Database Security, Least Privilege & SQL Injection Prevention
- **Principle of Least Privilege**: Application and analyst accounts should never connect as `root`. Grant only the specific permissions required on the specific schema (`GRANT SELECT, INSERT, UPDATE ON a04_banking.* TO 'app_service'@'127.0.0.1';`).
- **SQL Injection Prevention**:
  - **Vulnerable Dynamic String Concatenation**:
    `"SELECT * FROM users WHERE email = '" + userInput + "'"` (If `userInput` is `' OR '1'='1`, all rows are leaked!).
  - **Safe Parameterized Query / Prepared Statement**:
    `PREPARE stmt FROM 'SELECT user_id, email FROM a06_users WHERE email = ?';` separates the compiled SQL AST from the user parameter literal so user input can never alter SQL syntax.
