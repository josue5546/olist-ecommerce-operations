
-- =====================================================
-- Query 22: Create CLEAN_Reviews_Order_Level Table
-- =====================================================

USE olist_consulting;

CREATE TABLE clean_reviews_order_level (
    order_id CHAR(32) NOT NULL,
    Review_Count INT NOT NULL,
    Lowest_Review_Score TINYINT NOT NULL,
    Is_Dissatisfied TINYINT NOT NULL,

    PRIMARY KEY (order_id)
) ENGINE=InnoDB;

-- Verify table structure
DESCRIBE clean_reviews_order_level;
