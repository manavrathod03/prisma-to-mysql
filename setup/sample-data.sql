-- Sample Data for Prisma Learning Database
-- This script populates the database with realistic sample data

USE prisma_learning;

-- Insert departments
INSERT INTO departments (name, description, budget, location) VALUES
('Engineering', 'Software development and technical operations', 500000.00, 'San Francisco'),
('Marketing', 'Digital marketing and brand management', 300000.00, 'New York'),
('Sales', 'Customer acquisition and revenue generation', 400000.00, 'Chicago'),
('HR', 'Human resources and talent management', 200000.00, 'Austin'),
('Finance', 'Financial planning and accounting', 250000.00, 'Boston'),
('Product', 'Product management and strategy', 350000.00, 'Seattle');

-- Insert employees (managers first, then regular employees)
INSERT INTO employees (first_name, last_name, email, hire_date, salary, department_id, manager_id) VALUES
-- Managers
('John', 'Smith', 'john.smith@company.com', '2020-01-15', 120000.00, 1, NULL),
('Sarah', 'Johnson', 'sarah.johnson@company.com', '2019-03-20', 110000.00, 2, NULL),
('Michael', 'Brown', 'michael.brown@company.com', '2020-06-10', 115000.00, 3, NULL),
('Emily', 'Davis', 'emily.davis@company.com', '2019-11-05', 95000.00, 4, NULL),
('David', 'Wilson', 'david.wilson@company.com', '2020-02-28', 105000.00, 5, NULL),
('Lisa', 'Anderson', 'lisa.anderson@company.com', '2020-04-12', 125000.00, 6, NULL);

-- Regular employees
INSERT INTO employees (first_name, last_name, email, hire_date, salary, department_id, manager_id) VALUES
('Alex', 'Taylor', 'alex.taylor@company.com', '2021-01-10', 85000.00, 1, 1),
('Jessica', 'Martinez', 'jessica.martinez@company.com', '2021-02-15', 82000.00, 1, 1),
('Robert', 'Garcia', 'robert.garcia@company.com', '2021-03-20', 88000.00, 1, 1),
('Amanda', 'Rodriguez', 'amanda.rodriguez@company.com', '2021-01-25', 75000.00, 2, 2),
('Christopher', 'Lee', 'christopher.lee@company.com', '2021-02-10', 78000.00, 2, 2),
('Nicole', 'White', 'nicole.white@company.com', '2021-03-05', 72000.00, 2, 2),
('Daniel', 'Thompson', 'daniel.thompson@company.com', '2021-01-30', 90000.00, 3, 3),
('Rachel', 'Moore', 'rachel.moore@company.com', '2021-02-20', 85000.00, 3, 3),
('Kevin', 'Jackson', 'kevin.jackson@company.com', '2021-03-15', 92000.00, 3, 3),
('Stephanie', 'Martin', 'stephanie.martin@company.com', '2021-01-20', 65000.00, 4, 4),
('Andrew', 'Lee', 'andrew.lee@company.com', '2021-02-25', 68000.00, 4, 4),
('Michelle', 'Perez', 'michelle.perez@company.com', '2021-03-10', 62000.00, 4, 4),
('Ryan', 'Roberts', 'ryan.roberts@company.com', '2021-01-05', 95000.00, 5, 5),
('Lauren', 'Turner', 'lauren.turner@company.com', '2021-02-15', 88000.00, 5, 5),
('Brandon', 'Phillips', 'brandon.phillips@company.com', '2021-03-20', 92000.00, 5, 5),
('Ashley', 'Campbell', 'ashley.campbell@company.com', '2021-01-12', 100000.00, 6, 6),
('Justin', 'Parker', 'justin.parker@company.com', '2021-02-28', 95000.00, 6, 6),
('Brittany', 'Evans', 'brittany.evans@company.com', '2021-03-08', 98000.00, 6, 6);

