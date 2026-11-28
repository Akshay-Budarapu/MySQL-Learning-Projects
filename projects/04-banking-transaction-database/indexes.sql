-- =============================================================================
-- Project 04: Banking and Transaction Management - Performance Indexes
-- =============================================================================

USE proj04_banking_ledger;

-- 1. Covering index for account-level debit volume and payment status aggregations
CREATE INDEX idx_transactions_acct_status
    ON transactions (account_id, payment_status, amount);

-- 2. Index for merchant settlement and failure rate lookups
CREATE INDEX idx_transactions_merch_status
    ON transactions (merchant_id, payment_status, amount);

-- 3. Index for chronological transaction audit queries
CREATE INDEX idx_transactions_date_status
    ON transactions (transaction_date, payment_status);

-- 4. Index for KYC status and city compliance filtering
CREATE INDEX idx_customer_kyc_city
    ON customer (kyc_status, city);

-- 5. Index for transfer ledger audit lookups by account and entry type
CREATE INDEX idx_transfer_ledger_acct_type
    ON transfer_ledger_entries (account_id, entry_type, amount);
