# Project 07: E-Commerce Order, Returns & Payment Gateway Reconciliation

## 1. Project Overview
This flagship data engineering case study transforms a fragmented 33-file e-commerce reporting archive (`myntra_orj.sql`, `myntra_orf.sql`, `myntra_orm.sql`, `myntra_order_init.sql`, `myntra_order_master.sql`, `a06_rrm.sql`, `order_master.csv`, 24 monthly CSVs across `Jan/`, `Feb/`, and `March/`, and the 9-sheet analytical workbook `Book2.xlsm`) into a normalized, indexed, privacy-safe MySQL 8.0 reconciliation warehouse (`proj07_ecommerce_reconciliation`).

## 2. Business Problem
Marketplace sellers face three operational and financial control problems:
1. **Multi-Report Schema Fragmentation**: Order creation (`Mdirect Order Report`, 46 cols), logistics & tax deductions (`Order Flow`, 147 cols), customer returns vs. courier RTOs (`MDirect_Returns_Report`, 36 cols), forward/reverse payment gateway payouts (`PG Forward/Reverse Settled/Unsettled`, 131–165 cols), and non-order commercial notes (`Non Order Settlement`, 7 cols) are exported as disconnected CSVs with conflicting delimiters (`;` in `order_master.csv` vs `,` in monthly files) and space-separated column headers (`order line id`).
2. **Unsettled Delivered Order Exposure**: Across Q1 2026, `2,339` forward order lines (`₹895,842.83` in seller product value) remained in `PG Forward Unsettled` status, requiring line-level reconciliation against `order_master`.
3. **High Return & RTO Attrition**: Across `951` March return events (`a06_rrm`), `719` were customer returns and `232` were courier RTOs, requiring root-cause categorization by article type and return reason.

## 3. Objectives
- Replace space-separated `MEDIUMTEXT`/`DOUBLE` wizard dump schemas with a 4-table InnoDB schema (`order_master`, `returns_report`, `pg_settlement_ledger`, `non_order_settlements`) enforcing `BIGINT` keys (`order_line_id`, `order_release_id`), `DATETIME` lifecycle timestamps, `DECIMAL(10,2)` financial fields, and `FOREIGN KEY` constraints.
- Translate all 6 analytical PivotTable zones of `Book2.xlsm` (`Order Analysis`, `Revenue Analysis`, `Product Analysis`, `Profitability Analysis`, `Returns Analysis`, `Time/SLA Analysis`) into pure MySQL 8.0 queries.
- Protect commercial confidentiality (restricted commercial seller identifiers, tax registration numbers, sensitive payment identifiers, and customer delivery pincodes) by excluding raw files via `.gitignore` and seeding 100% synthetic sample data (`seller_id = 90001`).

## 4. Technology Requirements
- **Database**: MySQL Server 8.0.44+ (`InnoDB`, `utf8mb4_0900_ai_ci`)

## 5. Database Architecture
| File | Responsibility |
| :--- | :--- |
| [`schema.sql`](./schema.sql) | Creates `proj07_ecommerce_reconciliation` and the 4 normalized warehouse tables (`order_master`, `returns_report`, `pg_settlement_ledger`, `non_order_settlements`). |
| [`sample_data.sql`](./sample_data.sql) | Seeds the synthetic public dataset covering every lifecycle state (`Settled`, `Unsettled`, `Returned & Reversed`, `RTO`, `Failed`). |
| [`indexes.sql`](./indexes.sql) | Creates `idx_om_created_on`, `idx_om_month_status_amt`, `idx_om_brand_article_amt`, and `idx_pg_line_flow_state`. |
| [`views.sql`](./views.sql) | Defines `vw_order_to_cash_reconciliation` joining order lines, returns, and forward/reverse PG entries. |
| [`stored_procedures.sql`](./stored_procedures.sql) | Defines `sp_flag_overdue_unsettled_orders(p_as_of_date, p_max_settlement_days)`. |
| [`analysis.sql`](./analysis.sql) | Complete MySQL 8.0 implementation of `Book2.xlsm` Zones 1–6 plus Order-to-Cash PG reconciliation. |
| [`tests/test_project.sql`](./tests/test_project.sql) | 10 functional & behavioral assertions (`T01`–`T10`). |

## 6. ER Diagram & Data Flow Architecture
```mermaid
flowchart TB
    subgraph Raw_Monthly_CSVs [Private Local Raw Archive - 25 CSVs & 7 SQL Dumps]
        OR[Mdirect Order Reports<br/>Jan: 1,123 / Feb: 1,471 / Mar: 2,656]
        OF[Order Flow Reports<br/>Jan: 1,057 / Feb: 1,389 / Mar: 2,520]
        RR[MDirect Returns Reports<br/>Jan: 468 / Feb: 481 / Mar: 951]
        PG[12 PG Forward & Reverse<br/>Settled / Unsettled CSVs]
        NOS[3 Non-Order Settlement CSVs]
    end

    subgraph Normalized_MySQL_Warehouse [proj07_ecommerce_reconciliation]
        OM[(order_master<br/>PK: order_line_id)]
        RRT[(returns_report<br/>FK: order_line_id)]
        PGL[(pg_settlement_ledger<br/>FK: order_line_id)]
        NOST[(non_order_settlements)]
        VW[[vw_order_to_cash_reconciliation]]
    end

    OR --> OF --> OM
    RR --> RRT
    PG --> PGL
    NOS --> NOST
    OM --> VW
    RRT --> VW
    PGL --> VW
```

