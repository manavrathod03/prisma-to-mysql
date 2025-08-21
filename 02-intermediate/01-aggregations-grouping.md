# Level 2: Intermediate MySQL - Aggregations & Grouping

## Overview
Learn how to translate Prisma's aggregation methods to MySQL's powerful GROUP BY and aggregate functions for data analysis and reporting.

## Prisma vs MySQL: Aggregations

### Prisma Aggregation Methods
```typescript
// Prisma aggregation examples
const userCount = await prisma.user.count()
const avgSalary = await prisma.employee.aggregate({
  _avg: { salary: true }
})
const salesByMonth = await prisma.order.groupBy({
  by: ['createdAt'],
  _sum: { totalAmount: true }
})
```

### MySQL Equivalent
```sql
-- MySQL aggregation examples
SELECT COUNT(*) FROM users;
SELECT AVG(salary) FROM employees;
SELECT DATE_FORMAT(created_at, '%Y-%m') as month, 
       SUM(total_amount) as total_sales 
FROM orders 
GROUP BY DATE_FORMAT(created_at, '%Y-%m');
```

## Core Aggregate Functions

### 1. COUNT - Counting Records
```sql
-- Count all users
SELECT COUNT(*) FROM users;

-- Count non-null values
SELECT COUNT(email) FROM users;

-- Count distinct values
SELECT COUNT(DISTINCT department_id) FROM employees;

-- Count with conditions
SELECT COUNT(*) FROM orders WHERE status = 'completed';
```

### 2. SUM - Summing Values
```sql
-- Total sales
SELECT SUM(total_amount) FROM orders;

-- Sum with conditions
SELECT SUM(total_amount) FROM orders WHERE status = 'completed';

-- Sum multiple columns
SELECT SUM(quantity * unit_price) as total_value FROM order_items;
```

### 3. AVG - Average Values
```sql
-- Average salary
SELECT AVG(salary) FROM employees;

-- Average with conditions
SELECT AVG(salary) FROM employees WHERE department_id = 1;

-- Round average for readability
SELECT ROUND(AVG(salary), 2) as avg_salary FROM employees;
```

### 4. MIN/MAX - Finding Extremes
```sql
-- Find salary range
SELECT MIN(salary) as min_salary, MAX(salary) as max_salary FROM employees;

-- Find earliest and latest orders
SELECT MIN(created_at) as first_order, MAX(created_at) as last_order FROM orders;
```

## GROUP BY - Grouping Data

### Basic Grouping
```sql
-- Sales by department
SELECT department_id, SUM(total_amount) as total_sales
FROM orders o
JOIN employees e ON o.employee_id = e.id
GROUP BY department_id;

-- Orders by status
SELECT status, COUNT(*) as order_count
FROM orders
GROUP BY status;
```

### Multiple Column Grouping
```sql
-- Sales by department and month
SELECT 
    d.name as department,
    DATE_FORMAT(o.created_at, '%Y-%m') as month,
    SUM(o.total_amount) as total_sales,
    COUNT(o.id) as order_count
FROM orders o
JOIN employees e ON o.employee_id = e.id
JOIN departments d ON e.department_id = d.id
GROUP BY d.id, DATE_FORMAT(o.created_at, '%Y-%m')
ORDER BY month, total_sales DESC;
```

### Grouping with Date Functions
```sql
-- Sales by year, month, day
SELECT 
    YEAR(created_at) as year,
    MONTH(created_at) as month,
    DAY(created_at) as day,
    SUM(total_amount) as daily_sales
FROM orders
GROUP BY YEAR(created_at), MONTH(created_at), DAY(created_at)
ORDER BY year DESC, month DESC, day DESC;
```

## HAVING - Filtering Grouped Results

### Filtering Aggregated Data
```sql
-- Departments with sales > $10,000
SELECT 
    d.name as department,
    SUM(o.total_amount) as total_sales
FROM orders o
JOIN employees e ON o.employee_id = e.id
JOIN departments d ON e.department_id = d.id
GROUP BY d.id
HAVING total_sales > 10000
ORDER BY total_sales DESC;
```

### Complex HAVING Conditions
```sql
-- Products with average rating > 4 and more than 10 reviews
SELECT 
    p.name as product,
    AVG(c.rating) as avg_rating,
    COUNT(c.id) as review_count
FROM products p
LEFT JOIN comments c ON p.id = c.product_id
GROUP BY p.id
HAVING avg_rating > 4 AND review_count > 10
ORDER BY avg_rating DESC;
```

## Advanced Aggregation Techniques

### 1. Conditional Aggregations (CASE Statements)
```sql
-- Sales by status
SELECT 
    SUM(CASE WHEN status = 'completed' THEN total_amount ELSE 0 END) as completed_sales,
    SUM(CASE WHEN status = 'pending' THEN total_amount ELSE 0 END) as pending_sales,
    SUM(CASE WHEN status = 'cancelled' THEN total_amount ELSE 0 END) as cancelled_sales
FROM orders;
```

