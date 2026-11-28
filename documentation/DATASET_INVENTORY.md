# Complete Dataset Inventory (25 CSV Files, 1 Excel Workbook & SQL Datasets)

## 1. Overview of Supplied Datasets

The source archive contains **25 CSV files** (totaling ~16.0 MB) and **1 macro-enabled Excel workbook (`Book2.xlsm`, 6.52 MB)**, alongside the table data embedded inside the 69 `.sql` dump files.

### Critical Format & Delimiter Findings

- **`order_master.csv` (Root directory)**: Uses a **semicolon (`;`) delimiter**, contains **4,807 data rows** and **43 columns**, and formats decimal numbers (`discount_percentage`, `profit`) using comma decimal separators in raw text or standard floats for `final_amount` / `total_mrp`. Importing `order_master.csv` with a default comma delimiter will corrupt all 43 columns.
- **Monthly CSV Files in `Jan/`, `Feb/`, and `March/` (24 files)**: All 24 monthly reporting files use a **standard comma (`,`) delimiter** with double-quoted string qualifiers.
- **Spelling Variations in Original Filenames**: The original archive contains inconsistent filename spellings across months (preserved verbatim in the private archive audit):
  - January: `MDirect_Returns_Report jan.csv`, `Mdirect Order Report Jan.csv`, `Non order Settelment Jan.csv`, `Order Flow Jan.csv`, `PG Forward Setteld.csv`, `PG Forward Unsetlled.csv`, `PG Reserve Unsettled.csv`, `PG Reverse Settled.csv`
  - February: `Mdirect Order Report Feb.csv`, `Mdirect_return_report Feb.csv`, `Non Order Settelment feb.csv`, `Order Flow Feb.csv`, `PG Forward Settled Feb.csv`, `PG Forward Unsettled Feb.csv`, `PG Reserve Unsettled Feb.csv`, `PG Reverse Settled Feb.csv`
  - March: `Mdirect Order Report March.csv`, `Mdirect_return_report March.csv`, `Non Order Settelment March.csv`, `Order Flow March.csv`, `PG Forward Unsettled March.csv`, `PG Reserve Unsettled March.csv`, `Pg Forward Settled March.csv`, `Pg reverse settled March.csv`
  - Notice too that `PG Reserve Unsettled*.csv` refers to **Reverse Unsettled** payment gateway records (spelled `Reserve` in the original filenames).

## 2. Complete CSV Inventory Table (25 Files)

| File Path | Delimiter | Data Rows | Columns | Empty / Null Cells | Exact Duplicate Rows | Associated Project |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| `Feb/Mdirect Order Report Feb.csv` | Comma (`,`) | 1,471 | 46 | 9,960 | 0 | Project 07 (Myntra Reconciliation) |
| `Feb/Mdirect_return_report Feb.csv` | Comma (`,`) | 481 | 36 | 5,030 | 0 | Project 07 (Myntra Reconciliation) |
| `Feb/Non Order Settelment feb.csv` | Comma (`,`) | 1 | 7 | 0 | 0 | Project 07 (Myntra Reconciliation) |
| `Feb/Order Flow Feb.csv` | Comma (`,`) | 1,389 | 147 | 121,221 | 0 | Project 07 (Myntra Reconciliation) |
| `Feb/PG Forward Settled Feb.csv` | Comma (`,`) | 899 | 165 | 15,250 | 0 | Project 07 (Myntra Reconciliation) |
| `Feb/PG Forward Unsettled Feb.csv` | Comma (`,`) | 571 | 134 | 13,425 | 0 | Project 07 (Myntra Reconciliation) |
| `Feb/PG Reserve Unsettled Feb.csv` | Comma (`,`) | 175 | 131 | 4,379 | 0 | Project 07 (Myntra Reconciliation) |
| `Feb/PG Reverse Settled Feb.csv` | Comma (`,`) | 299 | 162 | 5,470 | 0 | Project 07 (Myntra Reconciliation) |
| `Jan/MDirect_Returns_Report jan.csv` | Comma (`,`) | 468 | 36 | 4,901 | 0 | Project 07 (Myntra Reconciliation) |
| `Jan/Mdirect Order Report Jan.csv` | Comma (`,`) | 1,123 | 46 | 7,598 | 0 | Project 07 (Myntra Reconciliation) |
| `Jan/Non order Settelment Jan.csv` | Comma (`,`) | 8 | 7 | 0 | 0 | Project 07 (Myntra Reconciliation) |
| `Jan/Order Flow Jan.csv` | Comma (`,`) | 1,057 | 147 | 92,184 | 0 | Project 07 (Myntra Reconciliation) |
| `Jan/PG Forward Setteld.csv` | Comma (`,`) | 896 | 165 | 15,008 | 0 | Project 07 (Myntra Reconciliation) |
| `Jan/PG Forward Unsetlled.csv` | Comma (`,`) | 513 | 134 | 12,042 | 0 | Project 07 (Myntra Reconciliation) |
| `Jan/PG Reserve Unsettled.csv` | Comma (`,`) | 125 | 131 | 3,096 | 0 | Project 07 (Myntra Reconciliation) |
| `Jan/PG Reverse Settled.csv` | Comma (`,`) | 387 | 162 | 7,283 | 0 | Project 07 (Myntra Reconciliation) |
| `March/Mdirect Order Report March.csv` | Comma (`,`) | 2,656 | 46 | 18,056 | 0 | Project 07 (Myntra Reconciliation) |
| `March/Mdirect_return_report March.csv` | Comma (`,`) | 951 | 36 | 10,110 | 0 | Project 07 (Myntra Reconciliation) |
| `March/Non Order Settelment March.csv` | Comma (`,`) | 6 | 7 | 0 | 0 | Project 07 (Myntra Reconciliation) |
| `March/Order Flow March.csv` | Comma (`,`) | 2,520 | 147 | 220,231 | 0 | Project 07 (Myntra Reconciliation) |
| `March/PG Forward Unsettled March.csv` | Comma (`,`) | 1,255 | 134 | 29,511 | 0 | Project 07 (Myntra Reconciliation) |
| `March/PG Reserve Unsettled March.csv` | Comma (`,`) | 359 | 131 | 9,280 | 0 | Project 07 (Myntra Reconciliation) |
| `March/Pg Forward Settled March.csv` | Comma (`,`) | 1,690 | 165 | 28,138 | 0 | Project 07 (Myntra Reconciliation) |
| `March/Pg reverse settled March.csv` | Comma (`,`) | 569 | 162 | 10,801 | 0 | Project 07 (Myntra Reconciliation) |
| `order_master.csv` | Semicolon (`;`) | 4,807 | 43 | 17,145 | 0 | Project 07 (Myntra Reconciliation) |

