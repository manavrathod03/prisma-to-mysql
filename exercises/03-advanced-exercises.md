# Level 3: Advanced MySQL Exercises

## Overview
Practice exercises for Level 3 concepts: Advanced Data Types & Functions, Stored Procedures, Functions & Triggers, and Database Design Patterns. These exercises focus on building sophisticated database applications.

## Exercise Set 1: Advanced Data Types & Functions

### Exercise 1.1: JSON-Based User Preference System
**Task**: Build a flexible user preference system using JSON data types and functions.

**Requirements**:
- Store user preferences in JSON format
- Create functions to extract and update preferences
- Build a recommendation system based on preferences

**MySQL Solution**:
```sql
-- Create user preferences table with JSON
CREATE TABLE user_preferences (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    preferences JSON NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Insert sample preferences
INSERT INTO user_preferences (user_id, preferences) VALUES
(1, JSON_OBJECT(
    'theme', 'dark',
    'language', 'en',
    'notifications', JSON_OBJECT(
        'email', true,
        'push', false,
        'sms', true
    ),
    'categories', JSON_ARRAY('electronics', 'books', 'clothing'),
    'price_range', JSON_OBJECT(
        'min', 10,
        'max', 500
    ),
    'shipping_preferences', JSON_OBJECT(
        'method', 'express',
        'address', JSON_OBJECT(
            'street', '123 Main St',
            'city', 'New York',
            'zip', '10001'
        )
    )
));

-- Function to get user preference value
DELIMITER //
CREATE FUNCTION GetUserPreference(
    p_user_id INT,
    p_preference_path VARCHAR(255)
)
RETURNS JSON
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_preference JSON;
    
    SELECT JSON_EXTRACT(preferences, p_preference_path)
    INTO v_preference
    FROM user_preferences
    WHERE user_id = p_user_id;
    
    RETURN v_preference;
END //
DELIMITER ;

-- Function to update user preference
DELIMITER //
CREATE FUNCTION UpdateUserPreference(
    p_user_id INT,
    p_preference_path VARCHAR(255),
    p_value JSON
)
RETURNS BOOLEAN
MODIFIES SQL DATA
BEGIN
    DECLARE v_updated INT DEFAULT 0;
    
    UPDATE user_preferences
    SET preferences = JSON_SET(preferences, p_preference_path, p_value)
    WHERE user_id = p_user_id;
    
    SET v_updated = ROW_COUNT();
    
    RETURN v_updated > 0;
END //
DELIMITER ;

-- Query to get users with similar preferences
SELECT 
    u1.id as user_id,
    u1.first_name,
    u1.last_name,
    -- Count matching preferences
    (
        SELECT COUNT(*)
        FROM user_preferences up2
        WHERE up2.user_id != u1.id
        AND JSON_CONTAINS(
            up1.preferences->'$.categories',
            up2.preferences->'$.categories'
        )
    ) as similar_users_count
FROM users u1
JOIN user_preferences up1 ON u1.id = up1.user_id
ORDER BY similar_users_count DESC;

-- Product recommendations based on preferences
SELECT 
    p.id,
    p.name,
    p.price,
    c.name as category,
    -- Preference match score
    CASE 
        WHEN JSON_CONTAINS(up.preferences->'$.categories', JSON_QUOTE(c.name)) THEN 10
        ELSE 0
    END +
    CASE 
        WHEN p.price BETWEEN 
            JSON_EXTRACT(up.preferences->'$.price_range', '$.min') AND 
            JSON_EXTRACT(up.preferences->'$.price_range', '$.max') THEN 5
        ELSE 0
    END as preference_score
FROM products p
JOIN categories c ON p.category_id = c.id
CROSS JOIN user_preferences up
WHERE up.user_id = 1
ORDER BY preference_score DESC, p.price ASC;
```

### Exercise 1.2: Advanced String Processing System
**Task**: Create a comprehensive string processing system for data cleaning and analysis.

