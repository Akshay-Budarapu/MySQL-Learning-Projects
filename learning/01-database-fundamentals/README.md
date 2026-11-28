# Module 01: Database Fundamentals

## 1. Core Concepts

### What is Data?
**Data** refers to raw, unprocessed facts, figures, observations, or symbols recorded about entities and events — for example, an employee salary (`60000`), a restaurant name (`'Spice Hub'`), an order date (`'2023-05-01'`), or a delivery status (`'Delivered'`). Once organized, queried, and interpreted in context, data becomes **information** (such as *"IT has the highest average salary of ₹60,000 in `a01_employee`"*).

### What is a Database?
A **database** is an organized, persistent collection of structured data stored electronically so that it can be retrieved, updated, and managed efficiently.

### What is a DBMS vs. an RDBMS?
- **DBMS (Database Management System)**: System software that acts as an interface between users/applications and physical database storage (managing file I/O, backups, security, and concurrency). Examples of non-relational DBMSs include document stores (MongoDB) and key-value stores (Redis).
- **RDBMS (Relational Database Management System)**: A DBMS based on E. F. Codd's relational model, where data is organized into two-dimensional **tables** (relations) composed of **rows** (tuples/records) and **columns** (attributes/fields), and relationships between tables are enforced through **keys** (`PRIMARY KEY` and `FOREIGN KEY`). Examples include **MySQL**, PostgreSQL, Oracle Database, and Microsoft SQL Server.

### What is MySQL? SQL vs. MySQL
- **SQL (Structured Query Language)** is the standardized declarative programming language (ANSI/ISO SQL) used to define schemas, manipulate rows, and query relational databases.
- **MySQL** is an open-source **RDBMS software server** (originally developed by MySQL AB, now maintained by Oracle) that stores databases using pluggable storage engines (primarily **InnoDB**) and executes SQL statements.
- **Key Distinction for Interviews**: *SQL is the language; MySQL is the database engine that speaks SQL.*

| Dimension | SQL | MySQL |
| :--- | :--- | :--- |
| **Nature** | Declarative query language | Relational Database Management System (RDBMS) |
| **Role** | Writes instructions (`SELECT`, `INSERT`, `CREATE TABLE`) | Parses, optimizes, executes queries, and stores data on disk |
| **Standardization** | ANSI/ISO standard | Implements standard SQL plus MySQL-specific extensions (`AUTO_INCREMENT`, `ENUM`, `SHOW CREATE TABLE`) |

### Tables, Rows, Columns, and Schemas
- **Table (Relation)**: A structured entity collection (e.g., `customers`, `orders`, `products`).
- **Column (Attribute/Field)**: A vertical category of data with a defined data type and constraints (e.g., `customer_id INT NOT NULL`, `city VARCHAR(50)`).
- **Row (Record/Tuple)**: A single horizontal instance of the entity (e.g., `(1, 'Kajal', 'Ahmedabad', '9876543210', '2023-01-01', NULL)` in `a02_customers`).
- **Database Schema**: In MySQL, `SCHEMA` is synonymous with `DATABASE` (`CREATE SCHEMA` = `CREATE DATABASE`). It represents the logical namespace and structural blueprint (tables, data types, keys, views, routines) of a database.

### Database Keys & Basic Client-Server Architecture
- **Primary Key (PK)**: Uniquely identifies each row in a table (`customer_id` in `a02_customers`). Cannot be `NULL` or duplicated.
- **Foreign Key (FK)**: A column in one table referencing the `PRIMARY KEY` of another table (`customer_id` in `a05_orders` referencing `a05_customers.customer_id`).
- **Basic MySQL Architecture**:
  1. **Client Layer**: MySQL Workbench, MySQL CLI (`mysql`), or application drivers (JDBC/ODBC/Python connectors).
  2. **Server / SQL Layer**: Connection handling, SQL Parser, Query Optimizer, Execution Engine.
  3. **Storage Engine Layer**: **InnoDB** (default in MySQL 8.0; provides ACID transactions, row-level locking, clustered primary-key B-Tree storage, and foreign key enforcement).

## 2. Provenance in Original Archive vs. Supplementary Examples
- **Demonstrated in Original Archive**: Schemas `a01` through `a06`, `zero`, and `myntra` demonstrate relational tables, rows, columns, primary keys (`a01_customers`, `a02_*`), and foreign keys (`a03_o`, `a04_orders`, `a04_order_items`, `a05_*`).
- **Supplementary Example (`examples.sql`)**: Includes side-by-side metadata inspection queries (`SHOW DATABASES`, `SHOW TABLES`, `INFORMATION_SCHEMA.TABLES`) to explore the relational architecture.
