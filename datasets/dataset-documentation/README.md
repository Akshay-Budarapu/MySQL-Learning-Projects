# Dataset Documentation (`datasets/`)

## 1. Folder Structure
- **`datasets/sanitized/`**: Publicly shareable summary statistics and open-benchmark references (`a01_es.sql`, `a03_employee_salaries.sql`, `zero_customer_records.sql`).
- **`datasets/synthetic/`**: **100% synthetic sample datasets** created to allow anyone cloning the public GitHub repository to test Project 06 and Project 07 SQL scripts without exposing real personal addresses (`zero_cleandata.sql`) or confidential marketplace seller records (restricted commercial marketplace records in `myntra_*`, `order_master.csv`, `Jan/`, `Feb/`, `March/`, and `Book2.xlsm`):
  - `zero_cleandata_synthetic.csv` (Comma-delimited; replicates leading commas, untrimmed spaces, and blank dates for SQL cleaning exercises).
  - `myntra_order_master_synthetic.csv` (Semicolon-delimited `;`, 43 columns; matches `order_master.csv` and `myntra_order_master.sql`).
  - `myntra_returns_synthetic.csv` (Comma-delimited; matches `MDirect_Returns_Report *.csv` and `a06_rrm.sql`).
  - `myntra_pg_settlement_synthetic.csv` (Comma-delimited; models forward/reverse settled and unsettled payment gateway rows).
