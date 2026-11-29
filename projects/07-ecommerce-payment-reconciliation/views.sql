-- =============================================================================
-- Project 07: E-Commerce Order, Returns and Payment Reconciliation - Views
-- Handles settled, unsettled, partial settlements, duplicate forward settlements,
-- customer return reversals, and RTO/Failed order exclusions.
-- =============================================================================

USE proj07_ecommerce_reconciliation;

CREATE OR REPLACE VIEW vw_order_to_cash_reconciliation AS
SELECT
    om.order_line_id,
    om.order_release_id,
    om.created_on,
    om.order_month,
    om.brand,
    om.article_type,
    om.size,
    om.state,
    om.order_status,
    om.total_mrp,
    om.final_amount AS customer_paid_amount,
    om.seller_price,
    om.gt_charges,
    (om.final_amount - om.seller_price - om.gt_charges) AS expected_unit_margin,
    DATEDIFF(om.packed_on, om.created_on) AS packing_days,
    DATEDIFF(om.delivered_on, om.packed_on) AS transit_days,
    DATEDIFF(om.delivered_on, om.created_on) AS order_to_delivery_days,
    COALESCE(rr.status, 'No Return/RTO') AS return_or_rto_flag,
    rr.return_reason,
    SUM(CASE WHEN pg.flow_type = 'Forward' AND pg.settlement_state = 'Settled' THEN 1 ELSE 0 END)
        AS fw_settled_row_count,
    SUM(
        CASE WHEN pg.flow_type = 'Forward' AND pg.settlement_state = 'Settled' THEN pg.net_settled_amount ELSE 0.00 END
    ) AS fw_settled_net,
    SUM(
        CASE
            WHEN pg.flow_type = 'Forward' AND pg.settlement_state = 'Unsettled' THEN pg.seller_product_amount ELSE 0.00
        END
    ) AS fw_unsettled_exposure,
    SUM(
        CASE WHEN pg.flow_type = 'Reverse' AND pg.settlement_state = 'Settled' THEN pg.net_settled_amount ELSE 0.00 END
    ) AS rv_settled_deduction,
    (
        SUM(
            CASE
                WHEN pg.flow_type = 'Forward' AND pg.settlement_state = 'Settled' THEN pg.net_settled_amount ELSE 0.00
            END
        )
        +
        SUM(
            CASE
                WHEN pg.flow_type = 'Reverse' AND pg.settlement_state = 'Settled' THEN pg.net_settled_amount ELSE 0.00
            END
        )
    ) AS net_cash_realized,
    CASE
        WHEN SUM(CASE WHEN pg.flow_type = 'Forward' AND pg.settlement_state = 'Settled' THEN 1 ELSE 0 END) > 1
            THEN 'DUPLICATE_FORWARD_SETTLEMENT_ALERT'
        WHEN
            om.order_status = 'C'
            AND SUM(
                CASE
                    WHEN pg.flow_type = 'Forward' AND pg.settlement_state = 'Settled' THEN pg.net_settled_amount ELSE
                        0.00
                END
            )
            > 0
            AND SUM(
                CASE
                    WHEN
                        pg.flow_type = 'Forward' AND pg.settlement_state = 'Unsettled'
                        THEN pg.seller_product_amount
                    ELSE 0.00
                END
            )
            > 0
            THEN 'PARTIALLY_SETTLED_ORDER'
        WHEN
            om.order_status = 'C'
            AND SUM(CASE WHEN pg.flow_type = 'Forward' AND pg.settlement_state = 'Settled' THEN 1 ELSE 0 END) = 0
            THEN 'UNSETTLED_DELIVERED_ORDER'
        WHEN rr.status = 'Return'
            THEN 'RETURNED_AND_REVERSED'
        WHEN om.order_status = 'C'
            THEN 'SETTLED_AND_VERIFIED'
        ELSE 'CANCELLED_OR_RTO'
    END AS payment_reconciliation_status
FROM order_master AS om
LEFT JOIN returns_report AS rr ON om.order_line_id = rr.order_line_id
LEFT JOIN pg_settlement_ledger AS pg ON om.order_line_id = pg.order_line_id
GROUP BY
    om.order_line_id, om.order_release_id, om.created_on, om.order_month,
    om.brand, om.article_type, om.size, om.state, om.order_status,
    om.total_mrp, om.final_amount, om.seller_price, om.gt_charges,
    om.packed_on, om.delivered_on, rr.status, rr.return_reason;
