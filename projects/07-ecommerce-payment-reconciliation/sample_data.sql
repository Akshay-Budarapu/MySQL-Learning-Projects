-- =============================================================================
-- Project 07: E-Commerce Order, Returns and Payment Reconciliation - Synthetic Data
-- 100% Synthetic Public Dataset (seller_id = 90001, SYNTHETIC_APPAREL_CO)
-- =============================================================================

USE proj07_ecommerce_reconciliation;

INSERT INTO order_master VALUES
(19000000001, 9900000001, 90001, 50001, 'SYN-ORD-0001', 'syn-uuid-0001', '2026-01-13 14:19:11', 'January',  310001, 'SYN-TP-L',  101001, 'SYNTOPS101001', 'L',  'SYN_BRAND_A', 'Synthetic Women Crepe Top',   'Tops',    'C',   'syn_logistics', 'SYNTRK0001', '2026-01-15 10:30:00', '2026-01-16 12:00:00', '2026-01-18 15:20:00', NULL,                  NULL,                  449.00, 1399.00, 950.00,  67.91, 'Mumbai',    'Maharashtra', 400001, 75.00,  280.00, 94.00),
(19000000002, 9900000002, 90001, 50001, 'SYN-ORD-0002', 'syn-uuid-0002', '2026-02-07 18:10:00', 'February', 310002, 'SYN-JN-32', 101002, 'SYNJEAN101002', '32', 'SYN_BRAND_A', 'Synthetic High-Rise Jeans',   'Jeans',   'C',   'syn_logistics', 'SYNTRK0002', '2026-02-08 11:00:00', '2026-02-09 11:15:00', '2026-02-12 14:00:00', NULL,                  NULL,                  799.00, 1999.00, 1200.00, 60.03, 'Pune',      'Maharashtra', 411001, 110.00, 490.00, 199.00),
(19000000003, 9900000003, 90001, 50001, 'SYN-ORD-0003', 'syn-uuid-0003', '2026-03-04 14:22:50', 'March',    310003, 'SYN-DR-M',  101003, 'SYNDRES101003', 'M',  'SYN_BRAND_B', 'Synthetic Floral Midi Dress', 'Dresses', 'C',   'syn_logistics', 'SYNTRK0003', '2026-03-05 10:59:41', '2026-03-06 10:00:00', '2026-03-08 16:30:00', NULL,                  '2026-03-10 11:00:00', 549.00, 1599.00, 1050.00, 65.67, 'Bengaluru', 'Karnataka',   560001, 90.00,  340.00, 119.00),
(19000000004, 9900000004, 90001, 50001, 'SYN-ORD-0004', 'syn-uuid-0004', '2026-03-12 09:15:00', 'March',    310001, 'SYN-TP-S',  101004, 'SYNTOPS101004', 'S',  'SYN_BRAND_A', 'Synthetic Women Crepe Top',   'Tops',    'RTO', 'syn_logistics', 'SYNTRK0004', '2026-03-13 11:00:00', '2026-03-14 14:00:00', NULL,                  NULL,                  NULL,                  449.00, 1399.00, 950.00,  67.91, 'Delhi',     'Delhi',       110001, 75.00,  280.00, -75.00),
(19000000005, 9900000005, 90001, 50001, 'SYN-ORD-0005', 'syn-uuid-0005', '2026-03-18 20:05:00', 'March',    310005, 'SYN-CO-M',  101005, 'SYNCOOR101005', 'M',  'SYN_BRAND_A', 'Synthetic Co-Ord Set',        'Co-Ords', 'F',   'syn_logistics', 'SYNTRK0005', '2026-03-19 10:00:00', NULL,                  NULL,                  '2026-03-19 15:00:00', NULL,                  699.00, 1899.00, 1200.00, 63.19, 'Surat',     'Gujarat',     395007, 95.00,  420.00, 0.00);

INSERT INTO returns_report
(order_line_id, order_id, seller_id, myntra_sku_code, seller_sku_code, brand, status, return_reason, return_status, is_refunded, return_created_date)
VALUES
(19000000003, 9900000003, 90001, 'SYNDRES101003', 'SYN-DR-M', 'SYN_BRAND_B', 'Return', 'I did not like the fit', 'DLS', 1, '2026-03-10'),
(19000000004, 9900000004, 90001, 'SYNTOPS101004', 'SYN-TP-S', 'SYN_BRAND_A', 'RTO',    NULL,                     NULL,  0, NULL);

INSERT INTO pg_settlement_ledger
(report_month, flow_type, settlement_state, order_release_id, order_line_id, sku_code, invoice_number, seller_product_amount, igst_amount, tcs_amount, tds_amount, commission_deduction, logistics_deduction, net_settled_amount, bank_utr_no)
VALUES
('January',  'Forward', 'Settled',   9900000001, 19000000001, 'SYNTOPS101001', 'SYN-INV-0001',  449.00,  21.38,  2.14,  0.43, 15.00,  60.00,  371.43, 'UTR-SYN-2026-0001'),
('February', 'Forward', 'Unsettled', 9900000002, 19000000002, 'SYNJEAN101002', 'SYN-INV-0002',  799.00,  38.05,  3.81,  0.76, 25.00,  85.00,    0.00, NULL),
('March',    'Forward', 'Settled',   9900000003, 19000000003, 'SYNDRES101003', 'SYN-INV-0003',  549.00,  26.14,  2.61,  0.52, 18.00,  70.00,  457.87, 'UTR-SYN-2026-0002'),
('March',    'Reverse', 'Settled',   9900000003, 19000000003, 'SYNDRES101003', 'SYN-INV-0003', -549.00, -26.14, -2.61, -0.52,  0.00, -90.00, -639.00, 'UTR-SYN-2026-0003');

INSERT INTO non_order_settlements
(report_month, seller_name, settlement_amount, settlement_type, utr, invoice_ref, settlement_date, settlement_description)
VALUES
('January',  'SYNTHETIC_APPAREL_CO',  5000.00, 'credit', 'UTR-SYN-NOS-01', '90001_PDN_SYN01', '2026-01-29 00:00:00', 'Synthetic Promotional Credit'),
('February', 'SYNTHETIC_APPAREL_CO', -1200.00, 'debit',  'UTR-SYN-NOS-02', '90001_PCN_SYN02', '2026-02-23 00:00:00', 'Synthetic Packaging Fee Debit'),
('March',    'SYNTHETIC_APPAREL_CO',  2500.00, 'credit', 'UTR-SYN-NOS-03', '90001_PDN_SYN03', '2026-03-15 00:00:00', 'Synthetic SLA Bonus Credit');
