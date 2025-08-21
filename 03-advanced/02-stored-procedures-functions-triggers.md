# Level 3: Advanced MySQL - Stored Procedures, Functions & Triggers

## Overview
Learn how to create reusable database logic using MySQL's stored procedures, functions, and triggers to automate complex operations and build sophisticated database applications.

## Prisma vs MySQL: Database Logic

### Prisma Application Logic
```typescript
// Prisma handles logic in application code
async function createOrderWithItems(orderData: any, items: any[]) {
  const order = await prisma.order.create({
    data: {
      customerId: orderData.customerId,
      totalAmount: items.reduce((sum, item) => sum + item.price * item.quantity, 0),
      status: 'pending'
    }
  })
  
  // Create order items
  await prisma.orderItem.createMany({
    data: items.map(item => ({
      orderId: order.id,
      productId: item.productId,
      quantity: item.quantity,
      unitPrice: item.price
    }))
  })
  
  return order
}
```

### MySQL Stored Procedures
```sql
-- MySQL handles logic in database
DELIMITER //
CREATE PROCEDURE CreateOrderWithItems(
    IN p_customer_id INT,
    IN p_items JSON
)
BEGIN
    DECLARE v_order_id INT;
    DECLARE v_total_amount DECIMAL(10,2) DEFAULT 0;
    DECLARE i INT DEFAULT 0;
    DECLARE v_item_count INT;
    
    -- Calculate total amount
    SET v_total_amount = JSON_EXTRACT(p_items, '$.total_amount');
    
    -- Create order
    INSERT INTO orders (customer_id, total_amount, status, created_at)
    VALUES (p_customer_id, v_total_amount, 'pending', NOW());
    
    SET v_order_id = LAST_INSERT_ID();
    
    -- Insert order items
    SET v_item_count = JSON_LENGTH(p_items, '$.items');
    
    WHILE i < v_item_count DO
        INSERT INTO order_items (order_id, product_id, quantity, unit_price)
        VALUES (
            v_order_id,
            JSON_EXTRACT(p_items, CONCAT('$.items[', i, '].product_id')),
            JSON_EXTRACT(p_items, CONCAT('$.items[', i, '].quantity')),
            JSON_EXTRACT(p_items, CONCAT('$.items[', i, '].price'))
        );
        SET i = i + 1;
    END WHILE;
    
    SELECT v_order_id as order_id;
END //
DELIMITER ;
```

## Stored Procedures

### Basic Stored Procedure Structure
```sql
DELIMITER //
CREATE PROCEDURE procedure_name(
    IN param1 INT,
    IN param2 VARCHAR(255),
    OUT result1 INT
)
BEGIN
    -- Variable declarations
    DECLARE var1 INT DEFAULT 0;
    DECLARE var2 VARCHAR(255);
    
    -- Error handling
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    -- Procedure logic
    START TRANSACTION;
    
    -- Your logic here
    
    COMMIT;
    
    -- Set output parameters
    SET result1 = var1;
END //
DELIMITER ;
```

### 1. Simple Stored Procedures

#### Customer Management
```sql
DELIMITER //
CREATE PROCEDURE GetCustomerOrders(
    IN p_customer_id INT,
    IN p_status VARCHAR(50)
)
BEGIN
    SELECT 
        o.id,
        o.created_at,
        o.total_amount,
        o.status,
        COUNT(oi.id) as item_count
    FROM orders o
    LEFT JOIN order_items oi ON o.id = oi.order_id
    WHERE o.customer_id = p_customer_id
        AND (p_status IS NULL OR o.status = p_status)
    GROUP BY o.id
    ORDER BY o.created_at DESC;
END //
DELIMITER ;

-- Usage
CALL GetCustomerOrders(1, 'completed');
CALL GetCustomerOrders(1, NULL); -- All orders
```

#### Employee Analytics
```sql
DELIMITER //
CREATE PROCEDURE GetEmployeePerformance(
    IN p_department_id INT,
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT 
        e.id,
        e.first_name,
        e.last_name,
        d.name as department,
        COUNT(o.id) as orders_processed,
        SUM(o.total_amount) as total_sales,
        AVG(o.total_amount) as avg_order_value,
        RANK() OVER (ORDER BY SUM(o.total_amount) DESC) as sales_rank
    FROM employees e
    JOIN departments d ON e.department_id = d.id
    LEFT JOIN orders o ON e.id = o.employee_id 
        AND o.status = 'completed'
        AND DATE(o.created_at) BETWEEN p_start_date AND p_end_date
    WHERE (p_department_id IS NULL OR e.department_id = p_department_id)
    GROUP BY e.id
    ORDER BY total_sales DESC;
END //
DELIMITER ;
```