**MySQL Solution**:
```sql
-- Function to clean and normalize names
DELIMITER //
CREATE FUNCTION NormalizeName(name VARCHAR(255))
RETURNS VARCHAR(255)
DETERMINISTIC
BEGIN
    DECLARE cleaned_name VARCHAR(255);
    
    -- Remove extra spaces and convert to proper case
    SET cleaned_name = TRIM(name);
    SET cleaned_name = CONCAT(
        UPPER(LEFT(cleaned_name, 1)),
        LOWER(SUBSTRING(cleaned_name, 2))
    );
    
    -- Handle multiple words
    SET cleaned_name = REGEXP_REPLACE(cleaned_name, '\\s+', ' ');
    
    -- Capitalize after spaces
    SET cleaned_name = REGEXP_REPLACE(
        cleaned_name, 
        '\\b([a-z])', 
        '\\U$1'
    );
    
    RETURN cleaned_name;
END //
DELIMITER ;

-- Function to extract domain from email
DELIMITER //
CREATE FUNCTION ExtractEmailDomain(email VARCHAR(255))
RETURNS VARCHAR(255)
DETERMINISTIC
BEGIN
    DECLARE domain VARCHAR(255);
    
    IF email REGEXP '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$' THEN
        SET domain = SUBSTRING_INDEX(email, '@', -1);
    ELSE
        SET domain = NULL;
    END IF;
    
    RETURN domain;
END //
DELIMITER ;

-- Function to generate username from name
DELIMITER //
CREATE FUNCTION GenerateUsername(first_name VARCHAR(100), last_name VARCHAR(100))
RETURNS VARCHAR(50)
DETERMINISTIC
BEGIN
    DECLARE username VARCHAR(50);
    DECLARE counter INT DEFAULT 1;
    
    -- Create base username
    SET username = LOWER(CONCAT(
        LEFT(first_name, 1),
        REPLACE(last_name, ' ', '')
    ));
    
    -- Remove special characters
    SET username = REGEXP_REPLACE(username, '[^a-z0-9]', '');
    
    -- Check if username exists and add number if needed
    WHILE EXISTS (
        SELECT 1 FROM users WHERE username = CONCAT(username, IF(counter > 1, counter, ''))
    ) DO
        SET counter = counter + 1;
    END WHILE;
    
    RETURN CONCAT(username, IF(counter > 1, counter, ''));
END //
DELIMITER ;

-- Query to clean and analyze user data
SELECT 
    id,
    first_name,
    last_name,
    NormalizeName(first_name) as normalized_first_name,
    NormalizeName(last_name) as normalized_last_name,
    email,
    ExtractEmailDomain(email) as email_domain,
    GenerateUsername(first_name, last_name) as suggested_username,
    -- Name analysis
    CASE 
        WHEN first_name REGEXP '^[A-Z][a-z]+$' AND last_name REGEXP '^[A-Z][a-z]+$' THEN 'Proper Case'
        WHEN first_name REGEXP '^[A-Z]+$' OR last_name REGEXP '^[A-Z]+$' THEN 'All Caps'
        WHEN first_name REGEXP '^[a-z]+$' OR last_name REGEXP '^[a-z]+$' THEN 'All Lowercase'
        ELSE 'Mixed Case'
    END as name_format,
    -- Email analysis
    CASE 
        WHEN email REGEXP '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$' THEN 'Valid'
        ELSE 'Invalid'
    END as email_validity
FROM users
ORDER BY id;
```

### Exercise 1.3: Complex Date/Time Analysis System
**Task**: Build a comprehensive date/time analysis system for business intelligence.

**MySQL Solution**:
```sql
-- Function to calculate business days between dates
DELIMITER //
CREATE FUNCTION BusinessDaysBetween(start_date DATE, end_date DATE)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE business_days INT DEFAULT 0;
    DECLARE current_date DATE DEFAULT start_date;
    
    WHILE current_date <= end_date DO
        IF WEEKDAY(current_date) < 5 THEN -- Monday to Friday
            SET business_days = business_days + 1;
        END IF;
        SET current_date = DATE_ADD(current_date, INTERVAL 1 DAY);
    END WHILE;
    
    RETURN business_days;
END //
DELIMITER ;

-- Function to get fiscal year
DELIMITER //
CREATE FUNCTION GetFiscalYear(date_value DATE, fiscal_start_month INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE fiscal_year INT;
    
    IF MONTH(date_value) >= fiscal_start_month THEN
        SET fiscal_year = YEAR(date_value) + 1;
    ELSE
        SET fiscal_year = YEAR(date_value);
    END IF;
    
    RETURN fiscal_year;
END //
DELIMITER ;

-- Function to calculate customer lifetime value
DELIMITER //
CREATE FUNCTION CalculateCustomerLTV(
    customer_id INT,
    analysis_period_days INT
)
RETURNS DECIMAL(15,2)
READS SQL DATA
BEGIN
    DECLARE total_spent DECIMAL(15,2) DEFAULT 0;
    DECLARE order_count INT DEFAULT 0;
    DECLARE avg_order_value DECIMAL(15,2) DEFAULT 0;
    DECLARE purchase_frequency DECIMAL(10,2) DEFAULT 0;
    DECLARE customer_lifespan_days INT DEFAULT 0;
    DECLARE estimated_ltv DECIMAL(15,2) DEFAULT 0;
    
    -- Get customer metrics
    SELECT 
        COALESCE(SUM(total_amount), 0),
        COALESCE(COUNT(*), 0),
        COALESCE(AVG(total_amount), 0),
        COALESCE(DATEDIFF(MAX(created_at), MIN(created_at)), 0)
    INTO total_spent, order_count, avg_order_value, customer_lifespan_days
    FROM orders
    WHERE customer_id = customer_id
    AND status = 'completed'
    AND created_at >= DATE_SUB(NOW(), INTERVAL analysis_period_days DAY);
    
    -- Calculate purchase frequency
    IF customer_lifespan_days > 0 THEN
        SET purchase_frequency = order_count / (customer_lifespan_days / 365.0);
    END IF;
    
    -- Calculate estimated LTV
    SET estimated_ltv = avg_order_value * purchase_frequency * 2; -- 2 years projection
    
    RETURN estimated_ltv;
END //
DELIMITER ;

-- Query to analyze order patterns and trends
WITH order_analysis AS (
    SELECT 
        o.id,
        o.customer_id,
        o.created_at,
        o.total_amount,
        o.status,
        -- Date analysis
        YEAR(o.created_at) as order_year,
        MONTH(o.created_at) as order_month,
        QUARTER(o.created_at) as order_quarter,
        GetFiscalYear(o.created_at, 7) as fiscal_year,
        WEEKDAY(o.created_at) as day_of_week,
        HOUR(o.created_at) as hour_of_day,
        -- Business metrics
        BusinessDaysBetween(DATE(o.created_at), DATE(o.created_at)) as business_days,
        -- Customer metrics
        CalculateCustomerLTV(o.customer_id, 365) as customer_ltv
    FROM orders o
    WHERE o.status = 'completed'
)
SELECT 
    order_year,
    order_month,
    order_quarter,
    fiscal_year,
    day_of_week,
    hour_of_day,
    COUNT(*) as total_orders,
    SUM(total_amount) as total_revenue,
    AVG(total_amount) as avg_order_value,
    COUNT(DISTINCT customer_id) as unique_customers,
    AVG(customer_ltv) as avg_customer_ltv,
    -- Performance indicators
    CASE 
        WHEN SUM(total_amount) > LAG(SUM(total_amount)) OVER (ORDER BY order_year, order_month) THEN 'Growing'
        WHEN SUM(total_amount) < LAG(SUM(total_amount)) OVER (ORDER BY order_year, order_month) THEN 'Declining'
        ELSE 'Stable'
    END as revenue_trend
FROM order_analysis
GROUP BY order_year, order_month, order_quarter, fiscal_year, day_of_week, hour_of_day
ORDER BY order_year DESC, order_month DESC, total_revenue DESC;
```

