
-- =====================================================
-- Analysis Query 01: Delivery Performance Baseline
-- =====================================================

USE olist_consulting;

SELECT
    COUNT(*) AS Total_Orders,

    SUM(o.Is_Delivery_Eligible = 1)
        AS Delivery_Eligible_Orders,

    SUM(o.Is_Late_Delivery = 1)
        AS Late_Deliveries,

    SUM(o.Is_Late_Delivery = 0)
        AS On_Time_Or_Early_Orders,

    ROUND(
        100.0 * SUM(o.Is_Late_Delivery = 1)
        / NULLIF(SUM(o.Is_Delivery_Eligible = 1), 0),
        2
    ) AS Late_Delivery_Rate_Pct,

    SUM(
        o.Is_Delivery_Eligible = 1
        AND r.order_id IS NOT NULL
    ) AS Reviewed_Eligible_Orders,

    SUM(
        o.Is_Delivery_Eligible = 1
        AND r.Is_Dissatisfied = 1
    ) AS Dissatisfied_Eligible_Orders

FROM clean_orders o

LEFT JOIN clean_reviews_order_level r
    ON o.order_id = r.order_id;


-- =====================================================
-- Analysis Query 02:
-- Late Delivery vs Customer Dissatisfaction
-- Hypothesis H1
-- =====================================================

USE olist_consulting;

WITH Review_Comparison AS (
    SELECT
        o.Is_Late_Delivery,
        r.Is_Dissatisfied
    FROM clean_orders o
    INNER JOIN clean_reviews_order_level r
        ON o.order_id = r.order_id
    WHERE o.Is_Delivery_Eligible = 1
),

Summary AS (
    SELECT
        SUM(CASE
            WHEN Is_Late_Delivery = 1 THEN 1
            ELSE 0
        END) AS Late_Reviewed_Orders,

        SUM(CASE
            WHEN Is_Late_Delivery = 1
             AND Is_Dissatisfied = 1 THEN 1
            ELSE 0
        END) AS Late_Dissatisfied_Orders,

        SUM(CASE
            WHEN Is_Late_Delivery = 0 THEN 1
            ELSE 0
        END) AS On_Time_Reviewed_Orders,

        SUM(CASE
            WHEN Is_Late_Delivery = 0
             AND Is_Dissatisfied = 1 THEN 1
            ELSE 0
        END) AS On_Time_Dissatisfied_Orders

    FROM Review_Comparison
)

SELECT
    Late_Reviewed_Orders,
    Late_Dissatisfied_Orders,

    ROUND(
        100.0 * Late_Dissatisfied_Orders /
        NULLIF(Late_Reviewed_Orders, 0), 2
    ) AS Late_Dissatisfaction_Rate_Pct,

    On_Time_Reviewed_Orders,
    On_Time_Dissatisfied_Orders,

    ROUND(
        100.0 * On_Time_Dissatisfied_Orders /
        NULLIF(On_Time_Reviewed_Orders, 0), 2
    ) AS On_Time_Dissatisfaction_Rate_Pct,

    ROUND(
        100.0 * (
            Late_Dissatisfied_Orders /
            NULLIF(Late_Reviewed_Orders, 0)
            -
            On_Time_Dissatisfied_Orders /
            NULLIF(On_Time_Reviewed_Orders, 0)
        ), 2
    ) AS Dissatisfaction_Gap_pp

FROM Summary;


-- =====================================================
-- Analysis Query 03:
-- Customer Dissatisfaction by Delivery Delay Severity
-- Hypothesis H1
-- =====================================================

USE olist_consulting;

WITH Delay_Groups AS (
    SELECT
        o.order_id,
        r.Is_Dissatisfied,

        CASE
            WHEN o.Is_Late_Delivery = 0 THEN 0
            WHEN o.Days_Late BETWEEN 1 AND 3 THEN 1
            WHEN o.Days_Late BETWEEN 4 AND 7 THEN 2
            WHEN o.Days_Late BETWEEN 8 AND 14 THEN 3
            WHEN o.Days_Late BETWEEN 15 AND 30 THEN 4
            WHEN o.Days_Late > 30 THEN 5
        END AS Delay_Order,

        CASE
            WHEN o.Is_Late_Delivery = 0
                THEN 'On-time / Early'
            WHEN o.Days_Late BETWEEN 1 AND 3
                THEN '1-3 Days Late'
            WHEN o.Days_Late BETWEEN 4 AND 7
                THEN '4-7 Days Late'
            WHEN o.Days_Late BETWEEN 8 AND 14
                THEN '8-14 Days Late'
            WHEN o.Days_Late BETWEEN 15 AND 30
                THEN '15-30 Days Late'
            WHEN o.Days_Late > 30
                THEN 'Over 30 Days Late'
        END AS Delay_Category

    FROM clean_orders o

    INNER JOIN clean_reviews_order_level r
        ON o.order_id = r.order_id

    WHERE o.Is_Delivery_Eligible = 1
)

SELECT
    Delay_Category,

    COUNT(*) AS Reviewed_Orders,

    SUM(Is_Dissatisfied = 1)
        AS Dissatisfied_Orders,

    ROUND(
        100.0 * SUM(Is_Dissatisfied = 1)
        / NULLIF(COUNT(*), 0),
        2
    ) AS Dissatisfaction_Rate_Pct

FROM Delay_Groups

GROUP BY
    Delay_Order,
    Delay_Category

ORDER BY Delay_Order;


-- =====================================================
-- Analysis Query 04:
-- Processing vs Shipping Performance
-- Hypothesis H2
-- =====================================================

USE olist_consulting;

SELECT
    CASE
        WHEN Is_Late_Delivery = 1
            THEN 'Late'
        ELSE 'On-time / Early'
    END AS Delivery_Status,

    COUNT(*) AS Comparable_Orders,

    ROUND(
        AVG(
            TIMESTAMPDIFF(
                SECOND,
                order_purchase_timestamp,
                order_approved_at
            ) / 86400.0
        ), 2
    ) AS Avg_Approval_Time_Days,

    ROUND(
        AVG(Processing_Time_Days), 2
    ) AS Avg_Processing_Time_Days,

    ROUND(
        AVG(Shipping_Time_Days), 2
    ) AS Avg_Shipping_Time_Days,

    ROUND(
        AVG(Fulfilment_Time_Days), 2
    ) AS Avg_Fulfilment_Time_Days

FROM clean_orders

WHERE Is_Delivery_Eligible = 1
    AND Is_Processing_Eligible = 1
    AND Is_Shipping_Eligible = 1

GROUP BY Is_Late_Delivery

ORDER BY Is_Late_Delivery DESC;


-- =====================================================
-- Analysis Query 05:
-- Median Processing, Shipping and Fulfilment Times
-- Hypothesis H2
-- =====================================================

USE olist_consulting;

WITH Eligible_Orders AS (
    SELECT
        CASE
            WHEN Is_Late_Delivery = 1 THEN 'Late'
            ELSE 'On-time / Early'
        END AS Delivery_Status,

        Processing_Time_Days,
        Shipping_Time_Days,
        Fulfilment_Time_Days

    FROM clean_orders

    WHERE Is_Delivery_Eligible = 1
      AND Is_Processing_Eligible = 1
      AND Is_Shipping_Eligible = 1
),

