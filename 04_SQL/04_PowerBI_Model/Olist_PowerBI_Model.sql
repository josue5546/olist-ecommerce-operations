
-- =====================================================
-- BI Query 01:
-- Create Order-Level Power BI Performance View
-- =====================================================

USE olist_consulting;

CREATE OR REPLACE VIEW vw_olist_order_performance AS

WITH Order_Complexity AS (
    SELECT
        oi.order_id,

        COUNT(*) AS Item_Count,

        COUNT(DISTINCT oi.seller_id)
            AS Seller_Count,

        COUNT(DISTINCT p.product_category_reporting)
            AS Category_Count,

        MIN(oi.seller_id) AS Single_Seller_ID,

        MIN(p.product_category_reporting)
            AS Category_Name

    FROM clean_order_items oi

    INNER JOIN clean_products p
        ON oi.product_id = p.product_id

    GROUP BY oi.order_id
)

SELECT
    o.order_id,
    o.customer_id,

    c.customer_state,
    c.customer_city,

    o.order_status,

    DATE(o.order_purchase_timestamp)
        AS Purchase_Date,

    o.order_estimated_delivery_date,
    o.order_delivered_customer_date,

    o.Is_Delivery_Eligible,
    o.Is_Late_Delivery,
    o.Days_Late,

    o.Is_Processing_Eligible,
    o.Is_Shipping_Eligible,

    o.Processing_Time_Days,
    o.Shipping_Time_Days,
    o.Fulfilment_Time_Days,

    CASE
        WHEN r.order_id IS NOT NULL THEN 1
        ELSE 0
    END AS Has_Review,

    r.Is_Dissatisfied,
    r.Lowest_Review_Score,
    r.Review_Count,

    oc.Item_Count,
    oc.Seller_Count,
    oc.Category_Count,

    CASE
        WHEN oc.Seller_Count > 1 THEN 1
        WHEN oc.Seller_Count = 1 THEN 0
        ELSE NULL
    END AS Is_Multi_Seller,

    CASE
        WHEN oc.Category_Count > 1 THEN 1
        WHEN oc.Category_Count = 1 THEN 0
        ELSE NULL
    END AS Is_Multi_Category,

    CASE
        WHEN oc.Category_Count = 1
        THEN oc.Category_Name
        ELSE NULL
    END AS Single_Product_Category,

    CASE
        WHEN oc.Seller_Count = 1
        THEN s.seller_state
        ELSE NULL
    END AS Single_Seller_State

FROM clean_orders o

INNER JOIN clean_customers c
    ON o.customer_id = c.customer_id

LEFT JOIN clean_reviews_order_level r
    ON o.order_id = r.order_id

LEFT JOIN Order_Complexity oc
    ON o.order_id = oc.order_id

LEFT JOIN clean_sellers s
    ON oc.Single_Seller_ID = s.seller_id;



-- =====================================================
-- BI Query 02:
-- Validate Order-Level Power BI View
-- =====================================================

SELECT
    COUNT(*) AS Total_Orders,

    COUNT(DISTINCT order_id) AS Unique_Orders,

    SUM(Is_Delivery_Eligible = 1)
        AS Delivery_Eligible_Orders,

    SUM(Is_Late_Delivery = 1)
        AS Late_Orders,

    SUM(
        Is_Delivery_Eligible = 1
        AND Has_Review = 1
    ) AS Reviewed_Eligible_Orders,

    SUM(
        Is_Delivery_Eligible = 1
        AND Is_Dissatisfied = 1
    ) AS Dissatisfied_Eligible_Orders

FROM vw_olist_order_performance;