## Exercise Set 2: Stored Procedures, Functions & Triggers

### Exercise 2.1: E-commerce Order Management System
**Task**: Build a complete order management system with stored procedures and triggers.

**MySQL Solution**:
```sql
-- Stored procedure for order creation with validation
DELIMITER //
CREATE PROCEDURE CreateOrder(
    IN p_customer_id INT,
    IN p_items JSON,
    OUT p_order_id INT,
    OUT p_status VARCHAR(50),
    OUT p_message TEXT
)
BEGIN
    DECLARE v_total_amount DECIMAL(10,2) DEFAULT 0;
    DECLARE v_item_count INT DEFAULT 0;
    DECLARE v_i INT DEFAULT 0;
    DECLARE v_product_id INT;
    DECLARE v_quantity INT;
    DECLARE v_unit_price DECIMAL(10,2);
    DECLARE v_stock_quantity INT;
    DECLARE v_customer_exists INT DEFAULT 0;
    
    -- Error handling
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status = 'ERROR';
        SET p_message = 'An error occurred during order creation';
        RESIGNAL;
    END;
    
    -- Validate customer exists
    SELECT COUNT(*) INTO v_customer_exists 
    FROM customers WHERE id = p_customer_id;
    
    IF v_customer_exists = 0 THEN
        SET p_status = 'ERROR';
        SET p_message = 'Customer not found';
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Customer not found';
    END IF;
    
    -- Calculate total amount and validate items
    SET v_item_count = JSON_LENGTH(p_items, '$.items');
    SET v_total_amount = JSON_EXTRACT(p_items, '$.total_amount');
    
    -- Validate each item
    WHILE v_i < v_item_count DO
        SET v_product_id = JSON_EXTRACT(p_items, CONCAT('$.items[', v_i, '].product_id'));
        SET v_quantity = JSON_EXTRACT(p_items, CONCAT('$.items[', v_i, '].quantity'));
        SET v_unit_price = JSON_EXTRACT(p_items, CONCAT('$.items[', v_i, '].price'));
        
        -- Check stock availability
        SELECT stock_quantity INTO v_stock_quantity 
        FROM products WHERE id = v_product_id;
        
        IF v_stock_quantity < v_quantity THEN
            SET p_status = 'ERROR';
            SET p_message = CONCAT('Insufficient stock for product ID: ', v_product_id);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient stock';
        END IF;
        
        SET v_i = v_i + 1;
    END WHILE;
    
    -- Process order
    START TRANSACTION;
    
    -- Create order
    INSERT INTO orders (customer_id, total_amount, status, created_at)
    VALUES (p_customer_id, v_total_amount, 'pending', NOW());
    
    SET p_order_id = LAST_INSERT_ID();
    
    -- Insert order items and update stock
    SET v_i = 0;
    WHILE v_i < v_item_count DO
        SET v_product_id = JSON_EXTRACT(p_items, CONCAT('$.items[', v_i, '].product_id'));
        SET v_quantity = JSON_EXTRACT(p_items, CONCAT('$.items[', v_i, '].quantity'));
        SET v_unit_price = JSON_EXTRACT(p_items, CONCAT('$.items[', v_i, '].price'));
        
        -- Insert order item
        INSERT INTO order_items (order_id, product_id, quantity, unit_price)
        VALUES (p_order_id, v_product_id, v_quantity, v_unit_price);
        
        -- Update stock
        UPDATE products 
        SET stock_quantity = stock_quantity - v_quantity
        WHERE id = v_product_id;
        
        SET v_i = v_i + 1;
    END WHILE;
    
    COMMIT;
    
    SET p_status = 'SUCCESS';
    SET p_message = 'Order created successfully';
    
END //
DELIMITER ;

-- Trigger to validate order amount
DELIMITER //
CREATE TRIGGER validate_order_amount
BEFORE INSERT ON orders
FOR EACH ROW
BEGIN
    IF NEW.total_amount <= 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Order amount must be greater than 0';
    END IF;
    
    IF NEW.total_amount > 10000 THEN
        SET NEW.status = 'pending_review';
    END IF;
END //
DELIMITER ;

-- Trigger to update order total when items change
DELIMITER //
CREATE TRIGGER update_order_total
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE orders 
    SET total_amount = (
        SELECT COALESCE(SUM(quantity * unit_price), 0)
        FROM order_items 
        WHERE order_id = NEW.order_id
    )
    WHERE id = NEW.order_id;
END //
DELIMITER ;

-- Trigger to audit order changes
DELIMITER //
CREATE TRIGGER audit_order_changes
AFTER UPDATE ON orders
FOR EACH ROW
BEGIN
    IF OLD.status != NEW.status THEN
        INSERT INTO audit_log (
            table_name, 
            record_id, 
            action, 
            old_value, 
            new_value, 
            changed_at
        ) VALUES (
            'orders',
            NEW.id,
            'status_change',
            OLD.status,
            NEW.status,
            NOW()
        );
    END IF;
    
    IF OLD.total_amount != NEW.total_amount THEN
        INSERT INTO audit_log (
            table_name, 
            record_id, 
            action, 
            old_value, 
            new_value, 
            changed_at
        ) VALUES (
            'orders',
            NEW.id,
            'amount_change',
            OLD.total_amount,
            NEW.total_amount,
            NOW()
        );
    END IF;
END //
DELIMITER ;

-- Usage example
CALL CreateOrder(1, '{"total_amount": 299.99, "items": [{"product_id": 1, "quantity": 2, "price": 149.99}]}', @order_id, @status, @message);
SELECT @order_id, @status, @message;
```