-- Insert users
INSERT INTO users (email, username, password_hash, is_active) VALUES
('admin@example.com', 'admin', '$2b$10$hashedpassword', TRUE),
('john.doe@example.com', 'johndoe', '$2b$10$hashedpassword', TRUE),
('jane.smith@example.com', 'janesmith', '$2b$10$hashedpassword', TRUE),
('bob.wilson@example.com', 'bobwilson', '$2b$10$hashedpassword', TRUE),
('alice.brown@example.com', 'alicebrown', '$2b$10$hashedpassword', TRUE),
('charlie.davis@example.com', 'charliedavis', '$2b$10$hashedpassword', TRUE),
('diana.miller@example.com', 'dianamiller', '$2b$10$hashedpassword', TRUE),
('edward.garcia@example.com', 'edwardgarcia', '$2b$10$hashedpassword', TRUE),
('fiona.rodriguez@example.com', 'fionarodriguez', '$2b$10$hashedpassword', TRUE),
('george.martinez@example.com', 'georgemartinez', '$2b$10$hashedpassword', TRUE);

-- Insert user profiles
INSERT INTO user_profiles (user_id, first_name, last_name, bio, avatar_url, date_of_birth, phone, address) VALUES
(1, 'Admin', 'User', 'System administrator', '/avatars/admin.jpg', '1985-01-15', '+1-555-0101', '123 Admin St, City, State'),
(2, 'John', 'Doe', 'Software developer passionate about clean code', '/avatars/john.jpg', '1990-03-20', '+1-555-0102', '456 Developer Ave, City, State'),
(3, 'Jane', 'Smith', 'Product manager with 5 years experience', '/avatars/jane.jpg', '1988-07-12', '+1-555-0103', '789 Product Blvd, City, State'),
(4, 'Bob', 'Wilson', 'UX designer focused on user experience', '/avatars/bob.jpg', '1992-11-05', '+1-555-0104', '321 Design St, City, State'),
(5, 'Alice', 'Brown', 'Data scientist specializing in ML', '/avatars/alice.jpg', '1987-09-18', '+1-555-0105', '654 Data Dr, City, State'),
(6, 'Charlie', 'Davis', 'DevOps engineer and cloud specialist', '/avatars/charlie.jpg', '1991-04-25', '+1-555-0106', '987 Cloud Way, City, State'),
(7, 'Diana', 'Miller', 'Frontend developer and UI enthusiast', '/avatars/diana.jpg', '1993-12-08', '+1-555-0107', '147 Frontend Ln, City, State'),
(8, 'Edward', 'Garcia', 'Backend developer and API specialist', '/avatars/edward.jpg', '1989-06-14', '+1-555-0108', '258 Backend Rd, City, State'),
(9, 'Fiona', 'Rodriguez', 'QA engineer and testing expert', '/avatars/fiona.jpg', '1994-02-28', '+1-555-0109', '369 Test Ct, City, State'),
(10, 'George', 'Martinez', 'Full-stack developer and team lead', '/avatars/george.jpg', '1986-08-30', '+1-555-0110', '741 Fullstack Ave, City, State');

-- Insert categories (hierarchical structure)
INSERT INTO categories (name, description, parent_id, is_active) VALUES
-- Main categories
('Electronics', 'Electronic devices and accessories', NULL, TRUE),
('Clothing', 'Apparel and fashion items', NULL, TRUE),
('Books', 'Books and educational materials', NULL, TRUE),
('Home & Garden', 'Home improvement and garden supplies', NULL, TRUE),
('Sports', 'Sports equipment and athletic wear', NULL, TRUE),
('Toys', 'Toys and games for all ages', NULL, TRUE);

-- Subcategories for Electronics
INSERT INTO categories (name, description, parent_id, is_active) VALUES
('Smartphones', 'Mobile phones and accessories', 1, TRUE),
('Laptops', 'Portable computers and accessories', 1, TRUE),
('Tablets', 'Tablet computers and accessories', 1, TRUE),
('Audio', 'Headphones, speakers, and audio equipment', 1, TRUE);

