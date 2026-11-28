# Original SQL Files Archive (`learning-archive/original-sql-files/`)

## 1. Preserved Original MySQL 8.0.44 Dump Files (61 Publicly Safe Files Included Verbatim)

All **61 publicly safe original `.sql` files** from `a01_the.zip` (covering schemas `a01`, `a02`, `a03`, `a04`, `a05`, `a06`, `sys`, and `zero`) are preserved verbatim in this directory without modification.

## 2. Restricted SQL Dumps Excluded from Public GitHub Distribution (8 Files)

In compliance with **[DATA_PRIVACY_REPORT.md](../../documentation/DATA_PRIVACY_REPORT.md)** and Section 23 Rule 6 (*"Never publish personal or confidential data"*), the following 8 `.sql` dump files are retained in the private local working archive and excluded via `.gitignore` from the public GitHub repository:

1. `myntra_order_init.sql` (4,966 rows — commercial marketplace seller records for a restricted commercial marketplace seller account)
2. `myntra_order_master.sql` (4,807 rows — commercial marketplace order master records)
3. `myntra_orj.sql` (1,057 rows — January marketplace orders)
4. `myntra_orf.sql` (1,389 rows — February marketplace orders)
5. `myntra_orm.sql` (2,520 rows — March marketplace orders)
6. `a06_order_jan.sql` (2,520 rows — duplicate dump of March marketplace orders)
7. `a06_rrm.sql` (951 rows — March marketplace returns & RTO tracking numbers)
8. `zero_cleandata.sql` (2,094 rows — real-world missing persons names, relatives, and street addresses in Delhi)

Schema definitions for all 8 restricted tables are documented in full in **[Complete Data Dictionary](../../database-design/data-dictionaries/complete_data_dictionary.md)**, and synthetic replacements are provided in **[datasets/synthetic/](../../datasets/synthetic/)**.