## 3. Dataset Family Breakdown & Schema Mapping (Project 07)

All 25 CSV datasets belong to **Project 07: E-Commerce Order, Returns and Payment Reconciliation (Myntra Marketplace)**:

1. **Master Consolidated Order Dataset (`order_master.csv` — 4,807 rows, 43 columns, `;` delimiter)**:
   - Maps 1:1 to `myntra_order_master.sql` (`myntra.order_master`).
   - Monthly breakdown: January (`1,009` rows), February (`1,347` rows), March (`2,451` rows).
   - Order status breakdown: `C` (Completed/Delivered: `4,375`), `F` (Failed/Cancelled post-processing: `341`), `RTO` (Return to Origin: `91`).
   - Financial totals: `SUM(final_amount) = ₹2,199,330.00`, `SUM(seller_price) = ₹1,868,515.00`, `SUM(gt_charges) = ₹330,815.00`.
2. **Monthly Raw MDirect Order Reports (`Mdirect Order Report *.csv` — 46 columns, `,` delimiter)**:
   - January: `1,123` rows (`final amount` = ₹549,174.00; `total mrp` = ₹2,612,877.00; `seller price` = ₹468,017.00).
   - February: `1,471` rows (`final amount` = ₹709,632.00; `total mrp` = ₹2,982,129.00; `seller price` = ₹605,583.00).
   - March: `2,656` rows (`final amount` = ₹1,159,480.00; `total mrp` = ₹4,704,544.00; `seller price` = ₹981,308.00).
   - Total raw order lines across Q1 2026: **5,250 rows** (₹2,418,286.00 gross final amount before pre-dispatch cancellations).
   - Filtering out pre-dispatch cancelled lines yields the exact row counts loaded into `myntra_orj.sql` (`1,057` rows), `myntra_orf.sql` (`1,389` rows), and `myntra_orm.sql` / `a06_order_jan.sql` (`2,520` rows), which sum to `myntra_order_init.sql` (`4,966` rows).
3. **Monthly MDirect Returns Reports (`MDirect_Returns_Report *.csv` — 36 columns, `,` delimiter)**:
   - January: `468` rows | February: `481` rows | March: `951` rows (loaded into `a06_rrm.sql`).
   - Total Q1 return & RTO log entries: **1,900 rows**.
   - Key fields: `order_line_id`, `order_id` (`order_release_id`), `myntra_sku_code`, `seller_sku_code`, `brand`, `status` (`Return` vs `RTO`), `return_reason`, `return_status` (`DLS`, `RL`), `is_refunded`.