### 2. Window Functions with Aggregations
```sql
-- Running total of sales
SELECT 
    created_at,
    total_amount,
    SUM(total_amount) OVER (ORDER BY created_at) as running_total
FROM orders
ORDER BY created_at;
```

### 3. Subqueries in Aggregations
```sql
-- Products with above-average prices
SELECT 
    name,
    price,
    (SELECT AVG(price) FROM products) as avg_price
FROM products
WHERE price > (SELECT AVG(price) FROM products);
```

## Real-World Examples

### E-commerce Analytics Dashboard
```sql
-- Monthly sales dashboard
SELECT 
    DATE_FORMAT(created_at, '%Y-%m') as month,
    COUNT(*) as total_orders,
    SUM(total_amount) as total_revenue,
    AVG(total_amount) as avg_order_value,
    COUNT(DISTINCT customer_id) as unique_customers
FROM orders
WHERE status = 'completed'
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY month DESC;
```

### Employee Performance Analysis
```sql
-- Employee sales performance
SELECT 
    e.first_name,
    e.last_name,
    d.name as department,
    COUNT(o.id) as orders_processed,
    SUM(o.total_amount) as total_sales,
    AVG(o.total_amount) as avg_order_value,
    RANK() OVER (ORDER BY SUM(o.total_amount) DESC) as sales_rank
FROM employees e
LEFT JOIN orders o ON e.id = o.employee_id
JOIN departments d ON e.department_id = d.id
WHERE o.status = 'completed' OR o.id IS NULL
GROUP BY e.id
ORDER BY total_sales DESC;
```

### Customer Segmentation
```sql
-- Customer spending analysis
SELECT 
    CASE 
        WHEN total_spent >= 1000 THEN 'High Value'
        WHEN total_spent >= 500 THEN 'Medium Value'
        ELSE 'Low Value'
    END as customer_segment,
    COUNT(*) as customer_count,
    AVG(total_spent) as avg_spending,
    SUM(total_spent) as segment_revenue
FROM (
    SELECT 
        customer_id,
        SUM(total_amount) as total_spent
    FROM orders
    WHERE status = 'completed'
    GROUP BY customer_id
) customer_totals
GROUP BY 
    CASE 
        WHEN total_spent >= 1000 THEN 'High Value'
        WHEN total_spent >= 500 THEN 'Medium Value'
        ELSE 'Low Value'
    END
ORDER BY avg_spending DESC;
```

## Performance Optimization

### Indexes for Aggregations
```sql
-- Create indexes for commonly grouped columns
CREATE INDEX idx_orders_status_created ON orders(status, created_at);
CREATE INDEX idx_orders_customer_status ON orders(customer_id, status);
CREATE INDEX idx_employees_department ON employees(department_id);
```

### Query Optimization Tips
1. **Use WHERE before GROUP BY** to reduce data volume
2. **Index grouped columns** for better performance
3. **Limit GROUP BY columns** to necessary ones
4. **Use HAVING sparingly** - prefer WHERE when possible
5. **Consider materialized views** for complex aggregations

## Practice Exercises

### Exercise 1: Sales Analysis
Write queries to find:
1. Total revenue by product category
2. Top 5 customers by total spending
3. Monthly sales growth percentage
4. Products with highest profit margins

### Exercise 2: Employee Analytics
Write queries to find:
1. Department performance comparison
2. Employee productivity ranking
3. Salary distribution by department
4. Manager effectiveness (team performance)

### Exercise 3: Customer Insights
Write queries to find:
1. Customer lifetime value
2. Purchase frequency analysis
3. Customer retention rates
4. Geographic sales distribution

## Common Pitfalls

### 1. GROUP BY Column Mismatch
```sql
-- ❌ Error: Column not in GROUP BY
SELECT department_id, name, COUNT(*) 
FROM employees 
GROUP BY department_id;

-- ✅ Correct: Include all non-aggregated columns
SELECT department_id, COUNT(*) 
FROM employees 
GROUP BY department_id;
```

### 2. HAVING vs WHERE Confusion
```sql
-- ❌ Inefficient: Using HAVING for individual rows
SELECT department_id, COUNT(*) 
FROM employees 
GROUP BY department_id 
HAVING salary > 50000;

-- ✅ Efficient: Use WHERE for individual row filtering
SELECT department_id, COUNT(*) 
FROM employees 
WHERE salary > 50000
GROUP BY department_id;
```

### 3. NULL Handling in Aggregations
```sql
-- Be aware of NULL behavior
SELECT 
    COUNT(*) as total_rows,           -- Counts all rows
    COUNT(email) as non_null_emails,  -- Counts non-NULL emails
    COUNT(DISTINCT email) as unique_emails
FROM users;
```

## Best Practices

1. **Always use meaningful aliases** for aggregated columns
2. **Test aggregations with small datasets** first
3. **Use appropriate data types** for calculations
4. **Handle NULL values** explicitly when needed
5. **Document complex aggregation logic** with comments
6. **Validate results** with manual calculations
7. **Consider performance implications** of complex aggregations

## Next Steps

In the next lesson, we'll explore **Subqueries and Common Table Expressions (CTEs)** to build even more complex analytical queries and break down complex logic into manageable pieces.
