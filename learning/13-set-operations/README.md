# Module 13: Set Operations (`UNION` vs. `UNION ALL`)

## 1. Combining Result Sets Vertically
While `JOIN` combines tables **horizontally** (adding columns side-by-side), Set Operations (`UNION` and `UNION ALL`) combine the outputs of two or more `SELECT` queries **vertically** (stacking rows).

### Rules for Column Compatibility
1. Every `SELECT` statement in the union must have the **exact same number of columns**.
2. Corresponding columns must have **compatible data types** (output column names are taken from the **first** `SELECT`).
3. A single `ORDER BY` clause goes at the **very end** of the final `SELECT` to sort the combined output.

## 2. `UNION` vs. `UNION ALL`

| Operator | Duplicate Handling | Performance Impact | When to Use |
| :--- | :--- | :--- | :--- |
| **`UNION ALL`** | **Keeps all rows** (including duplicates) | **Fast** — streams rows directly without sorting/hashing | Combining partitioned monthly tables (`myntra_orj` Jan + `myntra_orf` Feb + `myntra_orm` Mar = `4,966` rows in `myntra_order_init`). |
| **`UNION`** | **Deduplicates rows** across the combined result set | **Slower** — builds a temporary table and performs an expensive distinct sort/hash across all columns | Merging overlapping contact lists (`a05_customers` and `a06_customers`) into a unique master directory. |

## 3. Direct Archive Connection
In the original archive, the table `myntra.order_init` (`4,966` rows) was built by combining the three monthly tables:
- `myntra.orj` (`1,057` rows — January)
- `myntra.orf` (`1,389` rows — February)
- `myntra.orm` (`2,520` rows — March)
Using `UNION ALL` preserves all `1,057 + 1,389 + 2,520 = 4,966` rows without an unnecessary 46-column sort.