-- Subcategories for Clothing
INSERT INTO categories (name, description, parent_id, is_active) VALUES
('Men\'s Clothing', 'Clothing for men', 2, TRUE),
('Women\'s Clothing', 'Clothing for women', 2, TRUE),
('Kids\' Clothing', 'Clothing for children', 2, TRUE),
('Shoes', 'Footwear for all ages', 2, TRUE);

-- Subcategories for Books
INSERT INTO categories (name, description, parent_id, is_active) VALUES
('Fiction', 'Novels and fictional literature', 3, TRUE),
('Non-Fiction', 'Educational and informational books', 3, TRUE),
('Technical', 'Programming and technical books', 3, TRUE),
('Children\'s Books', 'Books for young readers', 3, TRUE);

-- Insert products
INSERT INTO products (name, description, price, cost, sku, category_id, stock_quantity, is_active) VALUES
-- Electronics - Smartphones
('iPhone 15 Pro', 'Latest iPhone with advanced camera system', 999.99, 650.00, 'IPH15PRO-128', 7, 50, TRUE),
('Samsung Galaxy S24', 'Android flagship with AI features', 899.99, 580.00, 'SAMS24-256', 7, 45, TRUE),
('Google Pixel 8', 'Pure Android experience with great camera', 699.99, 450.00, 'PIXEL8-128', 7, 30, TRUE),

-- Electronics - Laptops
('MacBook Pro 16"', 'Professional laptop for developers', 2499.99, 1800.00, 'MBP16-512', 8, 25, TRUE),
('Dell XPS 15', 'Windows laptop for creative professionals', 1899.99, 1200.00, 'DELLXPS15-512', 8, 35, TRUE),
('Lenovo ThinkPad X1', 'Business laptop with premium features', 1599.99, 1000.00, 'THINKX1-512', 8, 40, TRUE),

-- Electronics - Tablets
('iPad Pro 12.9"', 'Professional tablet for creative work', 1099.99, 700.00, 'IPADPRO12-256', 9, 30, TRUE),
('Samsung Galaxy Tab S9', 'Android tablet with S Pen', 799.99, 500.00, 'TABS9-128', 9, 25, TRUE),

-- Electronics - Audio
('AirPods Pro', 'Wireless earbuds with noise cancellation', 249.99, 150.00, 'AIRPODSPRO', 10, 100, TRUE),
('Sony WH-1000XM5', 'Premium noise-cancelling headphones', 399.99, 250.00, 'SONYWH1000XM5', 10, 60, TRUE),

-- Clothing - Men's
('Men\'s Casual T-Shirt', 'Comfortable cotton t-shirt', 24.99, 12.00, 'MTSHIRT-L', 11, 200, TRUE),
('Men\'s Jeans', 'Classic blue denim jeans', 59.99, 25.00, 'MJEANS-32', 11, 150, TRUE),
('Men\'s Hoodie', 'Warm and comfortable hoodie', 39.99, 20.00, 'MHOODIE-M', 11, 120, TRUE),

-- Clothing - Women's
('Women\'s Blouse', 'Elegant office blouse', 34.99, 18.00, 'WBLOUSE-M', 12, 180, TRUE),
('Women\'s Dress', 'Summer floral dress', 49.99, 25.00, 'WDRESS-M', 12, 90, TRUE),
('Women\'s Cardigan', 'Soft knit cardigan', 29.99, 15.00, 'WCARDIGAN-M', 12, 110, TRUE),

-- Books - Technical
('Clean Code', 'Best practices for writing clean code', 39.99, 20.00, 'BOOK-CLEANCODE', 15, 75, TRUE),
('Design Patterns', 'Gang of Four design patterns', 44.99, 22.00, 'BOOK-DESIGNPATTERNS', 15, 60, TRUE),
('MySQL Cookbook', 'Practical MySQL solutions', 49.99, 25.00, 'BOOK-MYSQLCOOKBOOK', 15, 45, TRUE),
('Prisma Guide', 'Complete guide to Prisma ORM', 29.99, 15.00, 'BOOK-PRISMA', 15, 80, TRUE);

