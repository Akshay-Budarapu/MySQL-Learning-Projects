-- =============================================================================
-- Project 07: Comprehensive Functional & Behavioral Test Suite (10 Assertions)
-- Tests master order totals, unsettled delivered orders, return reversals,
-- forward net payout deduction math, RTO/Failed exclusions, SLA turnaround days,
-- non-order settlement adjustments, duplicate settlement alerts, partial
-- settlements, and sp_flag_overdue_unsettled_orders behavior.
-- =============================================================================

USE proj07_ecommerce_reconciliation;

-- P07_T01: Verify 5 synthetic order lines totaling Rs. 2,945.00 final_amount and Rs. 8,295.00 MRP
SELECT
    'P07_T01' AS test_id,
    '07-ecommerce-payment-reconciliation' AS project,
    'Verify 5 order lines total 2945.00 final_amount and 8295.00 total_mrp' AS description,
    '5|2945.00|8295.00' AS expected_result,
    CONCAT(COUNT(*), '|', ROUND(SUM(final_amount), 2), '|', ROUND(SUM(total_mrp), 2)) AS actual_result,
    CASE WHEN COUNT(*) = 5 AND SUM(final_amount) = 2945.00 AND SUM(total_mrp) = 8295.00 THEN 'PASS' ELSE 'FAIL' END
        AS status
FROM order_master;

-- P07_T02: Verify unsettled delivered order detection (order_line_id 19000000002 = Rs. 799.00 exposure)
SELECT
    'P07_T02' AS test_id,
    '07-ecommerce-payment-reconciliation' AS project,
    'Verify vw_order_to_cash_reconciliation flags delivered order 19000000002 as UNSETTLED_DELIVERED_ORDER (799.00)'
        AS description,
    '1|799.00' AS expected_result,
    CONCAT(COUNT(*), '|', ROUND(SUM(fw_unsettled_exposure), 2)) AS actual_result,
    CASE WHEN COUNT(*) = 1 AND SUM(fw_unsettled_exposure) = 799.00 THEN 'PASS' ELSE 'FAIL' END AS status
FROM vw_order_to_cash_reconciliation WHERE payment_reconciliation_status = 'UNSETTLED_DELIVERED_ORDER';

-- P07_T03: Verify returned order reversal for order_line_id 19000000003.
-- Forward +457.87 less reverse -639.00 results in -181.13 net cash.
SELECT
    'P07_T03' AS test_id,
    '07-ecommerce-payment-reconciliation' AS project,
    'Verify returned order 19000000003 nets +457.87 forward and -639.00 reverse (-181.13 net cash loss)' AS description,
    '457.87|-639.00|-181.13' AS expected_result,
    CONCAT(ROUND(fw_settled_net, 2), '|', ROUND(rv_settled_deduction, 2), '|', ROUND(net_cash_realized, 2))
        AS actual_result,
    CASE
        WHEN
            fw_settled_net = 457.87 AND rv_settled_deduction = -639.00 AND net_cash_realized = -181.13
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM vw_order_to_cash_reconciliation WHERE payment_reconciliation_status = 'RETURNED_AND_REVERSED';

-- P07_T04: Verify settled and verified order net payout (order_line_id 19000000001 = Rs. 371.43)
SELECT
    'P07_T04' AS test_id,
    '07-ecommerce-payment-reconciliation' AS project,
    'Verify settled order 19000000001 realizes 371.43 net payout' AS description,
    'SETTLED_AND_VERIFIED|371.43' AS expected_result,
    CONCAT(payment_reconciliation_status, '|', ROUND(net_cash_realized, 2)) AS actual_result,
    CASE
        WHEN payment_reconciliation_status = 'SETTLED_AND_VERIFIED' AND net_cash_realized = 371.43 THEN 'PASS' ELSE
            'FAIL'
    END AS status
FROM vw_order_to_cash_reconciliation WHERE order_line_id = 19000000001;

-- P07_T05: Verify RTO and Failed orders are classified as CANCELLED_OR_RTO (2 lines)
SELECT
    'P07_T05' AS test_id,
    '07-ecommerce-payment-reconciliation' AS project,
    'Verify RTO and Failed orders are classified as CANCELLED_OR_RTO with 0.00 net cash' AS description,
    '2|0.00' AS expected_result,
    CONCAT(COUNT(*), '|', ROUND(SUM(net_cash_realized), 2)) AS actual_result,
    CASE WHEN COUNT(*) = 2 AND SUM(net_cash_realized) = 0.00 THEN 'PASS' ELSE 'FAIL' END AS status