Ranked_Orders AS (
    SELECT
        Delivery_Status,
        Processing_Time_Days,
        Shipping_Time_Days,
        Fulfilment_Time_Days,

        COUNT(*) OVER (
            PARTITION BY Delivery_Status
        ) AS Group_Count,

        ROW_NUMBER() OVER (
            PARTITION BY Delivery_Status
            ORDER BY Processing_Time_Days
        ) AS Processing_Rank,

        ROW_NUMBER() OVER (
            PARTITION BY Delivery_Status
            ORDER BY Shipping_Time_Days
        ) AS Shipping_Rank,

        ROW_NUMBER() OVER (
            PARTITION BY Delivery_Status
            ORDER BY Fulfilment_Time_Days
        ) AS Fulfilment_Rank

    FROM Eligible_Orders
)

SELECT
    Delivery_Status,

    MAX(Group_Count) AS Comparable_Orders,

    ROUND(AVG(
        CASE
            WHEN Processing_Rank IN (
                FLOOR((Group_Count + 1) / 2),
                FLOOR((Group_Count + 2) / 2)
            )
            THEN Processing_Time_Days
        END
    ), 2) AS Median_Processing_Days,

    ROUND(AVG(
        CASE
            WHEN Shipping_Rank IN (
                FLOOR((Group_Count + 1) / 2),
                FLOOR((Group_Count + 2) / 2)
            )
            THEN Shipping_Time_Days
        END
    ), 2) AS Median_Shipping_Days,

    ROUND(AVG(
        CASE
            WHEN Fulfilment_Rank IN (
                FLOOR((Group_Count + 1) / 2),
                FLOOR((Group_Count + 2) / 2)
            )
            THEN Fulfilment_Time_Days
        END
    ), 2) AS Median_Fulfilment_Days

FROM Ranked_Orders

GROUP BY Delivery_Status

ORDER BY Delivery_Status;


-- =====================================================
-- Analysis Query 06:
-- Carrier Hand-off Timing vs Promised Delivery Date
-- Hypothesis H2
-- =====================================================

USE olist_consulting;

WITH Late_Orders AS (
    SELECT
        order_id,
        DATE(order_estimated_delivery_date)
            AS Promised_Delivery_Date,

        DATE(order_delivered_carrier_date)
            AS Carrier_Handoff_Date,

        Days_Late

    FROM clean_orders

    WHERE Is_Delivery_Eligible = 1
      AND Is_Processing_Eligible = 1
      AND Is_Shipping_Eligible = 1
      AND Is_Late_Delivery = 1
),

Handoff_Groups AS (
    SELECT
        Days_Late,

        CASE
            WHEN Carrier_Handoff_Date < Promised_Delivery_Date
                THEN 'Before Promised Date'

            WHEN Carrier_Handoff_Date = Promised_Delivery_Date
                THEN 'On Promised Date'

            WHEN Carrier_Handoff_Date > Promised_Delivery_Date
                THEN 'After Promised Date'

            ELSE 'Missing / Invalid Date'
        END AS Handoff_Timing

    FROM Late_Orders
)

SELECT
    Handoff_Timing,

    COUNT(*) AS Late_Orders,

    ROUND(
        100.0 * COUNT(*) /
        NULLIF(SUM(COUNT(*)) OVER (), 0),
        2
    ) AS Share_Of_Late_Orders_Pct,

    ROUND(
        AVG(Days_Late), 2
    ) AS Avg_Days_Late

FROM Handoff_Groups

GROUP BY Handoff_Timing

ORDER BY
    CASE Handoff_Timing
        WHEN 'Before Promised Date' THEN 1
        WHEN 'On Promised Date' THEN 2
        WHEN 'After Promised Date' THEN 3
        ELSE 4
    END;


-- =====================================================
-- Analysis Query 07:
-- Remaining Delivery Time at Carrier Hand-off
-- Hypothesis H2
-- =====================================================

USE olist_consulting;

WITH Late_Orders AS (
    SELECT
        order_id,
        Days_Late,
        Shipping_Time_Days,

        DATEDIFF(
            DATE(order_estimated_delivery_date),
            DATE(order_delivered_carrier_date)
        ) AS Days_Remaining

    FROM clean_orders

    WHERE Is_Delivery_Eligible = 1
      AND Is_Processing_Eligible = 1
      AND Is_Shipping_Eligible = 1
      AND Is_Late_Delivery = 1
),

Buffer_Groups AS (
    SELECT
        Days_Late,
        Shipping_Time_Days,

        CASE
            WHEN Days_Remaining < 0 THEN 1
            WHEN Days_Remaining = 0 THEN 2
            WHEN Days_Remaining BETWEEN 1 AND 2 THEN 3
            WHEN Days_Remaining BETWEEN 3 AND 5 THEN 4
            WHEN Days_Remaining BETWEEN 6 AND 10 THEN 5
            ELSE 6
        END AS Group_Order,

        CASE
            WHEN Days_Remaining < 0
                THEN 'After Promised Date'
            WHEN Days_Remaining = 0
                THEN 'On Promised Date'
            WHEN Days_Remaining BETWEEN 1 AND 2
                THEN '1-2 Days Remaining'
            WHEN Days_Remaining BETWEEN 3 AND 5
                THEN '3-5 Days Remaining'
            WHEN Days_Remaining BETWEEN 6 AND 10
                THEN '6-10 Days Remaining'
            ELSE '11+ Days Remaining'
        END AS Delivery_Buffer

    FROM Late_Orders
)

SELECT
    Delivery_Buffer,

    COUNT(*) AS Late_Orders,

    ROUND(
        100.0 * COUNT(*) /
        NULLIF(SUM(COUNT(*)) OVER (), 0),
        2
    ) AS Share_Of_Late_Orders_Pct,

    ROUND(AVG(Days_Late), 2)
        AS Avg_Days_Late,

    ROUND(AVG(Shipping_Time_Days), 2)
        AS Avg_Shipping_Days

FROM Buffer_Groups

GROUP BY
    Group_Order,
    Delivery_Buffer

ORDER BY Group_Order;


-- =====================================================
-- Analysis Query 08:
-- Seller Delivery Performance and Dissatisfaction
-- Hypothesis H3
-- =====================================================

USE olist_consulting;

WITH Single_Seller_Orders AS (
    SELECT
        order_id,
        MIN(seller_id) AS seller_id
    FROM clean_order_items
    GROUP BY order_id
    HAVING COUNT(DISTINCT seller_id) = 1
),