-- Insert customers
INSERT INTO customers (first_name, last_name, email, phone, address, city, state, country, postal_code, is_active) VALUES
('Michael', 'Johnson', 'michael.johnson@email.com', '+1-555-0201', '123 Main St', 'New York', 'NY', 'USA', '10001', TRUE),
('Sarah', 'Williams', 'sarah.williams@email.com', '+1-555-0202', '456 Oak Ave', 'Los Angeles', 'CA', 'USA', '90210', TRUE),
('David', 'Brown', 'david.brown@email.com', '+1-555-0203', '789 Pine Rd', 'Chicago', 'IL', 'USA', '60601', TRUE),
('Emily', 'Davis', 'emily.davis@email.com', '+1-555-0204', '321 Elm St', 'Houston', 'TX', 'USA', '77001', TRUE),
('James', 'Miller', 'james.miller@email.com', '+1-555-0205', '654 Maple Dr', 'Phoenix', 'AZ', 'USA', '85001', TRUE),
('Lisa', 'Garcia', 'lisa.garcia@email.com', '+1-555-0206', '987 Cedar Ln', 'Philadelphia', 'PA', 'USA', '19101', TRUE),
('Robert', 'Rodriguez', 'robert.rodriguez@email.com', '+1-555-0207', '147 Birch Way', 'San Antonio', 'TX', 'USA', '78201', TRUE),
('Jennifer', 'Martinez', 'jennifer.martinez@email.com', '+1-555-0208', '258 Spruce Ct', 'San Diego', 'CA', 'USA', '92101', TRUE),
('Christopher', 'Anderson', 'christopher.anderson@email.com', '+1-555-0209', '369 Willow Ave', 'Dallas', 'TX', 'USA', '75201', TRUE),
('Amanda', 'Taylor', 'amanda.taylor@email.com', '+1-555-0210', '741 Poplar St', 'San Jose', 'CA', 'USA', '95101', TRUE);

-- Insert orders
INSERT INTO orders (customer_id, order_date, status, total_amount, shipping_address, billing_address, payment_method, notes) VALUES
(1, '2024-01-15 10:30:00', 'delivered', 1249.98, '123 Main St, New York, NY 10001', '123 Main St, New York, NY 10001', 'credit_card', 'Customer requested express shipping'),
(2, '2024-01-16 14:20:00', 'shipped', 899.99, '456 Oak Ave, Los Angeles, CA 90210', '456 Oak Ave, Los Angeles, CA 90210', 'paypal', NULL),
(3, '2024-01-17 09:15:00', 'processing', 1599.98, '789 Pine Rd, Chicago, IL 60601', '789 Pine Rd, Chicago, IL 60601', 'credit_card', 'Gift for anniversary'),
(4, '2024-01-18 16:45:00', 'pending', 399.99, '321 Elm St, Houston, TX 77001', '321 Elm St, Houston, TX 77001', 'credit_card', NULL),
(5, '2024-01-19 11:30:00', 'delivered', 84.98, '654 Maple Dr, Phoenix, AZ 85001', '654 Maple Dr, Phoenix, AZ 85001', 'paypal', 'Customer preferred standard shipping'),
(6, '2024-01-20 13:20:00', 'shipped', 1099.99, '987 Cedar Ln, Philadelphia, PA 19101', '987 Cedar Ln, Philadelphia, PA 19101', 'credit_card', NULL),
(7, '2024-01-21 08:45:00', 'processing', 249.99, '147 Birch Way, San Antonio, TX 78201', '147 Birch Way, San Antonio, TX 78201', 'credit_card', 'Birthday gift'),
(8, '2024-01-22 15:10:00', 'pending', 1899.99, '258 Spruce Ct, San Diego, CA 92101', '258 Spruce Ct, San Diego, CA 92101', 'paypal', NULL),
(9, '2024-01-23 12:00:00', 'delivered', 134.97, '369 Willow Ave, Dallas, TX 75201', '369 Willow Ave, Dallas, TX 75201', 'credit_card', 'Office supplies'),
(10, '2024-01-24 17:30:00', 'shipped', 2499.99, '741 Poplar St, San Jose, CA 95101', '741 Poplar St, San Jose, CA 95101', 'credit_card', 'Professional development');