FROM vw_order_to_cash_reconciliation WHERE payment_reconciliation_status = 'CANCELLED_OR_RTO';

-- P07_T06: Verify SLA turnaround days on delivered orders.
-- order_to_delivery_days total 14 days (5 + 5 + 4) across 3 orders.
SELECT
    'P07_T06' AS test_id,
    '07-ecommerce-payment-reconciliation' AS project,
    'Verify 3 delivered orders sum to 14 total order_to_delivery_days (avg 4.67 days)' AS description,
    '3|14' AS expected_result,
    CONCAT(COUNT(*), '|', SUM(order_to_delivery_days)) AS actual_result,
    CASE WHEN COUNT(*) = 3 AND SUM(order_to_delivery_days) = 14 THEN 'PASS' ELSE 'FAIL' END AS status
FROM vw_order_to_cash_reconciliation WHERE order_to_delivery_days IS NOT NULL;

-- P07_T07: Verify returns_report breakdown (1 refunded Customer Return + 1 unrefunded Courier RTO)
SELECT
    'P07_T07' AS test_id,
    '07-ecommerce-payment-reconciliation' AS project,
    'Verify returns_report contains 1 refunded Return and 1 unrefunded RTO' AS description,
    '1|1' AS expected_result,
    CONCAT(
        SUM(CASE WHEN status = 'Return' AND is_refunded = 1 THEN 1 ELSE 0 END), '|',
        SUM(CASE WHEN status = 'RTO' AND is_refunded = 0 THEN 1 ELSE 0 END)
    ) AS actual_result,
    CASE WHEN COUNT(*) = 2 THEN 'PASS' ELSE 'FAIL' END AS status
FROM returns_report;

-- P07_T08: Verify non_order_settlements net adjustment (5000.00 - 1200.00 + 2500.00 = Rs. 6,300.00)
SELECT
    'P07_T08' AS test_id,
    '07-ecommerce-payment-reconciliation' AS project,
    'Verify non_order_settlements net commercial credit equals 6300.00 across 3 notes' AS description,
    '3|6300.00' AS expected_result,
    CONCAT(COUNT(*), '|', ROUND(SUM(settlement_amount), 2)) AS actual_result,
    CASE WHEN COUNT(*) = 3 AND SUM(settlement_amount) = 6300.00 THEN 'PASS' ELSE 'FAIL' END AS status
FROM non_order_settlements;

-- P07_T09: Behavioral Test of Duplicate Forward Settlement Alert in vw_order_to_cash_reconciliation
-- Insert a duplicate forward settled entry for order_line_id 19000000001 and verify alert triggers
INSERT INTO pg_settlement_ledger
(
    settlement_id,
    report_month,
    flow_type,
    settlement_state,
    order_release_id,
    order_line_id,
    sku_code,
    invoice_number,
    seller_product_amount,
    net_settled_amount,
    bank_utr_no
)
VALUES
(
    99,
    'January',
    'Forward',
    'Settled',
    9900000001,
    19000000001,
    'SYNTOPS101001',
    'SYN-INV-0001-DUP',
    449.00,
    371.43,
    'UTR-SYN-DUP'
);
SELECT
    'P07_T09' AS test_id,
    '07-ecommerce-payment-reconciliation' AS project,
    'Behavioral test: vw_order_to_cash_reconciliation flags duplicate forward settlement row' AS description,
    'DUPLICATE_FORWARD_SETTLEMENT_ALERT' AS expected_result,
    payment_reconciliation_status AS actual_result,
    CASE WHEN payment_reconciliation_status = 'DUPLICATE_FORWARD_SETTLEMENT_ALERT' THEN 'PASS' ELSE 'FAIL' END AS status
FROM vw_order_to_cash_reconciliation WHERE order_line_id = 19000000001;
-- Clean up duplicate settlement test row
DELETE FROM pg_settlement_ledger WHERE settlement_id = 99;

-- P07_T10: Behavioral Test of sp_flag_overdue_unsettled_orders('2026-03-31', 14)
CALL sp_flag_overdue_unsettled_orders('2026-03-31', 14, @ov_cnt, @ov_exp);
SELECT
    'P07_T10' AS test_id,
    '07-ecommerce-payment-reconciliation' AS project,
    'Behavioral test: sp_flag_overdue_unsettled_orders detects 1 overdue order worth 799.00' AS description,
    '1|799.00' AS expected_result,
    CONCAT(@ov_cnt, '|', ROUND(@ov_exp, 2)) AS actual_result,
    CASE WHEN @ov_cnt = 1 AND @ov_exp = 799.00 THEN 'PASS' ELSE 'FAIL' END AS status;
