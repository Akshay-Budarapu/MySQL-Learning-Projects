-- =============================================================================
-- Project 04: Banking and Transaction Management - Analytical Views
-- =============================================================================

USE proj04_banking_ledger;

-- 1. Customer Account & KYC Compliance Ledger View
CREATE OR REPLACE VIEW vw_customer_account_kyc_ledger AS
SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    c.kyc_status,
    a.account_id,
    COALESCE(a.account_type, '[No Account Opened]') AS account_type,
    COALESCE(a.balance, 0.00) AS current_balance,
    COUNT(t.transaction_id) AS total_txns,
    SUM(CASE WHEN t.payment_status = 'Success' THEN 1 ELSE 0 END) AS success_txns,
    SUM(CASE WHEN t.payment_status = 'Failed' THEN 1 ELSE 0 END) AS failed_txns,
    SUM(CASE WHEN t.payment_status = 'Success' THEN t.amount ELSE 0.00 END) AS settled_debit_volume,
    SUM(CASE WHEN t.payment_status = 'Failed' THEN t.amount ELSE 0.00 END) AS failed_debit_volume
FROM customer AS c
LEFT JOIN accounts AS a ON c.customer_id = a.customer_id
LEFT JOIN transactions AS t ON a.account_id = t.account_id
GROUP BY c.customer_id, c.customer_name, c.city, c.kyc_status, a.account_id, a.account_type, a.balance;
