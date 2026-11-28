-- =============================================================================
-- Project 05: Retail and Regional Sales Data Analysis - Analytical Queries
-- =============================================================================

USE proj05_sales_analytics;

-- Section 1: Product Category Unit Economics (Gross Sales, Discounts, Net Revenue, COGS, Net Profit)
SELECT
    Product_Category,
    COUNT(*) AS txn_count,
    SUM(Quantity_Sold) AS total_units,
    SUM(gross_sales_amount) AS gross_sales,
    SUM(discount_amount) AS total_discounts,
    SUM(net_revenue) AS net_revenue,
    SUM(total_cogs) AS total_cogs,
    SUM(net_profit) AS total_net_profit,
    ROUND(SUM(net_profit) * 100.0 / NULLIF(SUM(net_revenue), 0), 2) AS category_net_margin_pct
FROM vw_sales_unit_economics
GROUP BY Product_Category
ORDER BY total_net_profit DESC;

-- Section 2: Sales Representative Productivity & Margin Leaderboard
SELECT
    Sales_Rep,
    COUNT(*) AS deals_closed,
    SUM(Quantity_Sold) AS units_sold,
    SUM(gross_sales_amount) AS gross_sales,
    SUM(net_revenue) AS net_revenue,
    SUM(net_profit) AS net_profit_generated,
    ROUND(SUM(net_profit) * 100.0 / NULLIF(SUM(net_revenue), 0), 2) AS rep_net_margin_pct
FROM vw_sales_unit_economics
GROUP BY Sales_Rep
ORDER BY net_profit_generated DESC;

-- Section 3: Chronological Running Total & 3-Transaction Moving Average (Window Functions)
SELECT
    Sale_ID,
    Sale_Date,
    Region,
    Sales_Rep,
    Product_Category,
    gross_sales_amount,
    net_profit,
    SUM(gross_sales_amount) OVER (
        ORDER BY Sale_Date ASC, Sale_ID ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_gross_sales,
    SUM(net_profit) OVER (
        ORDER BY Sale_Date ASC, Sale_ID ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_net_profit,
    ROUND(
        AVG(gross_sales_amount) OVER (
            ORDER BY Sale_Date ASC, Sale_ID ASC
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS moving_avg_3_txns
FROM vw_sales_unit_economics
ORDER BY Sale_Date ASC, Sale_ID ASC;

-- Section 4: NULL-Safe Loyalty Tier Discount Analysis on store_sales
SELECT
    loyalty_status,
    COUNT(*) AS order_count,
    SUM(order_amount) AS gross_order_amount,
    SUM(COALESCE(discount, 0.00)) AS total_discount,
    SUM(order_amount - COALESCE(discount, 0.00)) AS net_order_amount,
    ROUND(AVG(order_amount - COALESCE(discount, 0.00)), 2) AS avg_net_order_value
FROM store_sales
GROUP BY loyalty_status
ORDER BY net_order_amount DESC;
