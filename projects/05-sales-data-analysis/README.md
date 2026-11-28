# Project 05: Retail and Regional Sales Unit-Economics Analysis

## 1. Project Overview
Engineered from `zero_sales_data.sql`, `a01_store_sales.sql`, `a01_employee_sales.sql`, and `a01_products.sql`, this project implements a retail unit-economics analytics model measuring Gross Sales, Discounts, Net Revenue, Cost of Goods Sold (`COGS`), and Net Profit Margin across regions (`North`, `South`, `East`, `West`), categories (`Electronics`, `Furniture`, `Clothing`), sales representatives (`Rahul`, `Anita`, `Vikas`), and channels (`Online` vs `Offline`).

## 2. Business Problem
1. **Unconstrained Legacy Table (`store_sales`)**: In the raw `a01_store_sales.sql` dump, `order_id` was nullable and lacked a `PRIMARY KEY`, and `discount` used `NULL` to represent zero discount on 5 out of 8 rows (`orders 2, 3, 5, 6, 8`). Naive `order_amount - discount` expressions evaluate to `NULL`, erasing `₹154,000.00` (`72.99%`) of gross order volume!
2. **Revenue vs. Profitability Blind Spot**: Ranking product categories or sales representatives purely by gross revenue hides unit-cost differences (`Unit_Cost` vs `Unit_Price`) and discount erosion.

## 3. Objectives
- Enforce `PRIMARY KEY (order_id)` and `CHECK` constraints (`Unit_Price >= Unit_Cost`, `Quantity_Sold > 0`) in `schema.sql`.
- Build a reusable unit-economics view (`vw_sales_unit_economics`) that standardizes Net Revenue (`Sales_Amount - Discount`), COGS (`Quantity_Sold * Unit_Cost`), and Net Profit (`Net Revenue - COGS`).
- Use window frame clauses (`ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`) so running totals remain deterministic on dates with multiple transactions (`2024-01-08` and `2024-01-09`).

## 4. Technology Requirements
- **Database**: MySQL Server 8.0.44+ (`InnoDB`, `utf8mb4_0900_ai_ci`)

## 5. Database Architecture
| File | Responsibility |
| :--- | :--- |
| [`schema.sql`](./schema.sql) | Creates `proj05_sales_analytics` and defines `products`, `sales_data`, `store_sales` (with `PRIMARY KEY`), and `employee_sales`. |
| [`sample_data.sql`](./sample_data.sql) | Seeds all 43 rows across the 4 tables. |
| [`indexes.sql`](./indexes.sql) | Adds `idx_sales_data_date_id`, `idx_sales_data_cat_region`, and `idx_store_sales_loyalty_cat`. |
| [`views.sql`](./views.sql) | Defines `vw_sales_unit_economics`. |
| [`stored_procedures.sql`](./stored_procedures.sql) | Defines `sp_evaluate_sales_rep_promotions`. |
| [`analysis.sql`](./analysis.sql) | Analytical queries for category unit economics, sales rep scorecards, running totals, and loyalty tiers. |
| [`tests/test_project.sql`](./tests/test_project.sql) | 10 functional & behavioral assertions (`T01`–`T10`). |

## 6. ER Diagram & Relationship Explanation
```mermaid
erDiagram
    SALES_DATA {
        int Sale_ID PK
        date Sale_Date
        varchar Region
        varchar Sales_Rep
        varchar Product_Category
        int Quantity_Sold
        decimal Unit_Price
        decimal Unit_Cost
        decimal Sales_Amount
        decimal Discount
        varchar Customer_Type
        varchar Payment_Method
        varchar Sales_Channel
    }
    STORE_SALES {
        int order_id PK
        varchar customer_name
        varchar product_category
        decimal order_amount
        int quantity
        int order_year
        varchar region
        decimal discount
        varchar loyalty_status
    }
```

## 7. Database Setup
```sql
SOURCE projects/05-sales-data-analysis/schema.sql;
SOURCE projects/05-sales-data-analysis/sample_data.sql;
SOURCE projects/05-sales-data-analysis/indexes.sql;
SOURCE projects/05-sales-data-analysis/views.sql;
SOURCE projects/05-sales-data-analysis/stored_procedures.sql;
```

## 8. Dataset Description
- `sales_data` (`8` rows, `2024-01-05` to `2024-01-10`), `store_sales` (`8` rows, `2020`–`2024`), `employee_sales` (`8` rows), `products` (`19` rows).
- **Privacy Status**: Tier 1 Synthetic Classroom Data — safe for public release.

## 9. Important SQL Implementations
- **`ROWS` vs `RANGE` Window Frame**: Because `2024-01-08` (`Sale_ID 4, 5`) and `2024-01-09` (`Sale_ID 6, 7`) each contain 2 transactions, specifying `ORDER BY Sale_Date ASC, Sale_ID ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` prevents duplicate-date peer rows from being merged into a single step.

## 10. Analytical Questions Answered
1. How do Gross Sales, Discounts, Net Revenue, COGS, Net Profit, and Net Profit Margin % compare across `Electronics`, `Furniture`, and `Clothing`?
2. Which sales representative generates the highest net profit vs. gross revenue?
3. How do chronological running totals and 3-transaction moving averages evolve across the sales window?
4. What is the true net revenue across `Platinum`, `Gold`, and `Silver` loyalty tiers in `store_sales` once `NULL` discounts are handled safely?

## 11. Key Findings (Verified)
- **Category Unit-Economics (`sales_data`, 8 rows)**:
  - **Electronics**: Gross `₹242,000.00` | Discount `₹11,000.00` | Net Revenue `₹231,000.00` | COGS `₹181,000.00` | Net Profit **`₹50,000.00`** (`21.65%` margin).
  - **Clothing**: Gross `₹50,800.00` | Discount `₹2,400.00` | Net Revenue `₹48,400.00` | COGS `₹30,000.00` | Net Profit **`₹18,400.00`** (**`38.02%` margin** — more than double Electronics' margin percentage!).
  - **Furniture**: Gross `₹95,000.00` | Discount `₹5,500.00` | Net Revenue `₹89,500.00` | COGS `₹69,000.00` | Net Profit **`₹20,500.00`** (`22.91%` margin).
  - **Total Portfolio**: Gross **`₹387,800.00`**, Discounts **`₹18,900.00`**, Net Revenue **`₹368,900.00`**, COGS **`₹280,000.00`**, Net Profit **`₹88,900.00`** (`24.10%` overall net margin).
- **Store Sales NULL-Safe Net Revenue (`store_sales`, 8 rows)**: Gross `₹211,000.00` minus `₹9,000.00` discounts = **`₹202,000.00`** net revenue (`Gold` leads with `₹78,000.00`, followed by `Platinum` at `₹70,000.00` and `Silver` at `₹54,000.00`).

## 12. Performance Considerations
- `idx_sales_data_date_id (Sale_Date, Sale_ID)` provides pre-ordered access for the window frame `ORDER BY Sale_Date ASC, Sale_ID ASC`, avoiding an in-memory sort pass.

## 13. Testing Instructions
Run `SOURCE projects/05-sales-data-analysis/tests/test_project.sql;` or `make test`.

## 14. Limitations
- `store_sales` and `sales_data` aggregate at the category level (`Electronics`, `Clothing`, `Furniture`) rather than linking individual product SKUs from `products`.

## 15. Future Improvements
- Add a foreign key `product_id` linking `sales_data` line items directly to `products(product_id)` to track SKU-level inventory depletion (`in_stock`).

**Author**: Akshay Budarapu