### 2. Complex Stored Procedures

#### Order Processing with Validation
```sql
DELIMITER //
CREATE PROCEDURE ProcessOrder(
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
        SET p_message = 'An error occurred during order processing';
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
    SET p_message = 'Order processed successfully';
    
END //
DELIMITER ;

-- Usage
CALL ProcessOrder(1, '{"total_amount": 299.99, "items": [{"product_id": 1, "quantity": 2, "price": 149.99}]}', @order_id, @status, @message);
SELECT @order_id, @status, @message;
```

### 3. Dynamic SQL in Stored Procedures
```sql
DELIMITER //
CREATE PROCEDURE DynamicProductSearch(
    IN p_category_id INT,
    IN p_min_price DECIMAL(10,2),
    IN p_max_price DECIMAL(10,2),
    IN p_sort_by VARCHAR(50),
    IN p_sort_order VARCHAR(4)
)
BEGIN
    DECLARE v_sql TEXT;
    
    SET v_sql = CONCAT(
        'SELECT p.id, p.name, p.price, c.name as category ',
        'FROM products p ',
        'JOIN categories c ON p.category_id = c.id ',
        'WHERE 1=1 '
    );
    
    IF p_category_id IS NOT NULL THEN
        SET v_sql = CONCAT(v_sql, 'AND p.category_id = ', p_category_id, ' ');
    END IF;
    
    IF p_min_price IS NOT NULL THEN
        SET v_sql = CONCAT(v_sql, 'AND p.price >= ', p_min_price, ' ');
    END IF;
    
    IF p_max_price IS NOT NULL THEN
        SET v_sql = CONCAT(v_sql, 'AND p.price <= ', p_max_price, ' ');
    END IF;
    
    SET v_sql = CONCAT(v_sql, 'ORDER BY ', p_sort_by, ' ', p_sort_order);
    
    SET @sql = v_sql;
    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //
DELIMITER ;
```

## User-Defined Functions

### 1. Scalar Functions
```sql
DELIMITER //
CREATE FUNCTION CalculateAge(birth_date DATE)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE age INT;
    SET age = YEAR(CURDATE()) - YEAR(birth_date);
    
    IF DATE_FORMAT(CURDATE(), '%m%d') < DATE_FORMAT(birth_date, '%m%d') THEN
        SET age = age - 1;
    END IF;
    
    RETURN age;
END //
DELIMITER ;

-- Usage
SELECT first_name, last_name, CalculateAge(birth_date) as age FROM employees;
```

### 2. String Functions
```sql
DELIMITER //
CREATE FUNCTION FormatPhoneNumber(phone VARCHAR(20))
RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
    DECLARE cleaned_phone VARCHAR(20);
    
    -- Remove all non-digits
    SET cleaned_phone = REGEXP_REPLACE(phone, '[^0-9]', '');
    
    -- Format based on length
    IF LENGTH(cleaned_phone) = 10 THEN
        RETURN CONCAT('(', LEFT(cleaned_phone, 3), ') ', 
                     MID(cleaned_phone, 4, 3), '-', 
                     RIGHT(cleaned_phone, 4));
    ELSEIF LENGTH(cleaned_phone) = 11 AND LEFT(cleaned_phone, 1) = '1' THEN
        RETURN CONCAT('(', MID(cleaned_phone, 2, 3), ') ', 
                     MID(cleaned_phone, 5, 3), '-', 
                     RIGHT(cleaned_phone, 4));
    ELSE
        RETURN phone; -- Return original if can't format
    END IF;
END //
DELIMITER ;
```

### 3. Mathematical Functions
```sql
DELIMITER //
CREATE FUNCTION CalculateCompoundInterest(
    principal DECIMAL(15,2),
    rate DECIMAL(5,4),
    time_years DECIMAL(5,2),
    compound_frequency INT
)
RETURNS DECIMAL(15,2)
DETERMINISTIC
BEGIN
    DECLARE result DECIMAL(15,2);
    
    SET result = principal * POWER(1 + rate/compound_frequency, compound_frequency * time_years);
    
    RETURN ROUND(result, 2);
END //
DELIMITER ;

-- Usage
SELECT 
    principal,
    rate,
    time_years,
    CalculateCompoundInterest(principal, rate, time_years, 12) as monthly_compound,
    CalculateCompoundInterest(principal, rate, time_years, 1) as annual_compound
FROM (
    SELECT 1000 as principal, 0.05 as rate, 10 as time_years
) financial_data;
```

