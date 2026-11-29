-- =============================================================================
-- Project 07: E-Commerce Order, Returns and Payment Reconciliation - Procedures
-- =============================================================================

USE proj07_ecommerce_reconciliation;

DROP PROCEDURE IF EXISTS sp_flag_overdue_unsettled_orders;

-- noqa: disable=PRS,LXR
DELIMITER $$

-- Identifies delivered orders that remain unsettled past a configurable SLA threshold
-- and writes the count and exposure to OUT parameters for automated monitoring
CREATE PROCEDURE sp_flag_overdue_unsettled_orders(
    IN  p_as_of_date DATE,
    IN  p_max_settlement_days INT,
    OUT p_overdue_count INT,
    OUT p_overdue_exposure DECIMAL(12, 2)
)
BEGIN
    SELECT
        COUNT(*),
        COALESCE(SUM(fw_unsettled_exposure), 0.00)
    INTO p_overdue_count, p_overdue_exposure
    FROM vw_order_to_cash_reconciliation
    WHERE payment_reconciliation_status IN ('UNSETTLED_DELIVERED_ORDER', 'PARTIALLY_SETTLED_ORDER')
      AND DATEDIFF(p_as_of_date, DATE(created_on)) > p_max_settlement_days;
END$$

DELIMITER ;
-- noqa: enable=PRS,LXR
