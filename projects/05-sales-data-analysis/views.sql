-- =============================================================================
-- Project 05: Retail and Regional Sales Data Analysis - Analytical Views
-- =============================================================================

USE proj05_sales_analytics;

-- 1. Unit Economics & Net Profit View on sales_data
CREATE OR REPLACE VIEW vw_sales_unit_economics AS
SELECT
    Sale_ID,
    Sale_Date,
    Region,
    Sales_Rep,
    Product_Category,
    Customer_Type,
    Payment_Method,
    Sales_Channel,
    Quantity_Sold,
    Unit_Price,
    Unit_Cost,
    Sales_Amount AS gross_sales_amount,
    Discount AS discount_amount,
    (Sales_Amount - Discount) AS net_revenue,
    (Quantity_Sold * Unit_Cost) AS total_cogs,
    ((Sales_Amount - Discount) - (Quantity_Sold * Unit_Cost)) AS net_profit,
    ROUND(
        ((Sales_Amount - Discount) - (Quantity_Sold * Unit_Cost)) * 100.0
        / NULLIF(Sales_Amount - Discount, 0),
        2
    ) AS net_profit_margin_pct
FROM sales_data;
