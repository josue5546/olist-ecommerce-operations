
-- Project 2: E-Commerce Operational Performance
-- Query 02: Create CLEAN_Orders Table

USE olist_consulting;

CREATE TABLE clean_orders (
    order_id CHAR(32) PRIMARY KEY,
    customer_id CHAR(32),
    order_status VARCHAR(30),

    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME,

    Is_Delivery_Eligible TINYINT,
    Is_Processing_Eligible TINYINT,
    Is_Shipping_Eligible TINYINT,
    Is_Late_Delivery TINYINT,

    Days_Late INT,
    Fulfilment_Time_Days DECIMAL(10,2),
    Processing_Time_Days DECIMAL(10,2),
    Shipping_Time_Days DECIMAL(10,2)
);

-- Verify table structure
DESCRIBE clean_orders;