4. **Monthly Order Flow Reports (`Order Flow *.csv` — 147 columns, `,` delimiter)**:
   - January: `1,057` rows (`seller_paid_amount` = ₹439,325.03) | February: `1,389` rows (`seller_paid_amount` = ₹569,457.92) | March: `2,520` rows (`seller_paid_amount` = ₹929,061.07).
   - Total Q1 Order Flow lines: **4,966 rows** (₹1,937,844.02 cumulative `seller_paid_amount`).
   - Links order lifecycle dates (`order_date`, `packing_date`, `promised_delivery_date`, `actual_delivery_date`) with tax (`igst_amount`, `cgst_amount`, `sgst_amount`, `tcs_*`), commission, logistics deductions, and forward/reverse bank UTR numbers.
5. **Payment Gateway (PG) Forward & Reverse Settled / Unsettled Reports (12 files — 131 to 165 columns)**:
   - **PG Forward Settled** (165 cols): Jan (`896` rows, ₹423,191.68 `seller_product_amount`), Feb (`899` rows, ₹366,911.14), Mar (`1,690` rows, ₹649,480.39).
   - **PG Forward Unsettled** (134 cols): Jan (`513` rows, ₹194,528.67), Feb (`571` rows, ₹237,671.16), Mar (`1,255` rows, ₹463,643.00).
   - **PG Reverse Settled** (162 cols): Jan (`387` rows, ₹198,793.09), Feb (`299` rows, ₹139,559.15), Mar (`569` rows, ₹236,841.44).
   - **PG Reserve [Reverse] Unsettled** (131 cols): Jan (`125` rows, ₹54,788.05), Feb (`175` rows, ₹76,683.37), Mar (`359` rows, ₹144,646.02).
6. **Non-Order Settlement Reports (`Non order Settelment *.csv` — 7 columns, `,` delimiter)**:
   - January: `8` rows (Net `Settlement_Amount` = ₹-54,780.00) | February: `1` row (₹-5,932.00) | March: `6` rows (₹+32,162.47).
   - Captures commercial debit/credit notes (`PDN` / `PCN` invoice references) and bank `UTR` numbers.

## 4. Excel Workbook Inventory (`Book2.xlsm`)

- **File**: `Book2.xlsm` (6,516,422 bytes; includes `xl/vbaProject.bin` macro binary — **macros were never executed**, and the workbook was inspected strictly via XML structure streaming).
- **Worksheets (9 total, all visible)**:
  1. `master` (`A1:AJ4629`, 4,609 data rows): Cleaned order line table with derived SLA columns (`Month`, `Days`, `Days_name`, `created on`, `packed on`, `delivered on`, `order to delivery`, `packing_days`, `deliverys_day`) and summary KPI formulas in `AG5:AJ16` (`COUNT(J:J) = 4,609`, `Order Delivered = 3,567`, `Order Exchanged = 163`, `Order Cancelled = 175`, `AVG(order to delivery) = 4.11 days`, `AVG(packing_days) = 3.29 days`, `SUM(Customer Paid) = ₹2,070,118.92`, `SUMIF(Net Profit > 0) = ₹1,145,645.33`, `AVG(Customer Paid) = ₹449.15`).
  2. `Book1` (`A1:CP71`, 71 rows): Master analytical pivot engine containing **47 PivotTables** organized into 6 horizontal zones:
     - `J1`: **Order analysis** (monthly order volume: Jan `976`, Feb `1,295`, Mar `2,338`, Total `4,609`; status breakdown: Delivered `3,567`, Returned `704`, Cancelled/Not Found `175`, Exchanged `163`; brand split: `Primary Brand A` vs `Secondary Brand B` (confidential brand names redacted)).
     - `AA1`: **Revenue analysis** (state-wise revenue led by Maharashtra ₹477,953.36; monthly revenue peak in March ₹1,002,467 vs January ₹461,376).
     - `AW1`: **Product analysis** (article type sales led by `Tops` at ₹1,359,560 down to `Skirts` at ₹2,858).
     - `BR1`: **Profitability analysis** (profit by article type led by `Tops` at ₹579,266; highest/lowest margin categories via `INDEX`/`MATCH`).
     - `CD1`: **Returns analysis** (return counts and return rates by category, size, and state).
     - `CN1`: **Time analysis** (day-of-week and SLA turnaround distributions).
  3. `Sheet1 (7)`, `Sheet1 (6)`, `Sheet1 (5)`, `Sheet1 (4)`, `Sheet1 (3)`, `Sheet1 (2)`, `Sheet1`: Visual dashboard views combining PivotCharts (74 chart XML objects), Slicers (8 slicer caches), and 60 embedded layout icons/images.
