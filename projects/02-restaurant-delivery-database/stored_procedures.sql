-- =============================================================================
-- Project 02: Restaurant and Food Delivery Database - Stored Procedures
-- =============================================================================

USE proj02_restaurant_delivery;

DROP PROCEDURE IF EXISTS sp_backfill_missing_order_totals;

-- noqa: disable=PRS,LXR
DELIMITER $$

-- Transactional reconciliation procedure that imputes NULL header total_amount from order_items
CREATE PROCEDURE sp_backfill_missing_order_totals()
BEGIN
    START TRANSACTION;

    UPDATE orders o
    INNER JOIN (
        SELECT
            order_id,
            SUM((quantity * price) - COALESCE(discount, 0.00)) AS net_line_total
        FROM order_items
        GROUP BY order_id
    ) calc ON o.order_id = calc.order_id
    SET o.total_amount = calc.net_line_total
    WHERE o.total_amount IS NULL;

    COMMIT;
END$$

DELIMITER ;
-- noqa: enable=PRS,LXR
