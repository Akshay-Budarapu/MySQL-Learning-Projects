# Project 03: E-Commerce Order Management, Historical Price Snapshots & Cascading Delivery Lifecycle

## 1. Project Overview
This project models and audits a multi-platform e-commerce and food delivery order system (`Swiggy` and `Zomato` order fulfillment) synthesized from schemas `a05`, `a06`, `a03`, and `a04`. In Part 3, it resolves a key database architecture question: **how to link `order_items` to a normalized `products` catalog while preserving immutable historical checkout prices**.

## 2. Business Problem & Architectural Decision (Hybrid Approach A + B)
In e-commerce databases, two naive approaches both fail in real production workloads:
- **Naive Denormalization (Raw `a05_order_items`)**: Storing only `product_name` and `price` as free text inside `order_items` without a `product_id` foreign key allows misspelled product names, prevents joining line items to catalog metadata, and allows deleting catalog products that have historical orders.
- **Naive Pure 3NF (Removing `price` from `order_items`)**: Relying solely on `products.unit_price` via join means that whenever a product's catalog price changes (`UPDATE products SET unit_price = 280.00 WHERE product_id = 1`), **every historical invoice and past revenue report retroactively changes**, violating accounting and tax law!
- **Our Implemented Engineering Architecture (Hybrid Approach A + B)**:
  1. `order_items` includes `product_id INT NOT NULL` enforcing `FOREIGN KEY (product_id) REFERENCES products (product_id) ON DELETE RESTRICT ON UPDATE CASCADE` (**Approach A**: strict catalog referential integrity and protection against deleting ordered products).
  2. `order_items` retains `product_name` and `price` as **immutable historical transaction snapshots** captured at checkout time (**Approach B**: historical revenue stays `₹2,790.00` even when `products.unit_price` is updated via `sp_update_catalog_product_price`).

## 3. Objectives
- Enforce `fk_order_items_product` (`ON DELETE RESTRICT ON UPDATE CASCADE`) alongside cascading order lifecycle keys (`ON DELETE CASCADE` on `orders -> order_items` and `orders -> deliveries`, and `ON DELETE SET NULL` on `delivery_partners -> deliveries`).
- Provide `vw_product_catalog_vs_snapshot` and `sp_update_catalog_product_price` to compare historical checkout snapshot revenue against current catalog pricing.
- Prevent cross-table order-vs-delivery status drift (`a06` orders `106, 110, 115`) via `trg_deliveries_sync_order_status`.

## 4. Technology Requirements
- **Database**: MySQL Server 8.0.44+ (`InnoDB`, `utf8mb4_0900_ai_ci`)

## 5. Database Architecture (Canonical Modular Execution Path)
| File | Responsibility |
| :--- | :--- |
| [`schema.sql`](./schema.sql) | Creates `proj03_ecommerce_orders`, core tables (`customers`, `products`, `delivery_partners`, `orders`, `order_items`, `deliveries`), and `a03`/`a06` audit staging tables. |
| [`sample_data.sql`](./sample_data.sql) | Populates all verified rows with `product_id` foreign keys mapped across all 13 `order_items`. |
| [`indexes.sql`](./indexes.sql) | Creates `idx_orders_platform_status`, `idx_order_items_product_price`, and `idx_a03_orders_customer`. |
| [`views.sql`](./views.sql) | Defines `vw_platform_fulfillment_summary`, `vw_product_catalog_vs_snapshot`, and `vw_order_delivery_status_conflicts`. |
| [`stored_procedures.sql`](./stored_procedures.sql) | Defines `trg_deliveries_sync_order_status` and `sp_update_catalog_product_price`. |
| [`analysis.sql`](./analysis.sql) | 5-section analytical query suite. |
| [`tests/test_project.sql`](./tests/test_project.sql) | 10 functional and behavioral assertions (`P03_T01`–`P03_T10`). |