### 4. Date Functions
```sql
DELIMITER //
CREATE FUNCTION GetBusinessDays(start_date DATE, end_date DATE)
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
```

## Triggers

### 1. BEFORE Triggers

#### Data Validation
```sql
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
```

#### Auto-calculations
```sql
DELIMITER //
CREATE TRIGGER calculate_order_total
BEFORE INSERT ON order_items
FOR EACH ROW
BEGIN
    DECLARE v_order_total DECIMAL(10,2);
    
    -- Calculate total for this order
    SELECT COALESCE(SUM(quantity * unit_price), 0) INTO v_order_total
    FROM order_items 
    WHERE order_id = NEW.order_id;
    
    -- Add current item
    SET v_order_total = v_order_total + (NEW.quantity * NEW.unit_price);
    
    -- Update order total
    UPDATE orders 
    SET total_amount = v_order_total 
    WHERE id = NEW.order_id;
END //
DELIMITER ;
```

### 2. AFTER Triggers

#### Audit Logging
```sql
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
```

#### Notifications
```sql
DELIMITER //
CREATE TRIGGER notify_low_stock
AFTER UPDATE ON products
FOR EACH ROW
BEGIN
    IF NEW.stock_quantity <= 10 AND OLD.stock_quantity > 10 THEN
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
```

### 3. Complex Triggers

#### Inventory Management
```sql
DELIMITER //
CREATE TRIGGER manage_inventory
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    DECLARE v_current_stock INT;
    DECLARE v_reorder_level INT DEFAULT 20;
    
    -- Get current stock
    SELECT stock_quantity INTO v_current_stock
    FROM products WHERE id = NEW.product_id;
    
    -- Update stock
    UPDATE products 
    SET stock_quantity = stock_quantity - NEW.quantity
    WHERE id = NEW.product_id;
    
    -- Check if reorder is needed
    IF (v_current_stock - NEW.quantity) <= v_reorder_level THEN
        INSERT INTO purchase_orders (
            product_id,
            quantity,
            status,
            created_at
        ) VALUES (
            NEW.product_id,
            GREATEST(50, v_reorder_level * 2),
            'pending',
            NOW()
        );
    END IF;
END //
DELIMITER ;
```

## Advanced Patterns

### 1. Stored Procedure with Cursor
```sql
DELIMITER //
CREATE PROCEDURE ProcessBulkOrders()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_order_id INT;
    DECLARE v_customer_id INT;
    DECLARE v_total_amount DECIMAL(10,2);
    
    DECLARE order_cursor CURSOR FOR
        SELECT id, customer_id, total_amount
        FROM orders
        WHERE status = 'pending'
        ORDER BY created_at;
    
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    OPEN order_cursor;
    
    read_loop: LOOP
        FETCH order_cursor INTO v_order_id, v_customer_id, v_total_amount;
        
        IF done THEN
            LEAVE read_loop;
        END IF;
        
        -- Process each order
        UPDATE orders 
        SET status = 'processing'
        WHERE id = v_order_id;
        
        -- Add processing logic here
        
    END LOOP;
    
    CLOSE order_cursor;
END //
DELIMITER ;
```

### 2. Recursive Stored Procedure
```sql
DELIMITER //
CREATE PROCEDURE GetEmployeeHierarchy(
    IN p_manager_id INT,
    IN p_level INT
)
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_employee_id INT;
    DECLARE v_employee_name VARCHAR(255);
    
    DECLARE emp_cursor CURSOR FOR
        SELECT id, CONCAT(first_name, ' ', last_name)
        FROM employees
        WHERE manager_id = p_manager_id;
    
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    OPEN emp_cursor;
    
    read_loop: LOOP
        FETCH emp_cursor INTO v_employee_id, v_employee_name;
        
        IF done THEN
            LEAVE read_loop;
        END IF;
        
        -- Print employee with indentation
        SELECT CONCAT(REPEAT('  ', p_level), '- ', v_employee_name) as hierarchy;
        
        -- Recursively call for subordinates
        CALL GetEmployeeHierarchy(v_employee_id, p_level + 1);
        
    END LOOP;
    
    CLOSE emp_cursor;
END //
DELIMITER ;
```