Seller_Performance AS (
    SELECT
        sso.seller_id,

        COUNT(*) AS Eligible_Orders,

        SUM(
            o.Is_Late_Delivery = 1
        ) AS Late_Orders,

        SUM(
            r.order_id IS NOT NULL
        ) AS Reviewed_Orders,

        SUM(
            r.Is_Dissatisfied = 1
        ) AS Dissatisfied_Orders,

        ROUND(
            AVG(
                CASE
                    WHEN o.Is_Late_Delivery = 1
                    THEN o.Days_Late
                END
            ), 2
        ) AS Avg_Days_Late

    FROM Single_Seller_Orders sso

    INNER JOIN clean_orders o
        ON sso.order_id = o.order_id

    LEFT JOIN clean_reviews_order_level r
        ON o.order_id = r.order_id

    WHERE o.Is_Delivery_Eligible = 1

    GROUP BY sso.seller_id

    HAVING COUNT(*) >= 30
)

SELECT
    seller_id,
    Eligible_Orders,
    Late_Orders,

    ROUND(
        100.0 * Late_Orders /
        NULLIF(Eligible_Orders, 0), 2
    ) AS Late_Delivery_Rate_Pct,

    Reviewed_Orders,
    Dissatisfied_Orders,

    ROUND(
        100.0 * Dissatisfied_Orders /
        NULLIF(Reviewed_Orders, 0), 2
    ) AS Dissatisfaction_Rate_Pct,

    Avg_Days_Late

FROM Seller_Performance

ORDER BY
    Late_Orders DESC,
    Late_Delivery_Rate_Pct DESC

LIMIT 15;


-- =====================================================
-- Analysis Query 09:
-- Seller Concentration of Late Deliveries
-- Hypothesis H3
-- =====================================================

USE olist_consulting;

WITH Single_Seller_Orders AS (
    SELECT
        order_id,
        MIN(seller_id) AS seller_id
    FROM clean_order_items
    GROUP BY order_id
    HAVING COUNT(DISTINCT seller_id) = 1
),

Seller_Performance AS (
    SELECT
        sso.seller_id,
        COUNT(*) AS Eligible_Orders,
        SUM(
            CASE WHEN o.Is_Late_Delivery = 1
                 THEN 1 ELSE 0 END
        ) AS Late_Orders
    FROM Single_Seller_Orders sso
    INNER JOIN clean_orders o
        ON sso.order_id = o.order_id
    WHERE o.Is_Delivery_Eligible = 1
    GROUP BY sso.seller_id
),

Qualified_Ranked AS (
    SELECT
        seller_id,
        Eligible_Orders,
        Late_Orders,
        ROW_NUMBER() OVER (
            ORDER BY
                Late_Orders DESC,
                ROUND(
                    100.0 * Late_Orders /
                    NULLIF(Eligible_Orders, 0), 2
                ) DESC,
                seller_id
        ) AS Seller_Rank
    FROM Seller_Performance
    WHERE Eligible_Orders >= 30
),

Cohorts AS (
    SELECT
        1 AS Group_Order,
        'All Single-Seller Orders' AS Seller_Group,
        Eligible_Orders,
        Late_Orders
    FROM Seller_Performance

    UNION ALL

    SELECT
        2,
        'Sellers with 30+ Orders',
        Eligible_Orders,
        Late_Orders
    FROM Qualified_Ranked

    UNION ALL

    SELECT
        3,
        'Top 15 Sellers',
        Eligible_Orders,
        Late_Orders
    FROM Qualified_Ranked
    WHERE Seller_Rank <= 15
)

SELECT
    Seller_Group,
    COUNT(*) AS Seller_Count,
    SUM(Eligible_Orders) AS Eligible_Orders,
    SUM(Late_Orders) AS Late_Orders,

    ROUND(
        100.0 * SUM(Late_Orders) /
        NULLIF(SUM(Eligible_Orders), 0), 2
    ) AS Late_Delivery_Rate_Pct,

    ROUND(
        100.0 * SUM(Late_Orders) /
        NULLIF(
            (SELECT SUM(Late_Orders)
             FROM Seller_Performance), 0
        ), 2
    ) AS Share_Of_Single_Seller_Late_Pct,

    ROUND(
        100.0 * SUM(Late_Orders) /
        NULLIF(
            (SELECT SUM(Is_Late_Delivery = 1)
             FROM clean_orders
             WHERE Is_Delivery_Eligible = 1), 0
        ), 2
    ) AS Share_Of_All_Late_Orders_Pct

FROM Cohorts
GROUP BY Group_Order, Seller_Group
ORDER BY Group_Order;


-- =====================================================
-- Analysis Query 10:
-- High-Risk Seller Performance Ranking
-- Hypothesis H3
-- =====================================================

USE olist_consulting;

WITH Single_Seller_Orders AS (
    SELECT
        order_id,
        MIN(seller_id) AS seller_id
    FROM clean_order_items
    GROUP BY order_id
    HAVING COUNT(DISTINCT seller_id) = 1
),

Marketplace_Baseline AS (
    SELECT
        100.0 * SUM(Is_Late_Delivery = 1)
        / NULLIF(COUNT(*), 0)
            AS Marketplace_Late_Rate
    FROM clean_orders
    WHERE Is_Delivery_Eligible = 1
),

Seller_Performance AS (
    SELECT
        sso.seller_id,

        COUNT(*) AS Eligible_Orders,

        SUM(
            CASE WHEN o.Is_Late_Delivery = 1
                 THEN 1 ELSE 0 END
        ) AS Late_Orders,

        COUNT(r.order_id) AS Reviewed_Orders,

        SUM(
            CASE WHEN r.Is_Dissatisfied = 1
                 THEN 1 ELSE 0 END
        ) AS Dissatisfied_Orders,

        ROUND(
            AVG(
                CASE
                    WHEN o.Is_Late_Delivery = 1
                    THEN o.Days_Late
                END
            ), 2
        ) AS Avg_Days_Late

    FROM Single_Seller_Orders sso

    INNER JOIN clean_orders o
        ON sso.order_id = o.order_id

    LEFT JOIN clean_reviews_order_level r
        ON o.order_id = r.order_id

    WHERE o.Is_Delivery_Eligible = 1

    GROUP BY sso.seller_id

    HAVING COUNT(*) >= 100
)

SELECT
    sp.seller_id,
    sp.Eligible_Orders,
    sp.Late_Orders,

    ROUND(
        100.0 * sp.Late_Orders /
        NULLIF(sp.Eligible_Orders, 0), 2
    ) AS Late_Delivery_Rate_Pct,

    ROUND(
        100.0 * sp.Late_Orders /
        NULLIF(sp.Eligible_Orders, 0)
        - mb.Marketplace_Late_Rate, 2
    ) AS Late_Rate_Gap_vs_Market_pp,

    sp.Reviewed_Orders,
    sp.Dissatisfied_Orders,

    ROUND(
        100.0 * sp.Dissatisfied_Orders /
        NULLIF(sp.Reviewed_Orders, 0), 2
    ) AS Dissatisfaction_Rate_Pct,

    sp.Avg_Days_Late

FROM Seller_Performance sp
CROSS JOIN Marketplace_Baseline mb

ORDER BY
    Late_Delivery_Rate_Pct DESC,
    Late_Orders DESC,
    sp.seller_id

LIMIT 15;


-- =====================================================
-- Analysis Query 11:
-- Customer Dissatisfaction Among High-Risk Sellers
-- Hypothesis H3
-- =====================================================

