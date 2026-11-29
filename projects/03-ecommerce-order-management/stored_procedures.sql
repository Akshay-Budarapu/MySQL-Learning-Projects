-- =============================================================================
-- Project 03: E-Commerce Order and Delivery Management - Stored Procedures & Triggers
-- =============================================================================

USE proj03_ecommerce_orders;

DROP TRIGGER IF EXISTS trg_deliveries_sync_order_status;
DROP PROCEDURE IF EXISTS sp_update_catalog_product_price;

-- noqa: disable=PRS,LXR
DELIMITER $$

-- 1. Trigger that automatically keeps orders.status synchronized when deliveries.delivery_status updates
CREATE TRIGGER trg_deliveries_sync_order_status
AFTER UPDATE ON deliveries
FOR EACH ROW
BEGIN
    IF OLD.delivery_status <> NEW.delivery_status THEN
        UPDATE orders
        SET status = NEW.delivery_status
        WHERE order_id = NEW.order_id;
    END IF;
END$$

-- 2. Stored Procedure: Safely update master catalog product price without mutating historical order_items snapshots
CREATE PROCEDURE sp_update_catalog_product_price(
    IN p_product_id INT,
    IN p_new_unit_price DECIMAL(10, 2)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_new_unit_price IS NULL OR p_new_unit_price <= 0.00 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid catalog price: unit_price must be strictly positive';
    END IF;

    START TRANSACTION;
    UPDATE products
    SET unit_price = p_new_unit_price
    WHERE product_id = p_product_id;
    COMMIT;
END$$

DELIMITER ;
-- noqa: enable=PRS,LXR
