# Module 11: SQL Joins (`INNER`, `LEFT`, `RIGHT`, `CROSS`, `SELF`)

## 1. Complete Guide to Join Types

| Join Type | Behavior | Real Archive Scenario where Essential |
| :--- | :--- | :--- |
| **`INNER JOIN`** | Returns only rows with matching join keys in **both** tables. | Listing order line items with valid customer and product details (`a04_orders` -> `a04_order_items` -> `a04_products`). |
| **`LEFT JOIN`** (`LEFT OUTER JOIN`) | Returns **all** rows from the left table plus matched rows from the right table (`NULL` if no match). | 1. Finding customers who have never placed an order (`a03_customers` `LEFT JOIN` `a03_orders`: finds Karan, Rohit, Anjali).<br>2. Keeping orders whose `delivery_partner_id IS NULL` (`a02_orders`) or transactions whose `merchant_id = 204` is missing from `a04_merchants` (`a04_transactions` rows `304`, `310`).<br>3. Finding employees assigned to non-existent `dept_id = 40` (`a06_employees` rows `111`, `112`). |
| **`RIGHT JOIN`** (`RIGHT OUTER JOIN`) | Returns **all** rows from the right table plus matched rows from the left table (`NULL` if no match). | Finding departments with zero employees (`a06_emp` `RIGHT JOIN` `a06_dept`: finds `dept_id = 5`, `'Operations'`). *(Tip: In production code, prefer rewriting `A RIGHT JOIN B` as `B LEFT JOIN A` for readability.)* |
| **`CROSS JOIN`** | Cartesian product ($M \times N$ rows) pairing every row of table A with every row of table B. | Generating a full matrix of all `a06_departments` across all report months before left-joining actual headcount/cost. |
| **`SELF JOIN`** | Joining a table to **itself** using two distinct table aliases (`e` and `m`). | 1. Employee-to-Manager reporting hierarchy (`a03_emp`, `a04_employee`, `a04_employees`, `a06_emp`).<br>2. Customer referral chain (`a02_customers.referral_id -> a02_customers.customer_id`). |

## 2. Common Join Mistakes & How to Prevent Them
1. **Putting a Right-Table Filter in `WHERE` After a `LEFT JOIN`**:
   - Writing `FROM customers c LEFT JOIN orders o ON c.customer_id = o.customer_id WHERE o.amount > 1000` eliminates all `NULL` unmatched rows, silently turning your `LEFT JOIN` into an `INNER JOIN`! Put right-table conditions inside the `ON` clause (`ON c.customer_id = o.customer_id AND o.amount > 1000`) when you still want unmatched left rows.
2. **Accidental Fan-Out (Duplicate Rows Caused by `1:N` Joins)**:
   - If you join `orders` (`1` row per order) to `order_items` (`N` rows per order) and compute `SUM(orders.total_amount)`, orders with 2 items have their header `total_amount` double-counted! Pre-aggregate child tables in a CTE/subquery before joining, or sum line-level expressions (`SUM(oi.quantity * oi.price)`).
