USE olist_consulting;

CREATE TABLE clean_order_items (
    order_id CHAR(32) NOT NULL,
    order_item_id INT NOT NULL,
    product_id CHAR(32),
    seller_id CHAR(32),
    shipping_limit_date DATETIME,
    price DECIMAL(12,2),
    freight_value DECIMAL(12,2),

    PRIMARY KEY (order_id, order_item_id)
) ENGINE=InnoDB;

-- Verify table structure
DESCRIBE clean_order_items;