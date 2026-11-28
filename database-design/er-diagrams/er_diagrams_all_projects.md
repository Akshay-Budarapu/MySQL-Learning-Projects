# Entity-Relationship (ER) Diagrams & Relationship Cardinality Catalog

> **Relationship Provenance Rule**: Every diagram below distinguishes between **Explicit Foreign Keys** (enforced via `CONSTRAINT ... FOREIGN KEY` in the original `.sql` dumps) and **Inferred Relationships** (identified via matching identifier columns and verified join keys in the data).

## 1. Project 01: Employee Management & Department Hierarchy (`a06_emp` + `a06_dept` & `a04_employee` + `a04_employees`)

- **Explicit FK (`a04_employee`)**: `employee.manager_id -> employees.emp_id` (`employee_ibfk_1`).
- **Inferred Relationships (`a06_emp` & `a06_dept`; `a06_employees` & `a06_departments`)**: `dept_id -> dept.dept_id` (`1:N`) and self-referencing `manager_id -> emp_id` (`1:N`).

```mermaid
erDiagram
    DEPT ||--o{ EMP : "employs (Inferred 1:N via dept_id)"
    EMP ||--o{ EMP : "manages (Inferred Self-FK via manager_id)"

    DEPT {
        int dept_id PK
        varchar dept_name
    }
    EMP {
        int emp_id PK
        varchar emp_name
        decimal salary
        int dept_id FK
        int manager_id FK
        varchar email
    }
```

## 2. Project 02: Restaurant and Food Delivery Database (`a02_*` — 6 Tables)

- **Relationship Status**: All 6 tables in `a02` define explicit `PRIMARY KEY`s (`customer_id`, `restaurant_id`, `item_id`, `order_id`, `order_item_id`, `partner_id`). Foreign keys were omitted in the original dump and are **Inferred** from 100% matching key values (`customer_id` 1–20, `restaurant_id` 101–120, `item_id` 1–20, `order_id` 1001–1020, `partner_id` 201–220, and self-referencing `referral_id` 1–10).

```mermaid
erDiagram
    CUSTOMERS ||--o{ CUSTOMERS : "refers (Inferred Self-FK referral_id)"
    CUSTOMERS ||--o{ ORDERS : "places (Inferred 1:N customer_id)"
    RESTAURANTS ||--o{ MENU_ITEMS : "offers (Inferred 1:N restaurant_id)"
    RESTAURANTS ||--o{ ORDERS : "fulfills (Inferred 1:N restaurant_id)"
    DELIVERY_PARTNERS ||--o{ ORDERS : "delivers (Inferred 1:N delivery_partner_id)"
    ORDERS ||--|{ ORDER_ITEMS : "contains (Inferred 1:N order_id)"
    MENU_ITEMS ||--o{ ORDER_ITEMS : "included_in (Inferred 1:N item_id)"

    CUSTOMERS {
        int customer_id PK
        varchar name
        varchar city
        varchar phone
        date signup_date
        int referral_id FK
    }
    RESTAURANTS {
        int restaurant_id PK
        varchar name
        varchar city
        decimal rating
        varchar cuisine
        date opening_date
    }
    MENU_ITEMS {
        int item_id PK
        int restaurant_id FK
        varchar item_name
        int price
        varchar category
        varchar availability
    }
    DELIVERY_PARTNERS {
        int partner_id PK
        varchar name
        varchar city
        decimal rating
        date joining_date
        varchar vehicle_type
    }
    ORDERS {
        int order_id PK
        int customer_id FK
        int restaurant_id FK
        date order_date
        int total_amount
        int delivery_partner_id FK
    }
    ORDER_ITEMS {
        int order_item_id PK
        int order_id FK
        int item_id FK
        int quantity
        int price
        int discount
    }
```

## 3. Project 03: E-Commerce Order & Delivery Management (`a04` & `a05` Explicit Foreign-Key Schemas)

- **Explicit Foreign Keys Verified in Original DDL**:
  1. In `a04`: `orders.customer_id -> customers.customer_id` (`orders_ibfk_1`), `order_items.order_id -> orders.order_id` (`order_items_ibfk_1`), and `order_items.product_id -> products.product_id` (`order_items_ibfk_2`).
  2. In `a05`: `orders.customer_id -> customers.customer_id` (`ON DELETE CASCADE ON UPDATE CASCADE`), `order_items.order_id -> orders.order_id` (`ON DELETE CASCADE ON UPDATE CASCADE`), `deliveries.order_id -> orders.order_id` (`ON DELETE CASCADE ON UPDATE CASCADE`), and `deliveries.partner_id -> delivery_partners.partner_id` (`ON DELETE SET NULL ON UPDATE CASCADE`).

