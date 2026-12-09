
-- =====================================================
-- Query 26: Validate Core Table Relationships
-- =====================================================

USE olist_consulting;

SELECT
    'Orders -> Customers' AS Relationship_Check,
    COUNT(*) AS Child_Rows,
    SUM(c.customer_id IS NULL) AS Unmatched_Rows
FROM clean_orders o
LEFT JOIN clean_customers c
    ON o.customer_id = c.customer_id

UNION ALL

SELECT
    'Order Items -> Orders',
    COUNT(*),
    SUM(o.order_id IS NULL)
FROM clean_order_items oi
LEFT JOIN clean_orders o
    ON oi.order_id = o.order_id

UNION ALL

SELECT
    'Order Items -> Sellers',
    COUNT(*),
    SUM(s.seller_id IS NULL)
FROM clean_order_items oi
LEFT JOIN clean_sellers s
    ON oi.seller_id = s.seller_id

UNION ALL

SELECT
    'Order Items -> Products',
    COUNT(*),
    SUM(p.product_id IS NULL)
FROM clean_order_items oi
LEFT JOIN clean_products p
    ON oi.product_id = p.product_id

UNION ALL

SELECT
    'Reviews -> Orders',
    COUNT(*),
    SUM(o.order_id IS NULL)
FROM clean_reviews_order_level r
LEFT JOIN clean_orders o
    ON r.order_id = o.order_id;