## Error Handling & Best Practices

### 1. Comprehensive Error Handling
```sql
DELIMITER //
CREATE PROCEDURE SafeOrderProcessing(
    IN p_customer_id INT,
    IN p_items JSON
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'ERROR' as status, 'An error occurred' as message;
    END;
    
    DECLARE EXIT HANDLER FOR SQLWARNING
    BEGIN
        ROLLBACK;
        SELECT 'WARNING' as status, 'Warning occurred' as message;
    END;
    
    START TRANSACTION;
    
    -- Your logic here
    
    COMMIT;
    SELECT 'SUCCESS' as status, 'Operation completed' as message;
END //
DELIMITER ;
```

### 2. Performance Optimization
```sql
-- Use appropriate indexes for stored procedures
CREATE INDEX idx_orders_customer_status ON orders(customer_id, status);
CREATE INDEX idx_products_stock ON products(stock_quantity);
CREATE INDEX idx_audit_log_table_record ON audit_log(table_name, record_id);

-- Use prepared statements for dynamic SQL
-- Use cursors sparingly for large datasets
-- Consider using temporary tables for complex operations
```

## Real-World Examples

### E-commerce Order Management System
```sql
DELIMITER //
CREATE PROCEDURE CompleteOrderWorkflow(
    IN p_order_id INT,
    OUT p_status VARCHAR(50),
    OUT p_message TEXT
)
BEGIN
    DECLARE v_order_status VARCHAR(50);
    DECLARE v_customer_id INT;
    DECLARE v_total_amount DECIMAL(10,2);
    DECLARE v_payment_status VARCHAR(50);
    
    -- Error handling
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status = 'ERROR';
        SET p_message = 'Order workflow failed';
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Get order details
    SELECT status, customer_id, total_amount 
    INTO v_order_status, v_customer_id, v_total_amount
    FROM orders WHERE id = p_order_id;
    
    -- Validate order can be completed
    IF v_order_status != 'pending' THEN
        SET p_status = 'ERROR';
        SET p_message = 'Order cannot be completed';
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid order status';
    END IF;
    
    -- Process payment (simplified)
    SET v_payment_status = 'approved'; -- In real app, call payment gateway
    
    IF v_payment_status = 'approved' THEN
        -- Update order status
        UPDATE orders SET status = 'completed' WHERE id = p_order_id;
        
        -- Update inventory
        UPDATE products p
        JOIN order_items oi ON p.id = oi.product_id
        SET p.stock_quantity = p.stock_quantity - oi.quantity
        WHERE oi.order_id = p_order_id;
        
        -- Create shipping record
        INSERT INTO shipments (order_id, status, created_at)
        VALUES (p_order_id, 'pending', NOW());
        
        -- Send notification
        INSERT INTO notifications (customer_id, type, message, created_at)
        VALUES (v_customer_id, 'order_completed', 
                CONCAT('Your order #', p_order_id, ' has been completed'), NOW());
        
        SET p_status = 'SUCCESS';
        SET p_message = 'Order completed successfully';
    ELSE
        SET p_status = 'ERROR';
        SET p_message = 'Payment failed';
    END IF;
    
    COMMIT;
    
END //
DELIMITER ;
```

## Best Practices

1. **Use meaningful names** for procedures, functions, and triggers
2. **Implement proper error handling** with specific error messages
3. **Use transactions** for data consistency
4. **Document complex logic** with comments
5. **Test thoroughly** with various scenarios
6. **Monitor performance** impact of triggers
7. **Use appropriate security** with DEFINER clauses
8. **Version control** your database objects

## Practice Exercises

### Exercise 1: Order Management System
Create stored procedures for:
1. Order creation with validation
2. Order status updates with notifications
3. Bulk order processing
4. Order cancellation with refunds

### Exercise 2: Inventory Management
Create triggers and procedures for:
1. Automatic stock updates
2. Low stock notifications
3. Reorder point management
4. Inventory valuation

### Exercise 3: Customer Management
Create functions and procedures for:
1. Customer lifetime value calculation
2. Customer segmentation
3. Loyalty point management
4. Customer communication preferences

## Next Steps

In the next lesson, we'll explore **Database Design Patterns** for various application types including e-commerce, multi-tenant SaaS, and analytics systems.