-- Insert order items
INSERT INTO order_items (order_id, product_id, quantity, unit_price, total_price) VALUES
-- Order 1: iPhone 15 Pro + AirPods Pro
(1, 1, 1, 999.99, 999.99),
(1, 9, 1, 249.99, 249.99),

-- Order 2: Samsung Galaxy S24
(2, 2, 1, 899.99, 899.99),

-- Order 3: MacBook Pro + Clean Code book
(3, 4, 1, 2499.99, 2499.99),
(3, 17, 1, 39.99, 39.99),

-- Order 4: Sony Headphones
(4, 10, 1, 399.99, 399.99),

-- Order 5: Men's clothing items
(5, 11, 2, 24.99, 49.98),
(5, 12, 1, 59.99, 59.99),

-- Order 6: iPad Pro
(6, 7, 1, 1099.99, 1099.99),

-- Order 7: AirPods Pro
(7, 9, 1, 249.99, 249.99),

-- Order 8: Dell XPS 15
(8, 5, 1, 1899.99, 1899.99),

-- Order 9: Books
(9, 17, 2, 39.99, 79.98),
(9, 18, 1, 44.99, 44.99),

-- Order 10: MacBook Pro 16"
(10, 4, 1, 2499.99, 2499.99);

-- Insert posts
INSERT INTO posts (title, content, excerpt, author_id, status, published_at, view_count) VALUES
('Getting Started with MySQL', 'MySQL is a powerful relational database management system...', 'Learn the basics of MySQL database management', 2, 'published', '2024-01-10 09:00:00', 1250),
('Advanced Prisma Queries', 'Prisma provides a powerful query API that allows you to...', 'Master complex Prisma query patterns', 3, 'published', '2024-01-12 14:30:00', 890),
('Database Optimization Techniques', 'Performance optimization is crucial for any application...', 'Learn how to optimize your database queries', 4, 'published', '2024-01-15 11:20:00', 1560),
('Understanding SQL Joins', 'SQL joins are fundamental to relational databases...', 'Master different types of SQL joins', 5, 'published', '2024-01-18 16:45:00', 2100),
('Prisma vs Raw SQL', 'When should you use Prisma and when should you write raw SQL...', 'Compare Prisma ORM with raw SQL queries', 6, 'published', '2024-01-20 10:15:00', 1780),
('MySQL Indexing Best Practices', 'Proper indexing can dramatically improve query performance...', 'Learn the best practices for MySQL indexing', 7, 'published', '2024-01-22 13:30:00', 1340),
('Working with Transactions', 'Transactions ensure data consistency and integrity...', 'Understand MySQL transaction management', 8, 'published', '2024-01-25 15:20:00', 980),
('Database Design Patterns', 'Good database design is the foundation of any application...', 'Learn common database design patterns', 9, 'published', '2024-01-28 12:00:00', 1120),
('Performance Monitoring', 'Monitoring your database performance is essential...', 'Tools and techniques for database monitoring', 10, 'published', '2024-01-30 17:30:00', 760),
('Security Best Practices', 'Database security should never be overlooked...', 'Essential security practices for MySQL', 2, 'draft', NULL, 0);

-- Insert tags
INSERT INTO tags (name, description) VALUES
('MySQL', 'MySQL database related content'),
('Prisma', 'Prisma ORM related content'),
('Performance', 'Performance optimization content'),
('Security', 'Security related content'),
('Tutorial', 'Step-by-step tutorials'),
('Best Practices', 'Best practices and guidelines'),
('Database Design', 'Database design patterns and principles'),
('Optimization', 'Query and database optimization'),
('Transactions', 'Database transaction management'),
('Indexing', 'Database indexing strategies');

