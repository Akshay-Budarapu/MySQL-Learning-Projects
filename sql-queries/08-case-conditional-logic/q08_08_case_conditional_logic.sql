-- Topic: CASE Conditional Logic & Pivoting
-- Difficulty: Intermediate
-- Purpose: Summarize account transaction volume split by payment_status ('Success' vs 'Failed').
-- Original Archive Reference: a04_transactions.sql (10 rows)
-- Provenance: Newly developed supplementary query verified against a04_transactions.

SELECT
    account_id,
    COUNT(*) AS total_txns,
    SUM(CASE WHEN payment_status = 'Success' THEN 1 ELSE 0 END) AS successful_txns,
    SUM(CASE WHEN payment_status = 'Failed'  THEN 1 ELSE 0 END) AS failed_txns,
    SUM(CASE WHEN payment_status = 'Success' THEN amount ELSE 0.00 END) AS settled_debit_amount,
    SUM(CASE WHEN payment_status = 'Failed'  THEN amount ELSE 0.00 END) AS failed_debit_amount
FROM a04_transactions
GROUP BY account_id
ORDER BY settled_debit_amount DESC, account_id ASC;
