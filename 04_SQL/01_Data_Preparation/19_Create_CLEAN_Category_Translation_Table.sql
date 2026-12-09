
-- =====================================================
-- Query 19: Create CLEAN_Category_Translation Table
-- =====================================================

USE olist_consulting;

CREATE TABLE clean_category_translation (
    product_category_name VARCHAR(100) NOT NULL,
    product_category_name_english VARCHAR(100) NOT NULL,

    PRIMARY KEY (product_category_name)
) ENGINE=InnoDB;

-- Verify table structure
DESCRIBE clean_category_translation;