USE olist_consulting;

WITH Single_Seller_Orders AS (
    SELECT
        order_id,
        MIN(seller_id) AS seller_id
    FROM clean_order_items
    GROUP BY order_id
    HAVING COUNT(DISTINCT seller_id) = 1
),

Seller_Performance AS (
    SELECT
        sso.seller_id,
        COUNT(*) AS Eligible_Orders,
        SUM(o.Is_Late_Delivery = 1) AS Late_Orders
    FROM Single_Seller_Orders sso
    INNER JOIN clean_orders o
        ON sso.order_id = o.order_id
    WHERE o.Is_Delivery_Eligible = 1
    GROUP BY sso.seller_id
    HAVING COUNT(*) >= 100
),

Ranked_Sellers AS (
    SELECT
        seller_id,
        Eligible_Orders,
        Late_Orders,

        ROW_NUMBER() OVER (
            ORDER BY
                ROUND(
                    100.0 * Late_Orders /
                    NULLIF(Eligible_Orders, 0), 2
                ) DESC,
                Late_Orders DESC,
                seller_id
        ) AS Seller_Rank

    FROM Seller_Performance
),

Seller_Review_Comparison AS (
    SELECT
        rs.Seller_Rank,
        rs.seller_id,
        rs.Eligible_Orders,
        rs.Late_Orders,

        SUM(
            o.Is_Late_Delivery = 1
            AND r.order_id IS NOT NULL
        ) AS Late_Reviewed_Orders,

        SUM(
            o.Is_Late_Delivery = 1
            AND r.Is_Dissatisfied = 1
        ) AS Late_Dissatisfied_Orders,

        SUM(
            o.Is_Late_Delivery = 0
            AND r.order_id IS NOT NULL
        ) AS On_Time_Reviewed_Orders,

        SUM(
            o.Is_Late_Delivery = 0
            AND r.Is_Dissatisfied = 1
        ) AS On_Time_Dissatisfied_Orders

    FROM Ranked_Sellers rs

    INNER JOIN Single_Seller_Orders sso
        ON rs.seller_id = sso.seller_id

    INNER JOIN clean_orders o
        ON sso.order_id = o.order_id

    LEFT JOIN clean_reviews_order_level r
        ON o.order_id = r.order_id

    WHERE rs.Seller_Rank <= 15
      AND o.Is_Delivery_Eligible = 1

    GROUP BY
        rs.Seller_Rank,
        rs.seller_id,
        rs.Eligible_Orders,
        rs.Late_Orders
)

SELECT
    Seller_Rank,
    seller_id,
    Eligible_Orders,
    Late_Orders,

    Late_Reviewed_Orders,
    Late_Dissatisfied_Orders,

    ROUND(
        100.0 * Late_Dissatisfied_Orders /
        NULLIF(Late_Reviewed_Orders, 0), 2
    ) AS Late_Dissatisfaction_Rate_Pct,

    On_Time_Reviewed_Orders,
    On_Time_Dissatisfied_Orders,

    ROUND(
        100.0 * On_Time_Dissatisfied_Orders /
        NULLIF(On_Time_Reviewed_Orders, 0), 2
    ) AS On_Time_Dissatisfaction_Rate_Pct

FROM Seller_Review_Comparison

ORDER BY Seller_Rank;


-- =====================================================
-- Analysis Query 12:
-- High-Risk Sellers vs Other Single-Seller Orders
-- Hypothesis H3
-- =====================================================

USE olist_consulting;

WITH Single_Seller_Orders AS (
    SELECT
        order_id,
        MIN(seller_id) AS seller_id
    FROM clean_order_items
    GROUP BY order_id
    HAVING COUNT(DISTINCT seller_id) = 1
),

Seller_Performance AS (
    SELECT
        sso.seller_id,
        COUNT(*) AS Eligible_Orders,
        SUM(o.Is_Late_Delivery = 1) AS Late_Orders
    FROM Single_Seller_Orders sso
    INNER JOIN clean_orders o
        ON sso.order_id = o.order_id
    WHERE o.Is_Delivery_Eligible = 1
    GROUP BY sso.seller_id
    HAVING COUNT(*) >= 100
),

Ranked_Sellers AS (
    SELECT
        seller_id,

        ROW_NUMBER() OVER (
            ORDER BY
                ROUND(
                    100.0 * Late_Orders /
                    NULLIF(Eligible_Orders, 0), 2
                ) DESC,
                Late_Orders DESC,
                seller_id
        ) AS Seller_Rank

    FROM Seller_Performance
),

High_Risk_Sellers AS (
    SELECT seller_id
    FROM Ranked_Sellers
    WHERE Seller_Rank <= 15
),

Comparison AS (
    SELECT
        CASE
            WHEN hrs.seller_id IS NOT NULL
                THEN 'Top 15 High-Risk Sellers'
            ELSE 'Other Single-Seller Orders'
        END AS Seller_Group,

        o.Is_Late_Delivery,
        r.order_id AS Reviewed_Order_ID,
        r.Is_Dissatisfied

    FROM Single_Seller_Orders sso

    INNER JOIN clean_orders o
        ON sso.order_id = o.order_id

    LEFT JOIN High_Risk_Sellers hrs
        ON sso.seller_id = hrs.seller_id

    LEFT JOIN clean_reviews_order_level r
        ON o.order_id = r.order_id

    WHERE o.Is_Delivery_Eligible = 1
)

SELECT
    Seller_Group,

    COUNT(*) AS Eligible_Orders,

    SUM(Is_Late_Delivery = 1) AS Late_Orders,

    ROUND(
        100.0 * SUM(Is_Late_Delivery = 1) /
        NULLIF(COUNT(*), 0), 2
    ) AS Late_Delivery_Rate_Pct,

    COUNT(Reviewed_Order_ID) AS Reviewed_Orders,

    SUM(
        CASE WHEN Is_Dissatisfied = 1
            THEN 1 ELSE 0 END
    ) AS Dissatisfied_Orders,

    ROUND(
        100.0 * SUM(
            CASE WHEN Is_Dissatisfied = 1
                THEN 1 ELSE 0 END
        ) /
        NULLIF(COUNT(Reviewed_Order_ID), 0), 2
    ) AS Overall_Dissatisfaction_Rate_Pct,

    ROUND(
        100.0 * SUM(
            CASE WHEN Is_Late_Delivery = 1
                  AND Is_Dissatisfied = 1
                THEN 1 ELSE 0 END
        ) /
        NULLIF(SUM(
            CASE WHEN Is_Late_Delivery = 1
                  AND Reviewed_Order_ID IS NOT NULL
                THEN 1 ELSE 0 END
        ), 0), 2
    ) AS Late_Dissatisfaction_Rate_Pct,

    ROUND(
        100.0 * SUM(
            CASE WHEN Is_Late_Delivery = 0
                  AND Is_Dissatisfied = 1
                THEN 1 ELSE 0 END
        ) /
        NULLIF(SUM(
            CASE WHEN Is_Late_Delivery = 0
                  AND Reviewed_Order_ID IS NOT NULL
                THEN 1 ELSE 0 END
        ), 0), 2
    ) AS On_Time_Dissatisfaction_Rate_Pct