### Exercise 2.2: Inventory Management System
**Task**: Create a comprehensive inventory management system with automated stock control.

**MySQL Solution**:
```sql
-- Stored procedure for inventory replenishment
DELIMITER //
CREATE PROCEDURE ProcessInventoryReplenishment(
    IN p_product_id INT,
    IN p_quantity INT,
    OUT p_status VARCHAR(50),
    OUT p_message TEXT
)
BEGIN
    DECLARE v_current_stock INT;
    DECLARE v_reorder_level INT DEFAULT 20;
    DECLARE v_max_stock INT DEFAULT 100;
    DECLARE v_supplier_id INT;
    
    -- Error handling
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status = 'ERROR';
        SET p_message = 'An error occurred during inventory replenishment';
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Get current stock and supplier
    SELECT stock_quantity, supplier_id 
    INTO v_current_stock, v_supplier_id
    FROM products WHERE id = p_product_id;
    
    -- Update stock
    UPDATE products 
    SET stock_quantity = LEAST(v_current_stock + p_quantity, v_max_stock)
    WHERE id = p_product_id;
    
    -- Create inventory transaction record
    INSERT INTO inventory_transactions (
        product_id,
        transaction_type,
        quantity,
        previous_stock,
        new_stock,
        created_at
    ) VALUES (
        p_product_id,
        'replenishment',
        p_quantity,
        v_current_stock,
        LEAST(v_current_stock + p_quantity, v_max_stock),
        NOW()
    );
    
    -- Check if reorder is still needed
    IF LEAST(v_current_stock + p_quantity, v_max_stock) <= v_reorder_level THEN
        INSERT INTO purchase_orders (
            product_id,
            supplier_id,
            quantity,
            status,
            created_at
        ) VALUES (
            p_product_id,
            v_supplier_id,
            v_max_stock - LEAST(v_current_stock + p_quantity, v_max_stock),
            'pending',
            NOW()
        );
    END IF;
    
    COMMIT;
    
    SET p_status = 'SUCCESS';
    SET p_message = 'Inventory replenished successfully';
    
END //
DELIMITER ;

-- Trigger to monitor low stock
DELIMITER //
CREATE TRIGGER monitor_low_stock
AFTER UPDATE ON products
FOR EACH ROW
BEGIN
    DECLARE v_reorder_level INT DEFAULT 20;
    
    IF NEW.stock_quantity <= v_reorder_level AND OLD.stock_quantity > v_reorder_level THEN
        INSERT INTO notifications (
            type,
            message,
            related_id,
            created_at
        ) VALUES (
            'low_stock',
            CONCAT('Product "', NEW.name, '" is running low on stock (', NEW.stock_quantity, ' remaining)'),
            NEW.id,
            NOW()
        );
    END IF;
END //
DELIMITER ;

-- Function to calculate optimal reorder quantity
DELIMITER //
CREATE FUNCTION CalculateOptimalReorderQuantity(product_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE avg_daily_demand DECIMAL(10,2);
    DECLARE lead_time_days INT DEFAULT 7;
    DECLARE safety_stock INT DEFAULT 10;
    DECLARE optimal_quantity INT;
    
    -- Calculate average daily demand
    SELECT AVG(daily_demand) INTO avg_daily_demand
    FROM (
        SELECT DATE(created_at) as sale_date, SUM(quantity) as daily_demand
        FROM order_items oi
        JOIN orders o ON oi.order_id = o.id
        WHERE oi.product_id = product_id
        AND o.status = 'completed'
        AND o.created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
        GROUP BY DATE(created_at)
    ) demand_data;
    
    -- Calculate optimal quantity
    SET optimal_quantity = CEILING(avg_daily_demand * lead_time_days + safety_stock);
    
    RETURN GREATEST(optimal_quantity, 20); -- Minimum reorder quantity
END //
DELIMITER ;

-- Query to analyze inventory performance
SELECT 
    p.id,
    p.name,
    p.stock_quantity,
    p.price,
    c.name as category,
    -- Inventory metrics
    CalculateOptimalReorderQuantity(p.id) as optimal_reorder_qty,
    CASE 
        WHEN p.stock_quantity <= 20 THEN 'Low Stock'
        WHEN p.stock_quantity <= 50 THEN 'Medium Stock'
        ELSE 'High Stock'
    END as stock_level,
    -- Sales metrics
    COALESCE(SUM(oi.quantity), 0) as total_sold,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0) as total_revenue,
    -- Turnover rate
    CASE 
        WHEN p.stock_quantity > 0 THEN COALESCE(SUM(oi.quantity), 0) / p.stock_quantity
        ELSE 0
    END as turnover_rate
FROM products p
JOIN categories c ON p.category_id = c.id
LEFT JOIN order_items oi ON p.id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.id AND o.status = 'completed'
GROUP BY p.id
ORDER BY turnover_rate DESC;
```

