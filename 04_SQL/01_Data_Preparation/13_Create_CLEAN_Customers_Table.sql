
-- Project 2: E-Commerce Operational Performance
-- Query 13: Create CLEAN_Customers Table

USE olist_consulting;

CREATE TABLE clean_customers (
    customer_id CHAR(32) NOT NULL,
    customer_unique_id CHAR(32) NOT NULL,
    customer_zip_code_prefix CHAR(5),
    customer_city VARCHAR(100),
    customer_state CHAR(2),

    PRIMARY KEY (customer_id),

    INDEX idx_customer_unique_id (customer_unique_id)
) ENGINE=InnoDB;

-- Verify table structure
DESCRIBE clean_customers;
