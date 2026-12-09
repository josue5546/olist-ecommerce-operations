
-- Project 2: E-Commerce Operational Performance
-- Query 10: Create CLEAN_Sellers Table

USE olist_consulting;

CREATE TABLE clean_sellers (
    seller_id CHAR(32) NOT NULL,
    seller_zip_code_prefix CHAR(5),
    seller_city VARCHAR(100),
    seller_state CHAR(2),

    PRIMARY KEY (seller_id)
) ENGINE=InnoDB;

-- Verify table structure
DESCRIBE clean_sellers;