FROM Comparison

GROUP BY Seller_Group

ORDER BY
    CASE Seller_Group
        WHEN 'Top 15 High-Risk Sellers' THEN 1
        ELSE 2
    END;


-- =====================================================
-- Analysis Query 13:
-- Regional Delivery and Customer Satisfaction
-- Customer Destination State
-- =====================================================

USE olist_consulting;

SELECT
    CASE
        WHEN GROUPING(c.customer_state) = 1
            THEN 'ALL STATES'
        ELSE c.customer_state
    END AS Customer_State,

    COUNT(*) AS Eligible_Orders,

    SUM(
        CASE WHEN o.Is_Late_Delivery = 1
            THEN 1 ELSE 0 END
    ) AS Late_Orders,

    ROUND(
        100.0 * SUM(o.Is_Late_Delivery = 1)
        / NULLIF(COUNT(*), 0), 2
    ) AS Late_Delivery_Rate_Pct,

    COUNT(r.order_id) AS Reviewed_Orders,

    SUM(
        CASE WHEN r.Is_Dissatisfied = 1
            THEN 1 ELSE 0 END
    ) AS Dissatisfied_Orders,

    ROUND(
        100.0 * SUM(r.Is_Dissatisfied = 1)
        / NULLIF(COUNT(r.order_id), 0), 2
    ) AS Dissatisfaction_Rate_Pct,

    ROUND(
        AVG(
            CASE
                WHEN o.Is_Late_Delivery = 1
                THEN o.Days_Late
            END
        ), 2
    ) AS Avg_Days_Late

FROM clean_orders o

INNER JOIN clean_customers c
    ON o.customer_id = c.customer_id

LEFT JOIN clean_reviews_order_level r
    ON o.order_id = r.order_id

WHERE o.Is_Delivery_Eligible = 1

GROUP BY c.customer_state WITH ROLLUP;


-- =====================================================
-- Analysis Query 14:
-- Same-State vs Cross-State Delivery Performance
-- Hypothesis H2 / Regional Analysis
-- =====================================================

USE olist_consulting;

WITH Single_Seller_Orders AS (
    SELECT
        order_id,
        MIN(seller_id) AS seller_id
    FROM clean_order_items
    GROUP BY order_id
    HAVING COUNT(DISTINCT seller_id) = 1
),

Delivery_Comparison AS (
    SELECT
        CASE
            WHEN s.seller_state = c.customer_state
                THEN 'Same-State'
            ELSE 'Cross-State'
        END AS Delivery_Route,

        o.Is_Late_Delivery,
        o.Is_Shipping_Eligible,
        o.Shipping_Time_Days,

        r.order_id AS Reviewed_Order_ID,
        r.Is_Dissatisfied

    FROM Single_Seller_Orders sso

    INNER JOIN clean_orders o
        ON sso.order_id = o.order_id

    INNER JOIN clean_sellers s
        ON sso.seller_id = s.seller_id

    INNER JOIN clean_customers c
        ON o.customer_id = c.customer_id

    LEFT JOIN clean_reviews_order_level r
        ON o.order_id = r.order_id

    WHERE o.Is_Delivery_Eligible = 1
)

