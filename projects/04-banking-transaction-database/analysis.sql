-- =============================================================================
-- Project 04: Banking and Transaction Management - Analytical Queries
-- =============================================================================

USE proj04_banking_ledger;

-- Section 1: Complete Customer, KYC, Account Balance & Transaction Ledger
SELECT * FROM vw_customer_account_kyc_ledger ORDER BY customer_id;  -- noqa: AM04

-- Section 2: Referential Integrity Audit on Raw Staging Tables (Detecting Orphan merchant_id = 204)
SELECT
    tr.transaction_id,
    tr.transaction_date,
    tr.account_id,
    tr.merchant_id AS orphan_merchant_id,
    mr.merchant_name,
    tr.amount,
    tr.payment_status
FROM transactions_raw_staging AS tr
LEFT JOIN merchants_raw_staging AS mr ON tr.merchant_id = mr.merchant_id
WHERE mr.merchant_id IS NULL
ORDER BY tr.transaction_id;

-- Section 3: KYC Compliance Risk Audit (Pending-KYC Accounts Executing Settled Debits)
SELECT
    customer_id,
    customer_name,
    city,
    kyc_status,
    account_id,
    account_type,
    current_balance,
    settled_debit_volume,
    failed_debit_volume
FROM vw_customer_account_kyc_ledger
WHERE kyc_status = 'Pending' AND total_txns > 0
ORDER BY settled_debit_volume DESC;

-- Section 4: Customers Without Any Bank Account (Customer IDs 9 and 10)
SELECT
    customer_id,
    customer_name,
    city,
    kyc_status
FROM vw_customer_account_kyc_ledger
WHERE account_id IS NULL
ORDER BY customer_id;

-- Section 5: Merchant Settlement & Failure Rate Scorecard
SELECT
    m.merchant_id,
    m.merchant_name,
    COUNT(t.transaction_id) AS total_txns,
    SUM(CASE WHEN t.payment_status = 'Success' THEN 1 ELSE 0 END) AS success_cnt,
    SUM(CASE WHEN t.payment_status = 'Failed' THEN 1 ELSE 0 END) AS failed_cnt,
    SUM(CASE WHEN t.payment_status = 'Success' THEN t.amount ELSE 0.00 END) AS settled_amount,
    SUM(CASE WHEN t.payment_status = 'Failed' THEN t.amount ELSE 0.00 END) AS failed_amount
FROM merchants AS m
LEFT JOIN transactions AS t ON m.merchant_id = t.merchant_id
GROUP BY m.merchant_id, m.merchant_name
ORDER BY settled_amount DESC, m.merchant_id ASC;
