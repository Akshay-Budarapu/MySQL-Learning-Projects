# Database Design, Schemas, Data Dictionaries & ER Diagrams (`database-design/`)

## 1. Relational Database Design Principles Demonstrated in This Portfolio

1. **Entity & Attribute Identification**: Separating distinct business domains (`customers`, `restaurants`, `menu_items`, `orders`, `order_items`, `delivery_partners`, `accounts`, `merchants`, `transactions`) into dedicated tables with well-typed attributes.
2. **Primary Keys & Surrogate Keys**: Enforcing entity integrity via `PRIMARY KEY` (and `AUTO_INCREMENT` in `a06_*` and `zero_employees_record`).
3. **Foreign Keys & Referential Integrity Actions**:
   - **Restrict / No Action**: Default in `a03_o`, `a04_orders`, `a04_order_items` — prevents deleting a customer or product that is referenced by existing order records.
   - **Cascade (`ON DELETE CASCADE ON UPDATE CASCADE`)**: Demonstrated in `a05_orders`, `a05_order_items`, `a05_deliveries` — deleting an order automatically deletes its dependent line items and delivery tracker row.
   - **Set Null (`ON DELETE SET NULL ON UPDATE CASCADE`)**: Demonstrated in `a05_deliveries.partner_id` — deleting a delivery partner retains the historical delivery row while setting `partner_id = NULL`.
4. **Relationship Cardinality & Junction Tables**:
   - `1:N` relationships (`customers -> orders`, `departments -> employees`, `accounts -> transactions`).
   - `M:N` relationships resolved via **Junction Tables** (`orders <- order_items -> products` in `a03` and `a04`; `orders <- order_items -> menu_items` in `a02`).
   - Self-Referencing `1:N` relationships (`emp.manager_id -> emp.emp_id` in `a03_emp`, `a04_employee`, `a06_emp`; `customers.referral_id -> customers.customer_id` in `a02_customers`).
5. **Normalization (1NF, 2NF, 3NF) vs. Analytical Denormalization**:
   - Full normalization analysis is documented in [Module 18: Database Relationships and Normalization](../learning/18-database-design/README.md).

## 2. Contents of This Section

- **[Complete Data Dictionary (All 68 Tables)](./data-dictionaries/complete_data_dictionary.md)** — Exact column-by-column definitions for every table across `a01`, `a02`, `a03`, `a04`, `a05`, `a06`, `myntra`, `sys`, and `zero`.
- **[ER Diagrams & Cardinality Catalog](./er-diagrams/er_diagrams_all_projects.md)** — Maintainable Mermaid ER diagrams for all multi-table projects, explicitly distinguishing DDL-enforced foreign keys from inferred relationships.
- **[Consolidated Project Schemas (`schemas/`)](./schemas/consolidated_project_schemas.sql)** — Production-grade MySQL 8.0 DDL scripts with primary keys, foreign keys, and purposeful indexes.
