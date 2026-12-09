
-- =====================================================
-- Query 25: Final Database Reconciliation
-- =====================================================

USE olist_consulting;

WITH Table_Counts AS (
    SELECT 'clean_orders' AS Table_Name,
           COUNT(*) AS Actual_Rows,
           99441 AS Expected_Rows
    FROM clean_orders

    UNION ALL

    SELECT 'clean_order_items',
           COUNT(*), 112650
    FROM clean_order_items

    UNION ALL

    SELECT 'clean_sellers',
           COUNT(*), 3095
    FROM clean_sellers

    UNION ALL

    SELECT 'clean_customers',
           COUNT(*), 99441
    FROM clean_customers

    UNION ALL

    SELECT 'clean_products',
           COUNT(*), 32951
    FROM clean_products

    UNION ALL

    SELECT 'clean_category_translation',
           COUNT(*), 71
    FROM clean_category_translation

    UNION ALL

    SELECT 'clean_reviews_order_level',
           COUNT(*), 98673
    FROM clean_reviews_order_level
)

SELECT
    Table_Name,
    Actual_Rows,
    Expected_Rows,
    Actual_Rows - Expected_Rows AS Difference,
    CASE
        WHEN Actual_Rows = Expected_Rows
        THEN 'PASS'
        ELSE 'REVIEW'
    END AS Validation_Status
FROM Table_Counts;