## 6. ER Diagram & Relationship Explanation
```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : "places (ON DELETE CASCADE)"
    ORDERS ||--|{ ORDER_ITEMS : "contains (ON DELETE CASCADE)"
    PRODUCTS ||--o{ ORDER_ITEMS : "catalog_ref (ON DELETE RESTRICT)"
    ORDERS ||--o| DELIVERIES : "tracked_by (ON DELETE CASCADE)"
    DELIVERY_PARTNERS ||--o{ DELIVERIES : "assigned_to (ON DELETE SET NULL)"

    PRODUCTS {
        int product_id PK
        varchar product_name UK
        decimal unit_price
        tinyint is_active
    }
    ORDER_ITEMS {
        int item_id PK
        int order_id FK
        int product_id FK
        varchar product_name "Historical Snapshot"
        decimal price "Historical Snapshot"
        int quantity
    }
```

## 7. Database Setup (Canonical Execution Order)
```sql
SOURCE projects/03-ecommerce-order-management/schema.sql;
SOURCE projects/03-ecommerce-order-management/sample_data.sql;
SOURCE projects/03-ecommerce-order-management/indexes.sql;
SOURCE projects/03-ecommerce-order-management/views.sql;
SOURCE projects/03-ecommerce-order-management/stored_procedures.sql;
SOURCE projects/03-ecommerce-order-management/analysis.sql;
```

## 8. Dataset Description
- `customers` (13 rows), `products` (5 catalog products: `Pizza`, `Burger`, `Pasta`, `Sandwich`, `Fries`), `orders` (13 rows), `order_items` (13 rows), `delivery_partners` (15 rows), `deliveries` (13 rows), plus `a03` (16 rows) and `a06` (32 rows) audit staging tables.

## 9. Important SQL Implementations
- **Historical Price Snapshot vs. Current Catalog Drift (`vw_product_catalog_vs_snapshot`)**: Computes `SUM(oi.price * oi.quantity)` (immutable historical revenue) alongside `SUM((p.unit_price - oi.price) * oi.quantity)` (price drift variance after catalog repricing).

## 10. Analytical Questions Answered
1. What is the delivered, pending, and cancelled revenue across `Zomato` and `Swiggy`?
2. Which catalog products have been ordered across multiple orders, which catalog products have zero orders (`Fries`), and how does historical checkout revenue compare when catalog prices change?
3. Which customers in `a03` have never placed an order (avoiding the `NOT IN` + `NULL` failure)?
4. Which orders in `a06` have conflicting order header vs. delivery tracker states?

## 11. Key Findings (Verified)
- **Platform Revenue (`a05`)**: Total Delivered Revenue = **`₹2,790.00`** (`Zomato`: `4` orders, `₹1,440.00`; `Swiggy`: `3` orders, `₹1,350.00`).
- **Product Catalog Utilization**:
  - `Pizza` (`product_id = 1`): `5` orders, `8` units, **`₹2,000.00`** historical revenue.
  - `Burger` (`product_id = 2`): `4` orders, `7` units, **`₹1,050.00`** historical revenue.
  - `Pasta` (`product_id = 3`): `3` orders, `4` units, **`₹800.00`** historical revenue.
  - `Sandwich` (`product_id = 4`): `1` order, `2` units, **`₹240.00`** historical revenue.
  - `Fries` (`product_id = 5`): `0` orders, `0` units, **`₹0.00`** revenue.
- **Status Desynchronization (`a06`)**: 3 conflicts detected (`order_id 106, 110, 115`), including `order_id = 110` (`Cancelled` in `orders` yet `Delivered` in `deliveries`).

## 12. Performance Considerations
- `idx_order_items_product_price (product_id, quantity, price)` acts as a covering index for `vw_product_catalog_vs_snapshot`, allowing product aggregation directly from index pages.

## 13. Testing Instructions
Run `SOURCE projects/03-ecommerce-order-management/tests/test_project.sql;` or `make test` to execute all 10 assertions (`P03_T01`–`P03_T10`).

## 14. Limitations
- `a03` and `a06` tables are retained as explicit audit staging tables to preserve their intentional data anomalies (`NULL` foreign keys and status conflicts).

## 15. Future Improvements
- Add a `product_price_history` audit table populated via an `AFTER UPDATE` trigger on `products`.

**Author**: Akshay Budarapu