SELECT
    Delivery_Route,

    COUNT(*) AS Eligible_Orders,

    SUM(
        CASE WHEN Is_Late_Delivery = 1
             THEN 1 ELSE 0 END
    ) AS Late_Orders,

    ROUND(
        100.0 * SUM(
            CASE WHEN Is_Late_Delivery = 1
                 THEN 1 ELSE 0 END
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS Late_Delivery_Rate_Pct,

    COUNT(Reviewed_Order_ID) AS Reviewed_Orders,

    SUM(
        CASE WHEN Is_Dissatisfied = 1
             THEN 1 ELSE 0 END
    ) AS Dissatisfied_Orders,

    ROUND(
        100.0 * SUM(
            CASE WHEN Is_Dissatisfied = 1
                 THEN 1 ELSE 0 END
        ) / NULLIF(COUNT(Reviewed_Order_ID), 0),
        2
    ) AS Dissatisfaction_Rate_Pct,

    SUM(
        CASE WHEN Is_Shipping_Eligible = 1
             THEN 1 ELSE 0 END
    ) AS Shipping_Eligible_Orders,

    ROUND(
        AVG(
            CASE
                WHEN Is_Shipping_Eligible = 1
                THEN Shipping_Time_Days
            END
        ), 2
    ) AS Avg_Shipping_Days

FROM Delivery_Comparison

GROUP BY Delivery_Route

ORDER BY Delivery_Route;


-- =====================================================
-- Analysis Query 15:
-- Interstate Delivery Route Performance
-- Regional Logistics Analysis
-- =====================================================

USE olist_consulting;

WITH Single_Seller_Orders AS (
    SELECT
        order_id,
        MIN(seller_id) AS seller_id
    FROM clean_order_items
    GROUP BY order_id
    HAVING COUNT(DISTINCT seller_id) = 1
),

Route_Performance AS (
    SELECT
        s.seller_state AS Origin_State,
        c.customer_state AS Destination_State,

        COUNT(*) AS Eligible_Orders,

        SUM(
            CASE WHEN o.Is_Late_Delivery = 1
                 THEN 1 ELSE 0 END
        ) AS Late_Orders,

        COUNT(r.order_id) AS Reviewed_Orders,

        SUM(
            CASE WHEN r.Is_Dissatisfied = 1
                 THEN 1 ELSE 0 END
        ) AS Dissatisfied_Orders,

        ROUND(
            AVG(
                CASE
                    WHEN o.Is_Shipping_Eligible = 1
                    THEN o.Shipping_Time_Days
                END
            ), 2
        ) AS Avg_Shipping_Days

    FROM Single_Seller_Orders sso

    INNER JOIN clean_orders o
        ON sso.order_id = o.order_id

    INNER JOIN clean_sellers s
        ON sso.seller_id = s.seller_id

    INNER JOIN clean_customers c
        ON o.customer_id = c.customer_id

    LEFT JOIN clean_reviews_order_level r
        ON o.order_id = r.order_id

    WHERE o.Is_Delivery_Eligible = 1
      AND s.seller_state <> c.customer_state

    GROUP BY
        s.seller_state,
        c.customer_state

    HAVING COUNT(*) >= 100
)

SELECT
    Origin_State,
    Destination_State,
    Eligible_Orders,
    Late_Orders,

    ROUND(
        100.0 * Late_Orders /
        NULLIF(Eligible_Orders, 0), 2
    ) AS Late_Delivery_Rate_Pct,

    Reviewed_Orders,

    ROUND(
        100.0 * Dissatisfied_Orders /
        NULLIF(Reviewed_Orders, 0), 2
    ) AS Dissatisfaction_Rate_Pct,

    Avg_Shipping_Days

FROM Route_Performance

ORDER BY
    Late_Orders DESC,
    Late_Delivery_Rate_Pct DESC,
    Origin_State,
    Destination_State

LIMIT 15;


-- =====================================================
-- Analysis Query 16:
-- High-Risk Interstate Route Ranking
-- Regional Logistics Analysis
-- =====================================================

USE olist_consulting;

WITH Single_Seller_Orders AS (
    SELECT
        order_id,
        MIN(seller_id) AS seller_id
    FROM clean_order_items
    GROUP BY order_id
    HAVING COUNT(DISTINCT seller_id) = 1
),

Cross_State_Orders AS (
    SELECT
        s.seller_state AS Origin_State,
        c.customer_state AS Destination_State,
        o.Is_Late_Delivery,
        o.Is_Shipping_Eligible,
        o.Shipping_Time_Days,
        r.order_id AS Reviewed_Order_ID,
        r.Is_Dissatisfied

    FROM Single_Seller_Orders sso

    INNER JOIN clean_orders o
        ON sso.order_id = o.order_id

    INNER JOIN clean_sellers s
        ON sso.seller_id = s.seller_id

    INNER JOIN clean_customers c
        ON o.customer_id = c.customer_id

    LEFT JOIN clean_reviews_order_level r
        ON o.order_id = r.order_id

    WHERE o.Is_Delivery_Eligible = 1
      AND s.seller_state <> c.customer_state
),

Cross_State_Baseline AS (
    SELECT
        100.0 * SUM(Is_Late_Delivery = 1)
        / NULLIF(COUNT(*), 0)
            AS Baseline_Late_Rate
    FROM Cross_State_Orders
),

Route_Performance AS (
    SELECT
        Origin_State,
        Destination_State,

        COUNT(*) AS Eligible_Orders,

        SUM(Is_Late_Delivery = 1) AS Late_Orders,

        COUNT(Reviewed_Order_ID) AS Reviewed_Orders,

        SUM(
            CASE WHEN Is_Dissatisfied = 1
                 THEN 1 ELSE 0 END
        ) AS Dissatisfied_Orders,

        ROUND(
            AVG(
                CASE
                    WHEN Is_Shipping_Eligible = 1
                    THEN Shipping_Time_Days
                END
            ), 2
        ) AS Avg_Shipping_Days

    FROM Cross_State_Orders

    GROUP BY
        Origin_State,
        Destination_State

    HAVING COUNT(*) >= 200
)

SELECT
    rp.Origin_State,
    rp.Destination_State,
    rp.Eligible_Orders,
    rp.Late_Orders,

    ROUND(
        100.0 * rp.Late_Orders /
        NULLIF(rp.Eligible_Orders, 0), 2
    ) AS Late_Delivery_Rate_Pct,

    ROUND(
        100.0 * rp.Late_Orders /
        NULLIF(rp.Eligible_Orders, 0)
        - cb.Baseline_Late_Rate, 2
    ) AS Gap_vs_Cross_State_pp,

    rp.Reviewed_Orders,

    ROUND(
        100.0 * rp.Dissatisfied_Orders /
        NULLIF(rp.Reviewed_Orders, 0), 2
    ) AS Dissatisfaction_Rate_Pct,

    rp.Avg_Shipping_Days

FROM Route_Performance rp

CROSS JOIN Cross_State_Baseline cb

ORDER BY
    100.0 * rp.Late_Orders /
        NULLIF(rp.Eligible_Orders, 0) DESC,
    rp.Late_Orders DESC,
    rp.Origin_State,
    rp.Destination_State

LIMIT 15;


-- =====================================================
-- Analysis Query 17:
-- Product Category Delivery and Satisfaction Performance
-- Operational Segmentation
-- =====================================================

USE olist_consulting;

WITH Order_Categories AS (
    SELECT
        oi.order_id,

        MIN(p.product_category_reporting)
            AS Product_Category,

        COUNT(DISTINCT p.product_category_reporting)
            AS Distinct_Categories

    FROM clean_order_items oi

    INNER JOIN clean_products p
        ON oi.product_id = p.product_id

    GROUP BY oi.order_id
),

Single_Category_Orders AS (
    SELECT
        order_id,
        Product_Category
    FROM Order_Categories
    WHERE Distinct_Categories = 1
),

Category_Performance AS (
    SELECT
        sco.Product_Category,

        COUNT(*) AS Eligible_Orders,

        SUM(
            CASE WHEN o.Is_Late_Delivery = 1
                 THEN 1 ELSE 0 END
        ) AS Late_Orders,

        COUNT(r.order_id) AS Reviewed_Orders,

        SUM(
            CASE WHEN r.Is_Dissatisfied = 1
                 THEN 1 ELSE 0 END
        ) AS Dissatisfied_Orders,

        ROUND(
            AVG(
                CASE
                    WHEN o.Is_Late_Delivery = 1
                    THEN o.Days_Late
                END
            ), 2
        ) AS Avg_Days_Late

    FROM Single_Category_Orders sco

    INNER JOIN clean_orders o
        ON sco.order_id = o.order_id

    LEFT JOIN clean_reviews_order_level r
        ON o.order_id = r.order_id

    WHERE o.Is_Delivery_Eligible = 1

    GROUP BY sco.Product_Category

    HAVING COUNT(*) >= 100
)

SELECT
    Product_Category,
    Eligible_Orders,
    Late_Orders,

    ROUND(
        100.0 * Late_Orders /
        NULLIF(Eligible_Orders, 0), 2
    ) AS Late_Delivery_Rate_Pct,

    Reviewed_Orders,
    Dissatisfied_Orders,

    ROUND(
        100.0 * Dissatisfied_Orders /
        NULLIF(Reviewed_Orders, 0), 2
    ) AS Dissatisfaction_Rate_Pct,

    Avg_Days_Late

FROM Category_Performance

ORDER BY
    Late_Orders DESC,
    Late_Delivery_Rate_Pct DESC,
    Product_Category

LIMIT 15;


-- =====================================================
-- Analysis Query 18:
-- High-Risk Product Category Ranking
-- Operational Segmentation
-- =====================================================

USE olist_consulting;

WITH Order_Categories AS (
    SELECT
        oi.order_id,
        MIN(p.product_category_reporting)
            AS Product_Category,
        COUNT(DISTINCT p.product_category_reporting)
            AS Distinct_Categories
    FROM clean_order_items oi
    INNER JOIN clean_products p
        ON oi.product_id = p.product_id
    GROUP BY oi.order_id
),

Single_Category_Orders AS (
    SELECT
        order_id,
        Product_Category
    FROM Order_Categories
    WHERE Distinct_Categories = 1
),

Category_Orders AS (
    SELECT
        sco.Product_Category,
        o.Is_Late_Delivery,
        o.Days_Late,
        r.order_id AS Reviewed_Order_ID,
        r.Is_Dissatisfied
    FROM Single_Category_Orders sco
    INNER JOIN clean_orders o
        ON sco.order_id = o.order_id
    LEFT JOIN clean_reviews_order_level r
        ON o.order_id = r.order_id
    WHERE o.Is_Delivery_Eligible = 1
),

Category_Baseline AS (
    SELECT
        100.0 * SUM(Is_Late_Delivery = 1)
        / NULLIF(COUNT(*), 0)
            AS Baseline_Late_Rate
    FROM Category_Orders
),

Category_Performance AS (
    SELECT
        Product_Category,

        COUNT(*) AS Eligible_Orders,

        SUM(Is_Late_Delivery = 1)
            AS Late_Orders,

        COUNT(Reviewed_Order_ID)
            AS Reviewed_Orders,

        SUM(
            CASE WHEN Is_Dissatisfied = 1
                 THEN 1 ELSE 0 END
        ) AS Dissatisfied_Orders,

        ROUND(
            AVG(
                CASE WHEN Is_Late_Delivery = 1
                     THEN Days_Late END
            ), 2
        ) AS Avg_Days_Late

    FROM Category_Orders

    GROUP BY Product_Category

    HAVING COUNT(*) >= 200
)

SELECT
    cp.Product_Category,
    cp.Eligible_Orders,
    cp.Late_Orders,

    ROUND(
        100.0 * cp.Late_Orders /
        NULLIF(cp.Eligible_Orders, 0), 2
    ) AS Late_Delivery_Rate_Pct,

    ROUND(
        100.0 * cp.Late_Orders /
        NULLIF(cp.Eligible_Orders, 0)
        - cb.Baseline_Late_Rate, 2
    ) AS Gap_vs_Category_Baseline_pp,

    cp.Reviewed_Orders,
    cp.Dissatisfied_Orders,

    ROUND(
        100.0 * cp.Dissatisfied_Orders /
        NULLIF(cp.Reviewed_Orders, 0), 2
    ) AS Dissatisfaction_Rate_Pct,

    cp.Avg_Days_Late

FROM Category_Performance cp

CROSS JOIN Category_Baseline cb

ORDER BY
    100.0 * cp.Late_Orders /
        NULLIF(cp.Eligible_Orders, 0) DESC,
    cp.Late_Orders DESC,
    cp.Product_Category

LIMIT 15;


-- =====================================================
-- Analysis Query 19:
-- Product Category Analysis Coverage and Reconciliation
-- =====================================================

USE olist_consulting;

WITH Order_Category_Counts AS (
    SELECT
        oi.order_id,
        COUNT(DISTINCT p.product_category_reporting)
            AS Distinct_Categories

    FROM clean_order_items oi

    INNER JOIN clean_products p
        ON oi.product_id = p.product_id

    GROUP BY oi.order_id
),

Classified_Orders AS (
    SELECT
        o.order_id,
        o.Is_Late_Delivery,
        r.order_id AS Reviewed_Order_ID,
        r.Is_Dissatisfied,

        CASE
            WHEN occ.order_id IS NULL
                THEN 1

            WHEN occ.Distinct_Categories = 0
                THEN 2

            WHEN occ.Distinct_Categories = 1
                THEN 3

            ELSE 4
        END AS Group_Order,

        CASE
            WHEN occ.order_id IS NULL
                THEN 'No Order Items'

            WHEN occ.Distinct_Categories = 0
                THEN 'No Reporting Category'

            WHEN occ.Distinct_Categories = 1
                THEN 'Single-Category Orders'

            ELSE 'Multi-Category Orders'
        END AS Category_Coverage

    FROM clean_orders o

    LEFT JOIN Order_Category_Counts occ
        ON o.order_id = occ.order_id

    LEFT JOIN clean_reviews_order_level r
        ON o.order_id = r.order_id

    WHERE o.Is_Delivery_Eligible = 1
)

SELECT
    Category_Coverage,

    COUNT(*) AS Eligible_Orders,

    SUM(Is_Late_Delivery = 1)
        AS Late_Orders,

    ROUND(
        100.0 * SUM(Is_Late_Delivery = 1)
        / NULLIF(COUNT(*), 0), 2
    ) AS Late_Delivery_Rate_Pct,

    COUNT(Reviewed_Order_ID)
        AS Reviewed_Orders,

    SUM(
        CASE
            WHEN Is_Dissatisfied = 1
            THEN 1 ELSE 0
        END
    ) AS Dissatisfied_Orders,

    ROUND(
        100.0 * COUNT(*) /
        NULLIF(SUM(COUNT(*)) OVER (), 0),
        2
    ) AS Share_Of_Eligible_Orders_Pct

FROM Classified_Orders

GROUP BY
    Group_Order,
    Category_Coverage

ORDER BY Group_Order;


-- =====================================================
-- Analysis Query 20:
-- Multi-Category Order Dissatisfaction Investigation
-- =====================================================

USE olist_consulting;

WITH Order_Complexity AS (
    SELECT
        oi.order_id,

        COUNT(*) AS Item_Count,

        COUNT(DISTINCT oi.seller_id)
            AS Seller_Count,

        COUNT(DISTINCT p.product_category_reporting)
            AS Category_Count

    FROM clean_order_items oi

    INNER JOIN clean_products p
        ON oi.product_id = p.product_id

    GROUP BY oi.order_id
),

Order_Comparison AS (
    SELECT
        CASE
            WHEN oc.Category_Count = 1
                THEN 'Single-Category'
            WHEN oc.Category_Count > 1
                THEN 'Multi-Category'
            ELSE 'Unclassified / No Items'
        END AS Category_Group,

        CASE
            WHEN o.Is_Late_Delivery = 1
                THEN 'Late'
            ELSE 'On-time / Early'
        END AS Delivery_Status,

        r.order_id AS Reviewed_Order_ID,
        r.Is_Dissatisfied,
        r.Review_Count,
        oc.Item_Count,
        oc.Seller_Count

    FROM clean_orders o

    LEFT JOIN Order_Complexity oc
        ON o.order_id = oc.order_id

    LEFT JOIN clean_reviews_order_level r
        ON o.order_id = r.order_id

    WHERE o.Is_Delivery_Eligible = 1
)

SELECT
    Category_Group,
    Delivery_Status,

    COUNT(*) AS Eligible_Orders,

    COUNT(Reviewed_Order_ID) AS Reviewed_Orders,

    SUM(
        CASE
            WHEN Is_Dissatisfied = 1 THEN 1
            ELSE 0
        END
    ) AS Dissatisfied_Orders,

    ROUND(
        100.0 * SUM(
            CASE WHEN Is_Dissatisfied = 1
                THEN 1 ELSE 0 END
        ) / NULLIF(COUNT(Reviewed_Order_ID), 0),
        2
    ) AS Dissatisfaction_Rate_Pct,

    SUM(
        CASE
            WHEN Review_Count > 1 THEN 1
            ELSE 0
        END
    ) AS Multiple_Review_Orders,

    SUM(
        CASE
            WHEN Seller_Count > 1 THEN 1
            ELSE 0
        END
    ) AS Multi_Seller_Orders,

    ROUND(AVG(Item_Count), 2)
        AS Avg_Items_Per_Order

FROM Order_Comparison

GROUP BY
    Category_Group,
    Delivery_Status

ORDER BY
    CASE Category_Group
        WHEN 'Single-Category' THEN 1
        WHEN 'Multi-Category' THEN 2
        ELSE 3
    END,
    CASE Delivery_Status
        WHEN 'On-time / Early' THEN 1
        ELSE 2
    END;


-- =====================================================
-- Analysis Query 21:
-- Multi-Seller vs Multi-Category Customer Dissatisfaction
-- On-Time / Early Deliveries Only
-- =====================================================

USE olist_consulting;

WITH Order_Complexity AS (
    SELECT
        oi.order_id,

        COUNT(*) AS Item_Count,

        COUNT(DISTINCT oi.seller_id)
            AS Seller_Count,

        COUNT(DISTINCT p.product_category_reporting)
            AS Category_Count

    FROM clean_order_items oi

    INNER JOIN clean_products p
        ON oi.product_id = p.product_id

    GROUP BY oi.order_id
),

On_Time_Orders AS (
    SELECT
        CASE
            WHEN oc.Category_Count = 1
                THEN 'Single-Category'
            ELSE 'Multi-Category'
        END AS Category_Group,

        CASE
            WHEN oc.Seller_Count = 1
                THEN 'Single-Seller'
            ELSE 'Multi-Seller'
        END AS Seller_Group,

        o.order_id,
        r.order_id AS Reviewed_Order_ID,
        r.Is_Dissatisfied,
        r.Review_Count,
        oc.Item_Count

    FROM clean_orders o

    INNER JOIN Order_Complexity oc
        ON o.order_id = oc.order_id

    LEFT JOIN clean_reviews_order_level r
        ON o.order_id = r.order_id

    WHERE o.Is_Delivery_Eligible = 1
      AND o.Is_Late_Delivery = 0
)

SELECT
    Category_Group,
    Seller_Group,

    COUNT(*) AS Eligible_Orders,

    COUNT(Reviewed_Order_ID)
        AS Reviewed_Orders,

    SUM(
        CASE
            WHEN Is_Dissatisfied = 1
            THEN 1 ELSE 0
        END
    ) AS Dissatisfied_Orders,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN Is_Dissatisfied = 1
                THEN 1 ELSE 0
            END
        ) / NULLIF(COUNT(Reviewed_Order_ID), 0),
        2
    ) AS Dissatisfaction_Rate_Pct,

    SUM(
        CASE
            WHEN Review_Count > 1
            THEN 1 ELSE 0
        END
    ) AS Multiple_Review_Orders,

    ROUND(AVG(Item_Count), 2)
        AS Avg_Items_Per_Order