### Exercise 2.3: Customer Relationship Management System
**Task**: Build a CRM system with customer segmentation and communication management.

**MySQL Solution**:
```sql
-- Stored procedure for customer segmentation
DELIMITER //
CREATE PROCEDURE UpdateCustomerSegments()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_customer_id INT;
    DECLARE v_total_spent DECIMAL(15,2);
    DECLARE v_order_count INT;
    DECLARE v_last_order_date DATE;
    DECLARE v_segment VARCHAR(50);
    
    DECLARE customer_cursor CURSOR FOR
        SELECT 
            c.id,
            COALESCE(SUM(o.total_amount), 0) as total_spent,
            COALESCE(COUNT(o.id), 0) as order_count,
            MAX(o.created_at) as last_order_date
        FROM customers c
        LEFT JOIN orders o ON c.id = o.customer_id AND o.status = 'completed'
        GROUP BY c.id;
    
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    OPEN customer_cursor;
    
    read_loop: LOOP
        FETCH customer_cursor INTO v_customer_id, v_total_spent, v_order_count, v_last_order_date;
        
        IF done THEN
            LEAVE read_loop;
        END IF;
        
        -- Determine customer segment
        IF v_total_spent >= 1000 AND DATEDIFF(NOW(), v_last_order_date) <= 30 THEN
            SET v_segment = 'VIP';
        ELSEIF v_total_spent >= 500 AND DATEDIFF(NOW(), v_last_order_date) <= 90 THEN
            SET v_segment = 'Loyal';
        ELSEIF v_total_spent >= 100 AND DATEDIFF(NOW(), v_last_order_date) <= 180 THEN
            SET v_segment = 'Active';
        ELSEIF DATEDIFF(NOW(), v_last_order_date) > 365 THEN
            SET v_segment = 'Inactive';
        ELSE
            SET v_segment = 'Regular';
        END IF;
        
        -- Update customer segment
        UPDATE customers 
        SET segment = v_segment,
            total_spent = v_total_spent,
            order_count = v_order_count,
            last_order_date = v_last_order_date
        WHERE id = v_customer_id;
        
    END LOOP;
    
    CLOSE customer_cursor;
END //
DELIMITER ;

-- Function to calculate customer lifetime value
DELIMITER //
CREATE FUNCTION CalculateCustomerLTV(customer_id INT)
RETURNS DECIMAL(15,2)
READS SQL DATA
BEGIN
    DECLARE total_spent DECIMAL(15,2);
    DECLARE avg_order_value DECIMAL(10,2);
    DECLARE purchase_frequency DECIMAL(10,2);
    DECLARE customer_lifespan_days INT;
    DECLARE estimated_ltv DECIMAL(15,2);
    
    -- Get customer metrics
    SELECT 
        COALESCE(SUM(total_amount), 0),
        COALESCE(AVG(total_amount), 0),
        COALESCE(COUNT(*), 0),
        COALESCE(DATEDIFF(MAX(created_at), MIN(created_at)), 1)
    INTO total_spent, avg_order_value, purchase_frequency, customer_lifespan_days
    FROM orders
    WHERE customer_id = customer_id
    AND status = 'completed';
    
    -- Calculate LTV
    SET estimated_ltv = avg_order_value * (purchase_frequency / (customer_lifespan_days / 365.0)) * 2;
    
    RETURN estimated_ltv;
END //
DELIMITER ;

-- Trigger to send welcome email for new customers
DELIMITER //
CREATE TRIGGER send_welcome_email
AFTER INSERT ON customers
FOR EACH ROW
BEGIN
    INSERT INTO email_queue (
        recipient_email,
        subject,
        body,
        status,
        created_at
    ) VALUES (
        NEW.email,
        'Welcome to Our Store!',
        CONCAT('Dear ', NEW.first_name, ', welcome to our store! We\'re excited to have you as a customer.'),
        'pending',
        NOW()
    );
END //
DELIMITER ;

-- Trigger to send re-engagement email for inactive customers
DELIMITER //
CREATE TRIGGER send_reengagement_email
AFTER UPDATE ON customers
FOR EACH ROW
BEGIN
    IF OLD.segment != 'Inactive' AND NEW.segment = 'Inactive' THEN
        INSERT INTO email_queue (
            recipient_email,
            subject,
            body,
            status,
            created_at
        ) VALUES (
            NEW.email,
            'We Miss You!',
            CONCAT('Dear ', NEW.first_name, ', we noticed you haven\'t shopped with us recently. Come back and enjoy 20% off your next order!'),
            'pending',
            NOW()
        );
    END IF;
END //
DELIMITER ;

-- Query to analyze customer segments
SELECT 
    segment,
    COUNT(*) as customer_count,
    AVG(total_spent) as avg_total_spent,
    AVG(order_count) as avg_order_count,
    AVG(CalculateCustomerLTV(id)) as avg_ltv,
    -- Segment performance
    SUM(total_spent) as segment_revenue,
    SUM(total_spent) / (SELECT SUM(total_spent) FROM customers) * 100 as revenue_percentage,
    -- Customer health
    CASE 
        WHEN segment = 'VIP' THEN 'Excellent'
        WHEN segment = 'Loyal' THEN 'Good'
        WHEN segment = 'Active' THEN 'Fair'
        WHEN segment = 'Regular' THEN 'Poor'
        ELSE 'Critical'
    END as customer_health
FROM customers
GROUP BY segment
ORDER BY avg_ltv DESC;
```