## 7. Database Setup
```sql
SOURCE projects/07-ecommerce-payment-reconciliation/schema.sql;
SOURCE projects/07-ecommerce-payment-reconciliation/sample_data.sql;
SOURCE projects/07-ecommerce-payment-reconciliation/indexes.sql;
SOURCE projects/07-ecommerce-payment-reconciliation/views.sql;
SOURCE projects/07-ecommerce-payment-reconciliation/stored_procedures.sql;
```

## 8. Dataset Description
- **Public Synthetic Dataset**: `5` order lines (`₹2,945.00` total final amount), `2` return/RTO records, `4` forward/reverse PG settlement rows, and `3` non-order settlement notes (also exported in `datasets/synthetic/myntra_*_synthetic.csv`).
- **Private Full Archive Benchmarks Verified**: `5,250` raw order lines -> `4,966` post-cancellation order lines (`myntra_order_init`) -> `4,807` master order lines (`myntra_order_master` / `order_master.csv`) -> `4,609` workbook active lines (`Book2.xlsm`).

## 9. Important SQL Implementations
- **Single-View Order-to-Cash Reconciliation (`vw_order_to_cash_reconciliation`)**: Joins `order_master` (`1:0..1`) to `returns_report` and (`1:N`) to `pg_settlement_ledger`, pivoting `Forward Settled`, `Forward Unsettled`, and `Reverse Settled` amounts per `order_line_id` and automatically tagging delivered orders with zero forward settlement rows as `'UNSETTLED_DELIVERED_ORDER'`.

## 10. Analytical Questions Answered
1. How do monthly order volumes, realized revenues, and MoM growth rates evolve across Q1 2026?
2. Which brands (`Primary Brand A`, `Secondary Brand B`) and article types (`Tops`, `Jeans`, `Co-Ords`, `Shorts`, `Dresses`) drive total revenue and unit margins?
3. What percentage of orders result in customer returns vs. courier RTOs, and what are the primary customer return reasons?
4. What are the average packing, courier transit, and end-to-end order-to-delivery turnaround times?
5. Which delivered orders remain unsettled in the payment gateway, and what is the net cash payout after reverse return deductions?

## 11. Key Findings (Verified Across Full Q1 2026 Archive & Synthetic Suite)
- **Monthly Order & Revenue Growth (`myntra_order_master`, 4,807 rows, `₹2,199,330.00` gross final amount)**:
  - **January**: `1,009` lines (`915` completed), **`₹489,186.00`** gross (`₹439,800.00` completed).
  - **February**: `1,347` lines (`1,231` completed), **`₹644,863.00`** gross (**`+31.82%` MoM**).
  - **March**: `2,451` lines (`2,229` completed), **`₹1,065,281.00`** gross (**`+65.19%` MoM**).
- **Category Concentration**: `Primary Brand A Tops` alone generates **`3,623 / 4,807` order lines (`75.37%`)** and **`₹1,426,045.00` (`64.84%`)** of gross revenue, followed by `Primary Brand A Jeans` (`250` lines, `₹197,945.00`) and `Primary Brand A Co-Ords` (`212` lines, `₹151,096.00`).
- **Return Root Causes (`a06_rrm`, 951 March events = 719 Customer Returns + 232 RTOs)**: Fit and sizing complaints (`'I did not like the fit'` `237`, `'Size too big'` `97`, `'Size too small'` `72`, `'Size is different'` `8`) represent **`414 / 719` (`57.58%`)** of all customer returns.
- **Payment Gateway Settlement Exposure (15 Settlement CSVs)**:
  - Forward Settled: `3,485` rows (**`₹1,439,583.21`**) vs. Forward Unsettled: `2,339` rows (**`₹895,842.83`**).
  - Reverse Settled: `1,255` rows (**`₹575,193.68`**) vs. Reverse Unsettled: `659` rows (**`₹276,117.44`**).
  - Non-Order Settlements: `15` rows (**`₹-28,549.53`** net adjustment).
- **Fulfillment SLA (`Book2.xlsm` -> `master`)**: Average packing turnaround = **`3.29 days`**, average order-to-delivery turnaround = **`4.11 days`**.

## 12. Performance Considerations
- **Primary Key Clustered Organization (`order_line_id BIGINT`)**: Raw `myntra_order_master.sql` had zero indexes, forcing 4,807-row full table scans (`type = ALL`) on every join. Making `order_line_id` the InnoDB `PRIMARY KEY` and indexing `pg_settlement_ledger(order_line_id, flow_type, settlement_state, net_settled_amount)` turns the Order-to-Cash join into a fast clustered primary-key merge (`type = ref` + `Using index`).
- **Sargable Date Range Filtering**: `idx_om_created_on (created_on)` supports `WHERE created_on >= '2026-03-01' AND created_on < '2026-04-01'` index range scans.

## 13. Testing Instructions
Run `SOURCE projects/07-ecommerce-payment-reconciliation/tests/test_project.sql;` or `make test`.

## 14. Limitations
- Public repository tests run against the 5-order synthetic dataset (`seller_id = 90001`) so no proprietary seller transactions are exposed on GitHub.

## 15. Future Improvements
- Add an automated Python/MySQL ingestion script that normalizes incoming monthly PG Forward/Reverse CSVs (mapping all 165 columns into `pg_settlement_ledger`) and alerts on orders exceeding a 14-day settlement SLA.

**Author**: Akshay Budarapu
