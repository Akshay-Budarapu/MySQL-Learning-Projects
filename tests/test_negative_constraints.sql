-- =============================================================================
-- Dedicated Live MySQL 8.0.44 Negative Constraint Enforcement Suite (N01 - N14)
-- Captures the exact MySQL error number via GET DIAGNOSTICS CONDITION 1
-- v_errno = MYSQL_ERRNO and verifies the exact expected MySQL error code for
-- each CHECK (3819), FOREIGN KEY child (1452), FOREIGN KEY parent RESTRICT (1451),
-- UNIQUE (1062), and PRIMARY KEY (1062) violation. Unrelated SQL exceptions
-- (such as missing table 1146 or syntax error 1064) are NEVER counted as PASS.
-- =============================================================================

USE proj01_employee_analysis;
DROP PROCEDURE IF EXISTS sp_run_all_negative_constraint_tests;

DELIMITER $$

CREATE PROCEDURE sp_run_all_negative_constraint_tests()
BEGIN
    DECLARE v_errno INT DEFAULT 0;
    DECLARE v_sqlstate CHAR(5) DEFAULT '00000';

    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1
            v_errno = MYSQL_ERRNO,
            v_sqlstate = RETURNED_SQLSTATE;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_negative_test_results;
    CREATE TEMPORARY TABLE tmp_negative_test_results (
        test_id VARCHAR(30) NOT NULL PRIMARY KEY,
        project VARCHAR(45) NOT NULL,
        constraint_tested VARCHAR(80) NOT NULL,
        expected_errno INT NOT NULL,
        actual_errno INT NOT NULL,
        actual_sqlstate CHAR(5) NOT NULL,
        status VARCHAR(10) NOT NULL
    );

    -- N01: Project 01 - Reject negative salary via chk_employees_salary_pos (MySQL CHECK violation = 3819)
    SET v_errno = 0; SET v_sqlstate = '00000';
    INSERT INTO proj01_employee_analysis.employees VALUES (999, 'Bad', 10, -100.00, '2024-01-01');
    DELETE FROM proj01_employee_analysis.employees WHERE emp_id = 999;
    INSERT INTO tmp_negative_test_results VALUES (
        'N01_NEG_SALARY_CHECK', '01-employee-salary-analysis',
        'Reject negative salary via chk_employees_salary_pos',
        3819, v_errno, v_sqlstate,
        CASE WHEN v_errno = 3819 THEN 'PASS' ELSE 'FAIL' END
    );

    -- N02: Project 01 - Reject non-existent manager_id via fk_emp_hierarchy_manager (MySQL FK child violation = 1452)
    SET v_errno = 0; SET v_sqlstate = '00000';
    INSERT INTO proj01_employee_analysis.emp_hierarchy VALUES (999, 'Orphan', 50000.00, 1, 888, 'o@g.com');
    DELETE FROM proj01_employee_analysis.emp_hierarchy WHERE emp_id = 999;
    INSERT INTO tmp_negative_test_results VALUES (
        'N02_INVALID_MANAGER_FK', '01-employee-salary-analysis',
        'Reject non-existent manager_id via fk_emp_hierarchy_manager',
        1452, v_errno, v_sqlstate,
        CASE WHEN v_errno = 1452 THEN 'PASS' ELSE 'FAIL' END
    );

    -- N03: Project 02 - Reject rating > 5.0 via chk_restaurants_rating (MySQL CHECK violation = 3819)
    SET v_errno = 0; SET v_sqlstate = '00000';
    INSERT INTO proj02_restaurant_delivery.restaurants VALUES (999, 'BadRest', 'Surat', 6.5, 'Indian', '2023-01-01');
    DELETE FROM proj02_restaurant_delivery.restaurants WHERE restaurant_id = 999;
    INSERT INTO tmp_negative_test_results VALUES (
        'N03_INVALID_RATING_CHECK', '02-restaurant-delivery-database',
        'Reject rating > 5.0 via chk_restaurants_rating',
        3819, v_errno, v_sqlstate,
        CASE WHEN v_errno = 3819 THEN 'PASS' ELSE 'FAIL' END
    );

    -- N04: Project 02 - Reject order for non-existent customer_id via fk_orders_customer (MySQL FK child violation = 1452)
    SET v_errno = 0; SET v_sqlstate = '00000';
    INSERT INTO proj02_restaurant_delivery.orders VALUES (9999, 888, 101, '2023-05-01', 500.00, 201);
    DELETE FROM proj02_restaurant_delivery.orders WHERE order_id = 9999;
    INSERT INTO tmp_negative_test_results VALUES (
        'N04_ORPHAN_ORDER_CUST_FK', '02-restaurant-delivery-database',
        'Reject order for non-existent customer_id via fk_orders_customer',
        1452, v_errno, v_sqlstate,
        CASE WHEN v_errno = 1452 THEN 'PASS' ELSE 'FAIL' END
    );

    -- N05: Project 03 - Reject order_item with invalid product_id via fk_order_items_product (MySQL FK child violation = 1452)
    SET v_errno = 0; SET v_sqlstate = '00000';
    INSERT INTO proj03_ecommerce_orders.order_items VALUES (99, 101, 999, 'Ghost', 100.00, 1);
    DELETE FROM proj03_ecommerce_orders.order_items WHERE item_id = 99;
    INSERT INTO tmp_negative_test_results VALUES (
        'N05_ORPHAN_PRODUCT_FK', '03-ecommerce-order-management',
        'Reject order_item with invalid product_id via fk_order_items_product',
        1452, v_errno, v_sqlstate,
        CASE WHEN v_errno = 1452 THEN 'PASS' ELSE 'FAIL' END
    );

    -- N06: Project 03 - Block deletion of ordered product (Pizza) via ON DELETE RESTRICT (MySQL FK parent violation = 1451)
    SET v_errno = 0; SET v_sqlstate = '00000';
    DELETE FROM proj03_ecommerce_orders.products WHERE product_id = 1;
    INSERT INTO tmp_negative_test_results VALUES (
        'N06_RESTRICT_PRODUCT_DELETE', '03-ecommerce-order-management',
        'Block deletion of ordered product (Pizza) via ON DELETE RESTRICT',
        1451, v_errno, v_sqlstate,
        CASE WHEN v_errno = 1451 THEN 'PASS' ELSE 'FAIL' END
    );

    -- N07: Project 04 - Reject negative account balance via chk_accounts_balance_nonneg (MySQL CHECK violation = 3819)
    SET v_errno = 0; SET v_sqlstate = '00000';
    UPDATE proj04_banking_ledger.accounts SET balance = -50.00 WHERE account_id = 101;
    UPDATE proj04_banking_ledger.accounts SET balance = 15000.00 WHERE account_id = 101 AND balance < 0;
    INSERT INTO tmp_negative_test_results VALUES (
        'N07_NEG_BALANCE_CHECK', '04-banking-transaction-database',
        'Reject negative account balance via chk_accounts_balance_nonneg',
        3819, v_errno, v_sqlstate,
        CASE WHEN v_errno = 3819 THEN 'PASS' ELSE 'FAIL' END
    );

    -- N08: Project 04 - Reject unregistered merchant_id in production transactions via fk_transactions_merchant (MySQL FK child violation = 1452)
    SET v_errno = 0; SET v_sqlstate = '00000';
    INSERT INTO proj04_banking_ledger.transactions VALUES (999, 101, 888, 100.00, 'Debit', 'Success', '2024-01-20');
    DELETE FROM proj04_banking_ledger.transactions WHERE transaction_id = 999;
    INSERT INTO tmp_negative_test_results VALUES (
        'N08_UNREGISTERED_MERCHANT_FK', '04-banking-transaction-database',
        'Reject unregistered merchant_id via fk_transactions_merchant',
        1452, v_errno, v_sqlstate,
        CASE WHEN v_errno = 1452 THEN 'PASS' ELSE 'FAIL' END
    );

    -- N09: Project 05 - Reject Unit_Price < Unit_Cost via chk_sd_price_pos (MySQL CHECK violation = 3819)
    SET v_errno = 0; SET v_sqlstate = '00000';
    INSERT INTO proj05_sales_analytics.sales_data VALUES (99, '2024-01-11', 'North', 'Rahul', 'Electronics', 1, 1000.00, 2000.00, 1000.00, 0.00, 'Retail', 'Card', 'Online');
    DELETE FROM proj05_sales_analytics.sales_data WHERE Sale_ID = 99;
    INSERT INTO tmp_negative_test_results VALUES (
        'N09_PRICE_BELOW_COST_CHECK', '05-sales-data-analysis',
        'Reject Unit_Price < Unit_Cost via chk_sd_price_pos',
        3819, v_errno, v_sqlstate,
        CASE WHEN v_errno = 3819 THEN 'PASS' ELSE 'FAIL' END
    );

    -- N10: Project 05 - Reject duplicate order_id on store_sales PRIMARY KEY (MySQL duplicate key = 1062)
    SET v_errno = 0; SET v_sqlstate = '00000';
    INSERT INTO proj05_sales_analytics.store_sales VALUES (1, 'Dup', 'Electronics', 5000.00, 1, 2024, 'North', NULL, 'Silver');
    INSERT INTO tmp_negative_test_results VALUES (
        'N10_DUP_STORE_SALE_PK', '05-sales-data-analysis',
        'Reject duplicate order_id on store_sales PRIMARY KEY',
        1062, v_errno, v_sqlstate,
        CASE WHEN v_errno = 1062 THEN 'PASS' ELSE 'FAIL' END
    );

    -- N11: Project 06 - Reject duplicate business key in employee_records_cleaned via uq_emp_business_key (MySQL duplicate key = 1062)
    SET v_errno = 0; SET v_sqlstate = '00000';
    INSERT INTO proj06_data_cleaning_churn.employee_records_cleaned VALUES (999, 'Rahul', 'IT', 'Delhi', 60000.00, '2022-03-15');
    DELETE FROM proj06_data_cleaning_churn.employee_records_cleaned WHERE emp_id = 999;
    INSERT INTO tmp_negative_test_results VALUES (
        'N11_DUP_BUSINESS_KEY_UQ', '06-customer-data-cleaning',
        'Reject duplicate business key via uq_emp_business_key',
        1062, v_errno, v_sqlstate,
        CASE WHEN v_errno = 1062 THEN 'PASS' ELSE 'FAIL' END
    );

    -- N12: Project 06 - Reject duplicate email in users_cleaned via uq_users_cleaned_email (MySQL duplicate key = 1062)
    SET v_errno = 0; SET v_sqlstate = '00000';
    INSERT INTO proj06_data_cleaning_churn.users_cleaned VALUES (99, 'abc@gmail.com');
    DELETE FROM proj06_data_cleaning_churn.users_cleaned WHERE user_id = 99;
    INSERT INTO tmp_negative_test_results VALUES (
        'N12_DUP_CLEANED_USER_EMAIL', '06-customer-data-cleaning',
        'Reject duplicate email in users_cleaned via uq_users_cleaned_email',
        1062, v_errno, v_sqlstate,
        CASE WHEN v_errno = 1062 THEN 'PASS' ELSE 'FAIL' END
    );

    -- N13: Project 07 - Reject total_mrp < final_amount via chk_om_mrp (MySQL CHECK violation = 3819)
    SET v_errno = 0; SET v_sqlstate = '00000';
    INSERT INTO proj07_ecommerce_reconciliation.order_master VALUES (19000000999, 9900000999, 90001, 50001, 'S', 'u', '2026-03-01 00:00:00', 'March', 1, 'SKU', 1, 'MSKU', 'M', 'B', 'Style', 'Tops', 'C', 'c', 't', NULL, NULL, NULL, NULL, NULL, 900.00, 500.00, 0.00, 0.00, 'C', 'S', 1, 10.00, 100.00, 0.00);
    DELETE FROM proj07_ecommerce_reconciliation.order_master WHERE order_line_id = 19000000999;
    INSERT INTO tmp_negative_test_results VALUES (
        'N13_MRP_BELOW_FINAL_CHECK', '07-ecommerce-payment-reconciliation',
        'Reject total_mrp < final_amount via chk_om_mrp',
        3819, v_errno, v_sqlstate,
        CASE WHEN v_errno = 3819 THEN 'PASS' ELSE 'FAIL' END
    );

    -- N14: Project 07 - Reject PG settlement referencing non-existent order_line_id via fk_pg_order_line (MySQL FK child violation = 1452)
    SET v_errno = 0; SET v_sqlstate = '00000';
    INSERT INTO proj07_ecommerce_reconciliation.pg_settlement_ledger (report_month, flow_type, settlement_state, order_release_id, order_line_id, sku_code, seller_product_amount, net_settled_amount)
    VALUES ('March', 'Forward', 'Settled', 1, 88888888888, 'SKU', 100.00, 90.00);
    DELETE FROM proj07_ecommerce_reconciliation.pg_settlement_ledger WHERE order_line_id = 88888888888;
    INSERT INTO tmp_negative_test_results VALUES (
        'N14_ORPHAN_PG_SETTLEMENT_FK', '07-ecommerce-payment-reconciliation',
        'Reject orphan PG settlement via fk_pg_order_line',
        1452, v_errno, v_sqlstate,
        CASE WHEN v_errno = 1452 THEN 'PASS' ELSE 'FAIL' END
    );

    SELECT test_id, project, constraint_tested, expected_errno, actual_errno, actual_sqlstate, status
    FROM tmp_negative_test_results
    ORDER BY test_id;

    DROP TEMPORARY TABLE IF EXISTS tmp_negative_test_results;
END$$

DELIMITER ;

CALL sp_run_all_negative_constraint_tests();
DROP PROCEDURE IF EXISTS sp_run_all_negative_constraint_tests;