## Exercise Set 3: Database Design Patterns

### Exercise 3.1: Multi-tenant SaaS Application
**Task**: Design a multi-tenant SaaS application with proper data isolation and scalability.

**MySQL Solution**:
```sql
-- Multi-tenant database design
CREATE TABLE tenants (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    subdomain VARCHAR(100) UNIQUE NOT NULL,
    plan_type ENUM('basic', 'premium', 'enterprise') DEFAULT 'basic',
    status ENUM('active', 'suspended', 'cancelled') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Tenant-aware tables with tenant_id
CREATE TABLE tenant_users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    tenant_id INT NOT NULL,
    email VARCHAR(255) NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    role ENUM('admin', 'user', 'viewer') DEFAULT 'user',
    status ENUM('active', 'inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE,
    UNIQUE KEY unique_tenant_email (tenant_id, email)
);

CREATE TABLE tenant_products (
    id INT PRIMARY KEY AUTO_INCREMENT,
    tenant_id INT NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    price DECIMAL(10,2),
    category VARCHAR(100),
    status ENUM('active', 'inactive', 'draft') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE
);

CREATE TABLE tenant_orders (
    id INT PRIMARY KEY AUTO_INCREMENT,
    tenant_id INT NOT NULL,
    customer_id INT NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    status ENUM('pending', 'processing', 'completed', 'cancelled') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE
);

-- Stored procedure for tenant data isolation
DELIMITER //
CREATE PROCEDURE GetTenantData(
    IN p_tenant_id INT,
    IN p_table_name VARCHAR(50)
)
BEGIN
    DECLARE v_sql TEXT;
    
    SET v_sql = CONCAT('SELECT * FROM ', p_table_name, ' WHERE tenant_id = ', p_tenant_id);
    
    SET @sql = v_sql;
    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //
DELIMITER ;

-- Function to validate tenant access
DELIMITER //
CREATE FUNCTION ValidateTenantAccess(
    p_tenant_id INT,
    p_user_id INT
)
RETURNS BOOLEAN
READS SQL DATA
BEGIN
    DECLARE v_has_access BOOLEAN DEFAULT FALSE;
    
    SELECT COUNT(*) > 0 INTO v_has_access
    FROM tenant_users
    WHERE tenant_id = p_tenant_id 
    AND id = p_user_id 
    AND status = 'active';
    
    RETURN v_has_access;
END //
DELIMITER ;

-- Trigger to enforce tenant isolation
DELIMITER //
CREATE TRIGGER enforce_tenant_isolation
BEFORE INSERT ON tenant_products
FOR EACH ROW
BEGIN
    DECLARE v_tenant_exists INT DEFAULT 0;
    
    SELECT COUNT(*) INTO v_tenant_exists
    FROM tenants
    WHERE id = NEW.tenant_id AND status = 'active';
    
    IF v_tenant_exists = 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Invalid or inactive tenant';
    END IF;
END //
DELIMITER ;

-- Query to analyze tenant usage and performance
SELECT 
    t.id,
    t.name,
    t.subdomain,
    t.plan_type,
    t.status,
    -- Usage metrics
    COUNT(DISTINCT tu.id) as user_count,
    COUNT(DISTINCT tp.id) as product_count,
    COUNT(DISTINCT to.id) as order_count,
    COALESCE(SUM(to.total_amount), 0) as total_revenue,
    -- Performance indicators
    CASE 
        WHEN COUNT(DISTINCT to.id) > 100 THEN 'High Usage'
        WHEN COUNT(DISTINCT to.id) > 50 THEN 'Medium Usage'
        ELSE 'Low Usage'
    END as usage_level,
    -- Plan efficiency
    CASE 
        WHEN t.plan_type = 'basic' AND COUNT(DISTINCT tu.id) > 10 THEN 'Plan Upgrade Needed'
        WHEN t.plan_type = 'premium' AND COUNT(DISTINCT tu.id) > 50 THEN 'Plan Upgrade Needed'
        ELSE 'Plan Adequate'
    END as plan_status
FROM tenants t
LEFT JOIN tenant_users tu ON t.id = tu.tenant_id AND tu.status = 'active'
LEFT JOIN tenant_products tp ON t.id = tp.tenant_id AND tp.status = 'active'
LEFT JOIN tenant_orders to ON t.id = to.tenant_id AND to.status = 'completed'
GROUP BY t.id
ORDER BY total_revenue DESC;
```

