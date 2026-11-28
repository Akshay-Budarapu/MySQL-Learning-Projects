# Module 18: Database Relationships and Normalization (1NF, 2NF, 3NF)

## 1. Relationship Cardinalities & How They Are Implemented in SQL
1. **One-to-One (`1:1`)**: One row in Table A corresponds to at most one row in Table B (e.g., `customer` to `kyc_profile`, implemented by making the child table's `customer_id` both its `PRIMARY KEY` and a `FOREIGN KEY` referencing `customers.customer_id`).
2. **One-to-Many (`1:N`)**: One parent row relates to many child rows (e.g., one `customer` places many `orders` in `a04_customers -> a04_orders`; one `restaurant` offers many `menu_items` in `a02_restaurants -> a02_menu_items`). Implemented by placing a `FOREIGN KEY` on the **"Many" (`N`)** side referencing the parent's `PRIMARY KEY`.
3. **Many-to-Many (`M:N`) & Junction Tables**: One order can contain multiple products, and one product can appear in multiple orders (`orders <-> products`). Relational databases resolve `M:N` relationships using a **Junction (Bridge) Table** (`order_items` in `a02`, `a03`, `a04`) holding foreign keys to both parent tables (`order_id` and `product_id`/`item_id`) plus intersection attributes (`quantity`, `price`, `discount`).

## 2. Database Normalization (`1NF -> 2NF -> 3NF`) & Controlled Denormalization
- **First Normal Form (1NF)**: Every column holds **atomic (indivisible)** values, and there are no repeating column groups (`item1, item2, item3`).
  - *Violation in Archive*: `zero_cleandata.Built` stores concatenated strings `'normalmedium'` instead of separate atomic attributes, and `Address` packs street, landmark, police station, district, and state into a single unparsed string.
- **Second Normal Form (2NF)**: Must be in 1NF, and every non-key attribute must depend on the **entire** composite primary key (no partial dependencies).
  - *Violation in Archive*: In `a05_order_items` (`item_id`, `order_id`, `product_name`, `price`, `quantity`), storing `product_name` and catalog `price` directly inside `order_items` without a separate `products` table causes redundant product data across orders (whereas `a04_order_items` + `a04_products` properly separates product attributes into `products`!).
- **Third Normal Form (3NF)**: Must be in 2NF, and no non-key column may transitively depend on another non-key column (`A -> B -> C`).
  - *Violation in Archive*: In `a01_es` (`Department`, `Department_Name`, `Division`, ...), `Department_Name` (`'Alcohol Beverage Services'`) depends functionally on `Department` (`'ABS'`), repeating the full string 10,291 times! Separating `departments(department_code PK, department_name)` achieves 3NF.
- **Controlled Denormalization**: In analytical data warehouses and reporting tables (like `myntra.order_master`), pre-joining `brand`, `article_type`, `order_month`, and `profit` into a single wide reporting table intentionally trades storage redundancy for fast single-table OLAP queries without expensive multi-table joins.

## 3. Mermaid ER Diagram: Normalized E-Commerce Schema (`a04`)
```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : "places (1:N)"
    ORDERS ||--|{ ORDER_ITEMS : "contains (1:N)"
    PRODUCTS ||--o{ ORDER_ITEMS : "ordered_in (1:N)"

    CUSTOMERS {
        int customer_id PK
        varchar name
        varchar city
        date signup_date
    }
    ORDERS {
        int order_id PK
        int customer_id FK
        date order_date
        decimal total_amount
    }
    PRODUCTS {
        int product_id PK
        varchar product_name
        decimal price
        varchar category
    }
    ORDER_ITEMS {
        int order_item_id PK
        int order_id FK
        int product_id FK
        int quantity
    }
```