-- Insert post_tags (many-to-many relationship)
INSERT INTO post_tags (post_id, tag_id) VALUES
(1, 1), (1, 5), (1, 6),           -- MySQL, Tutorial, Best Practices
(2, 2), (2, 5), (2, 6),           -- Prisma, Tutorial, Best Practices
(3, 1), (3, 3), (3, 8),           -- MySQL, Performance, Optimization
(4, 1), (4, 5), (4, 7),           -- MySQL, Tutorial, Database Design
(5, 1), (5, 2), (5, 6),           -- MySQL, Prisma, Best Practices
(6, 1), (6, 3), (6, 8), (6, 10),  -- MySQL, Performance, Optimization, Indexing
(7, 1), (7, 5), (7, 9),           -- MySQL, Tutorial, Transactions
(8, 1), (8, 6), (8, 7),           -- MySQL, Best Practices, Database Design
(9, 1), (9, 3), (9, 8),           -- MySQL, Performance, Optimization
(10, 1), (10, 4), (10, 6);        -- MySQL, Security, Best Practices

-- Insert comments
INSERT INTO comments (post_id, user_id, parent_id, content, is_approved, created_at) VALUES
(1, 3, NULL, 'Great tutorial! Very helpful for beginners.', TRUE, '2024-01-10 10:30:00'),
(1, 4, NULL, 'Could you add more examples for complex queries?', TRUE, '2024-01-10 11:15:00'),
(1, 5, 2, 'I\'ll create a follow-up post with advanced examples.', TRUE, '2024-01-10 12:00:00'),
(2, 6, NULL, 'This really helped me understand Prisma better!', TRUE, '2024-01-12 15:45:00'),
(2, 7, NULL, 'What about performance comparison with raw SQL?', TRUE, '2024-01-12 16:20:00'),
(3, 8, NULL, 'Excellent tips on optimization. Saved me hours!', TRUE, '2024-01-15 12:30:00'),
(4, 9, NULL, 'Finally understand joins properly. Thank you!', TRUE, '2024-01-18 17:15:00'),
(5, 10, NULL, 'Great comparison. When do you recommend using raw SQL?', TRUE, '2024-01-20 11:45:00'),
(6, 2, NULL, 'Indexing made such a difference in my queries!', TRUE, '2024-01-22 14:20:00'),
(7, 3, NULL, 'Transactions are so important. Great explanation!', TRUE, '2024-01-25 16:10:00');

-- Update order totals based on order items
UPDATE orders o 
SET total_amount = (
    SELECT SUM(total_price) 
    FROM order_items oi 
    WHERE oi.order_id = o.id
);

-- Show sample data summary
SELECT 'Departments' as table_name, COUNT(*) as record_count FROM departments
UNION ALL
SELECT 'Employees', COUNT(*) FROM employees
UNION ALL
SELECT 'Users', COUNT(*) FROM users
UNION ALL
SELECT 'Categories', COUNT(*) FROM categories
UNION ALL
SELECT 'Products', COUNT(*) FROM products
UNION ALL
SELECT 'Customers', COUNT(*) FROM customers
UNION ALL
SELECT 'Orders', COUNT(*) FROM orders
UNION ALL
SELECT 'Order Items', COUNT(*) FROM order_items
UNION ALL
SELECT 'Posts', COUNT(*) FROM posts
UNION ALL
SELECT 'Tags', COUNT(*) FROM tags
UNION ALL
SELECT 'Comments', COUNT(*) FROM comments;

-- Show some sample queries to verify data
SELECT 'Sample Queries:' as info;
SELECT 'Total revenue:', SUM(total_amount) FROM orders WHERE status = 'delivered';
SELECT 'Most popular product:', p.name, COUNT(oi.id) as order_count 
FROM products p 
JOIN order_items oi ON p.id = oi.product_id 
GROUP BY p.id, p.name 
ORDER BY order_count DESC 
LIMIT 1;