### Exercise 3.2: Event Sourcing Pattern
**Task**: Implement an event sourcing pattern for audit trails and data history.

**MySQL Solution**:
```sql
-- Event sourcing tables
CREATE TABLE events (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    aggregate_id VARCHAR(255) NOT NULL,
    aggregate_type VARCHAR(100) NOT NULL,
    event_type VARCHAR(100) NOT NULL,
    event_data JSON NOT NULL,
    version INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_aggregate (aggregate_type, aggregate_id, version)
);

CREATE TABLE snapshots (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    aggregate_id VARCHAR(255) NOT NULL,
    aggregate_type VARCHAR(100) NOT NULL,
    aggregate_data JSON NOT NULL,
    version INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_aggregate_version (aggregate_type, aggregate_id, version)
);

-- Stored procedure to append event
DELIMITER //
CREATE PROCEDURE AppendEvent(
    IN p_aggregate_id VARCHAR(255),
    IN p_aggregate_type VARCHAR(100),
    IN p_event_type VARCHAR(100),
    IN p_event_data JSON
)
BEGIN
    DECLARE v_next_version INT;
    
    -- Get next version number
    SELECT COALESCE(MAX(version), 0) + 1 INTO v_next_version
    FROM events
    WHERE aggregate_id = p_aggregate_id AND aggregate_type = p_aggregate_type;
    
    -- Insert event
    INSERT INTO events (
        aggregate_id,
        aggregate_type,
        event_type,
        event_data,
        version
    ) VALUES (
        p_aggregate_id,
        p_aggregate_type,
        p_event_type,
        p_event_data,
        v_next_version
    );
    
    -- Create snapshot every 10 events
    IF v_next_version % 10 = 0 THEN
        CALL CreateSnapshot(p_aggregate_id, p_aggregate_type, v_next_version);
    END IF;
END //
DELIMITER ;

-- Stored procedure to create snapshot
DELIMITER //
CREATE PROCEDURE CreateSnapshot(
    IN p_aggregate_id VARCHAR(255),
    IN p_aggregate_type VARCHAR(100),
    IN p_version INT
)
BEGIN
    DECLARE v_aggregate_data JSON;
    
    -- Rebuild aggregate from events
    SELECT JSON_OBJECT(
        'id', p_aggregate_id,
        'type', p_aggregate_type,
        'version', p_version,
        'events', JSON_ARRAYAGG(
            JSON_OBJECT(
                'type', event_type,
                'data', event_data,
                'version', version
            )
        )
    ) INTO v_aggregate_data
    FROM events
    WHERE aggregate_id = p_aggregate_id 
    AND aggregate_type = p_aggregate_type
    AND version <= p_version;
    
    -- Insert snapshot
    INSERT INTO snapshots (
        aggregate_id,
        aggregate_type,
        aggregate_data,
        version
    ) VALUES (
        p_aggregate_id,
        p_aggregate_type,
        v_aggregate_data,
        p_version
    );
END //
DELIMITER ;

-- Function to get aggregate at specific version
DELIMITER //
CREATE FUNCTION GetAggregateAtVersion(
    p_aggregate_id VARCHAR(255),
    p_aggregate_type VARCHAR(100),
    p_version INT
)
RETURNS JSON
READS SQL DATA
BEGIN
    DECLARE v_aggregate_data JSON;
    DECLARE v_snapshot_version INT;
    
    -- Find closest snapshot
    SELECT MAX(version) INTO v_snapshot_version
    FROM snapshots
    WHERE aggregate_id = p_aggregate_id 
    AND aggregate_type = p_aggregate_type
    AND version <= p_version;
    
    -- Get events after snapshot
    SELECT JSON_OBJECT(
        'id', p_aggregate_id,
        'type', p_aggregate_type,
        'version', p_version,
        'snapshot_version', v_snapshot_version,
        'events', JSON_ARRAYAGG(
            JSON_OBJECT(
                'type', event_type,
                'data', event_data,
                'version', version
            )
        )
    ) INTO v_aggregate_data
    FROM events
    WHERE aggregate_id = p_aggregate_id 
    AND aggregate_type = p_aggregate_type
    AND version > v_snapshot_version
    AND version <= p_version;
    
    RETURN v_aggregate_data;
END //
DELIMITER ;

-- Example usage for order events
CALL AppendEvent(
    'order_123',
    'Order',
    'OrderCreated',
    JSON_OBJECT(
        'customer_id', 1,
        'total_amount', 299.99,
        'items', JSON_ARRAY(
            JSON_OBJECT('product_id', 1, 'quantity', 2, 'price', 149.99)
        )
    )
);

CALL AppendEvent(
    'order_123',
    'Order',
    'OrderStatusChanged',
    JSON_OBJECT(
        'old_status', 'pending',
        'new_status', 'processing'
    )
);

-- Query to analyze event patterns
SELECT 
    aggregate_type,
    event_type,
    COUNT(*) as event_count,
    AVG(JSON_LENGTH(event_data)) as avg_event_size,
    MIN(created_at) as first_occurrence,
    MAX(created_at) as last_occurrence,
    -- Event frequency
    COUNT(*) / DATEDIFF(MAX(created_at), MIN(created_at)) as events_per_day
FROM events
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
GROUP BY aggregate_type, event_type
ORDER BY event_count DESC;
```