FROM On_Time_Orders

GROUP BY
    Category_Group,
    Seller_Group

ORDER BY
    CASE Category_Group
        WHEN 'Single-Category' THEN 1
        ELSE 2
    END,
    CASE Seller_Group
        WHEN 'Single-Seller' THEN 1
        ELSE 2
    END;


-- =====================================================
-- Analysis Query 22:
-- Customer Dissatisfaction for Exactly Two-Item Orders
-- On-Time / Early Deliveries Only
-- =====================================================

USE olist_consulting;

WITH Order_Complexity AS (
    SELECT
        oi.order_id,

        COUNT(*) AS Item_Count,

        COUNT(DISTINCT oi.seller_id)
            AS Seller_Count,

        COUNT(DISTINCT p.product_category_reporting)
            AS Category_Count

    FROM clean_order_items oi

    INNER JOIN clean_products p
        ON oi.product_id = p.product_id

    GROUP BY oi.order_id
),

Two_Item_Orders AS (
    SELECT
        CASE
            WHEN oc.Category_Count = 1
                THEN 'Single-Category'
            ELSE 'Multi-Category'
        END AS Category_Group,

        CASE
            WHEN oc.Seller_Count = 1
                THEN 'Single-Seller'
            ELSE 'Multi-Seller'
        END AS Seller_Group,

        o.order_id,

        r.order_id AS Reviewed_Order_ID,
        r.Is_Dissatisfied

    FROM clean_orders o

    INNER JOIN Order_Complexity oc
        ON o.order_id = oc.order_id

    LEFT JOIN clean_reviews_order_level r
        ON o.order_id = r.order_id

    WHERE o.Is_Delivery_Eligible = 1
      AND o.Is_Late_Delivery = 0
      AND oc.Item_Count = 2
)

