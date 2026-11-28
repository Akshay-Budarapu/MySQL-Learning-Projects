-- Topic: Sorting and Limiting (ORDER BY, LIMIT, OFFSET)
-- Difficulty: Beginner
-- Purpose: Retrieve top-5 highest-cost products in stock with deterministic tie-breaking.
-- Original Archive Reference: a01_products.sql (19 rows)
-- Provenance: Newly developed supplementary query verified against a01_products.

SELECT
    product_id,
    product_name,
    cost AS unit_cost,
    in_stock AS units_available,
    (cost * in_stock) AS inventory_valuation
FROM a01_products
WHERE in_stock > 0
ORDER BY cost DESC, product_id ASC
LIMIT 5 OFFSET 0;