```mermaid
erDiagram
    A05_CUSTOMERS ||--o{ A05_ORDERS : "places (Explicit FK ON DELETE CASCADE)"
    A05_ORDERS ||--|{ A05_ORDER_ITEMS : "contains (Explicit FK ON DELETE CASCADE)"
    A05_ORDERS ||--o| A05_DELIVERIES : "tracked_by (Explicit FK ON DELETE CASCADE)"
    A05_DELIVERY_PARTNERS ||--o{ A05_DELIVERIES : "assigned_to (Explicit FK ON DELETE SET NULL)"

    A05_CUSTOMERS {
        int customer_id PK
        varchar name
        varchar phone
        varchar city
    }
    A05_ORDERS {
        int order_id PK
        int customer_id FK
        varchar platform
        date order_date
        varchar status
    }
    A05_ORDER_ITEMS {
        int item_id PK
        int order_id FK
        varchar product_name
        decimal price
        int quantity
    }
    A05_DELIVERY_PARTNERS {
        int partner_id PK
        varchar name
        decimal rating
    }
    A05_DELIVERIES {
        int delivery_id PK
        int order_id FK
        int partner_id FK
        varchar delivery_status
    }
```

## 4. Project 04: Banking and Transaction Management (`a04_customer`, `a04_accounts`, `a04_merchants`, `a04_transactions`)

- **Inferred Relationships**: `accounts.customer_id -> customer.customer_id` (`1:N`), `transactions.account_id -> accounts.account_id` (`1:N`), and `transactions.merchant_id -> merchants.merchant_id` (`1:N` — with verified orphan `merchant_id = 204` on transactions `304` and `310`).

```mermaid
erDiagram
    CUSTOMER ||--o{ ACCOUNTS : "holds (Inferred 1:N customer_id)"
    ACCOUNTS ||--o{ TRANSACTIONS : "initiates (Inferred 1:N account_id)"
    MERCHANTS ||--o{ TRANSACTIONS : "receives (Inferred 1:N merchant_id)"

    CUSTOMER {
        int customer_id PK
        varchar customer_name
        varchar city
        varchar kyc_status
    }
    ACCOUNTS {
        int account_id PK
        int customer_id FK
        varchar account_type
        decimal balance
    }
    MERCHANTS {
        int merchant_id PK
        varchar merchant_name
    }
    TRANSACTIONS {
        int transaction_id PK
        int account_id FK
        int merchant_id FK
        decimal amount
        varchar transaction_type
        varchar payment_status
        date transaction_date
    }
```

## 5. Project 07: E-Commerce Order, Returns & Payment Reconciliation (`myntra` & Monthly Reports)

- **Inferred Marketplace Reconciliation Keys**:
  - `order_master.order_line_id` joins `1:0..1` to `returns_report.order_line_id` (`a06.rrm`) and `1:N` to `pg_forward_settled`, `pg_forward_unsettled`, `pg_reverse_settled`, and `pg_reverse_unsettled` on `(order_release_id, order_line_id)`.

```mermaid
erDiagram
    ORDER_MASTER ||--o| RETURNS_REPORT : "returned_in (Inferred via order_line_id)"
    ORDER_MASTER ||--o{ ORDER_FLOW : "tracked_in (Inferred via seller_order_id)"
    ORDER_MASTER ||--o{ PG_FORWARD_SETTLEMENTS : "settled_via (Inferred via order_line_id)"
    ORDER_MASTER ||--o{ PG_REVERSE_SETTLEMENTS : "debited_via (Inferred via order_line_id)"

    ORDER_MASTER {
        bigint order_line_id PK
        bigint order_release_id
        int seller_id
        datetime created_on
        varchar order_month
        varchar brand
        varchar article_type
        varchar order_status
        double final_amount
        int seller_price
        int gt_charges
    }
    RETURNS_REPORT {
        bigint order_line_id FK
        bigint order_id
        varchar myntra_sku_code
        varchar status
        varchar return_reason
        varchar return_status
        varchar is_refunded
    }
    PG_FORWARD_SETTLEMENTS {
        bigint order_release_id
        bigint order_line_id FK
        varchar settlement_status
        double seller_product_amount
        double igst_amount
        double tcs_amount
        double tds_amount
    }
    PG_REVERSE_SETTLEMENTS {
        bigint order_release_id
        bigint order_line_id FK
        varchar settlement_status
        double seller_product_amount
        varchar return_type
    }
```