SELECT
    Category_Group,
    Seller_Group,

    COUNT(*) AS Eligible_Orders,

    COUNT(Reviewed_Order_ID)
        AS Reviewed_Orders,

    SUM(
        CASE
            WHEN Is_Dissatisfied = 1
            THEN 1 ELSE 0
        END
    ) AS Dissatisfied_Orders,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN Is_Dissatisfied = 1
                THEN 1 ELSE 0
            END
        ) / NULLIF(COUNT(Reviewed_Order_ID), 0),
        2
    ) AS Dissatisfaction_Rate_Pct

FROM Two_Item_Orders

GROUP BY
    Category_Group,
    Seller_Group

ORDER BY
    CASE Category_Group
        WHEN 'Single-Category' THEN 1
        ELSE 2
    END,
    CASE Seller_Group
        WHEN 'Single-Seller' THEN 1
        ELSE 2
    END;


-- =====================================================
-- Analysis Query 23:
-- Prepare Order-Level Dataset for Python
-- =====================================================

USE olist_consulting;

WITH Order_Complexity AS (
    SELECT
        oi.order_id,
        COUNT(*) AS Item_Count,
        COUNT(DISTINCT oi.seller_id) AS Seller_Count,
        COUNT(DISTINCT p.product_category_reporting)
            AS Category_Count,
        MIN(oi.seller_id) AS Single_Seller_ID

    FROM clean_order_items oi
    INNER JOIN clean_products p
        ON oi.product_id = p.product_id

    GROUP BY oi.order_id
)

SELECT
    o.order_id,

    DATE(o.order_purchase_timestamp)
        AS Purchase_Date,

    o.Is_Late_Delivery,
    r.Is_Dissatisfied,
    r.Lowest_Review_Score,
    r.Review_Count,

    o.Days_Late,
    o.Fulfilment_Time_Days,
    o.Processing_Time_Days,
    o.Shipping_Time_Days,

    o.Is_Processing_Eligible,
    o.Is_Shipping_Eligible,

    oc.Item_Count,
    oc.Seller_Count,
    oc.Category_Count,

    CASE
        WHEN oc.Seller_Count > 1 THEN 1
        ELSE 0
    END AS Is_Multi_Seller,

    CASE
        WHEN oc.Category_Count > 1 THEN 1
        ELSE 0
    END AS Is_Multi_Category,

    c.customer_state AS Customer_State,

    CASE
        WHEN oc.Seller_Count = 1
        THEN s.seller_state
        ELSE NULL
    END AS Seller_State

FROM clean_orders o

INNER JOIN clean_reviews_order_level r
    ON o.order_id = r.order_id

INNER JOIN clean_customers c
    ON o.customer_id = c.customer_id

INNER JOIN Order_Complexity oc
    ON o.order_id = oc.order_id

LEFT JOIN clean_sellers s
    ON oc.Single_Seller_ID = s.seller_id

WHERE o.Is_Delivery_Eligible = 1

ORDER BY o.order_id;