## Challenge Exercises

### Challenge 1: Complete E-commerce Platform
**Task**: Build a complete e-commerce platform combining all Level 3 concepts.

**Requirements**:
1. Multi-tenant architecture with data isolation
2. Event sourcing for order tracking
3. Advanced inventory management with automation
4. Customer relationship management with segmentation
5. Comprehensive analytics and reporting
6. Automated email marketing system
7. Payment processing integration
8. Shipping and fulfillment tracking

### Challenge 2: Enterprise Resource Planning (ERP) System
**Task**: Create an ERP system for manufacturing and distribution.

**Requirements**:
1. Multi-department data management
2. Workflow automation with triggers
3. Financial accounting and reporting
4. Supply chain management
5. Human resources management
6. Project management and tracking
7. Quality control and compliance
8. Real-time dashboards and alerts

### Challenge 3: Real-time Analytics Platform
**Task**: Build a real-time analytics platform for business intelligence.

**Requirements**:
1. Real-time data ingestion and processing
2. Advanced data warehousing techniques
3. Complex analytical queries and aggregations
4. Predictive analytics and forecasting
5. Custom reporting and visualization
6. Data governance and security
7. Performance optimization and scaling
8. Integration with external data sources

## Solutions and Explanations

Each exercise demonstrates:
- **Advanced MySQL features** for complex applications
- **Database design patterns** for scalability and maintainability
- **Performance optimization** techniques
- **Security and data integrity** best practices
- **Real-world application** scenarios

## Next Steps

After completing these exercises, you should be able to:
1. Design and implement complex database systems
2. Create scalable multi-tenant applications
3. Build automated business processes
4. Implement advanced analytics and reporting
5. Optimize database performance for large-scale applications
6. Apply enterprise-level database patterns
7. Create maintainable and secure database solutions

You've now mastered MySQL from fundamentals to advanced enterprise-level applications!
