-- =============================================================================
-- Project 05: Retail and Regional Sales Data Analysis - Stored Procedures
-- =============================================================================

USE proj05_sales_analytics;

DROP PROCEDURE IF EXISTS sp_evaluate_sales_rep_promotions;

-- noqa: disable=PRS,LXR
DELIMITER $$

-- Evaluates and updates performance_status in employee_sales based on sales & tenure thresholds
CREATE PROCEDURE sp_evaluate_sales_rep_promotions(
    IN p_min_sales_threshold DECIMAL(10, 2)
)
BEGIN
    START TRANSACTION;
    UPDATE employee_sales
    SET performance_status = CASE
        WHEN sales_amount >= p_min_sales_threshold THEN 'Promotion Eligible'
        ELSE 'Standard Review'
    END;
    COMMIT;
END$$

DELIMITER ;
-- noqa: enable=PRS,LXR
