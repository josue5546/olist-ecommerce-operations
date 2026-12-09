
-- =====================================================
-- Query 16: Create CLEAN_Products Table
-- =====================================================

USE olist_consulting;

CREATE TABLE clean_products (
    product_id CHAR(32) NOT NULL,
    product_category_name VARCHAR(100),

    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT,

    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT,

    product_category_name_english VARCHAR(100),
    product_category_reporting VARCHAR(150),

    PRIMARY KEY (product_id)
) ENGINE=InnoDB;

-- Verify table structure
DESCRIBE clean_products;
