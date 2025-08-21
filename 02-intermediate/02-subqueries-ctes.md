# Level 2: Intermediate MySQL - Subqueries & Common Table Expressions (CTEs)

## Overview
Learn how to translate Prisma's nested queries and complex logic into MySQL's powerful subqueries and Common Table Expressions (CTEs) for building sophisticated analytical queries.

## Prisma vs MySQL: Complex Queries

### Prisma Nested Queries
```typescript
// Prisma complex query example
const usersWithOrders = await prisma.user.findMany({
  where: {
    orders: {
      some: {
        totalAmount: {
          gt: 100
        }
      }
    }
  },
  include: {
    orders: {
      where: {
        status: 'completed'
      }
    }
  }
})
```

### MySQL Equivalent with Subqueries
```sql
-- MySQL equivalent with subqueries
SELECT u.*, o.*
FROM users u
INNER JOIN orders o ON u.id = o.customer_id
WHERE u.id IN (
    SELECT DISTINCT customer_id 
    FROM orders 
    WHERE total_amount > 100
)
AND o.status = 'completed';
```

## Types of Subqueries

### 1. Scalar Subqueries (Single Value)
```sql
-- Find employees with above-average salary
SELECT 
    first_name,
    last_name,
    salary,
    (SELECT AVG(salary) FROM employees) as avg_salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);
```

### 2. Column Subqueries (Single Column)
```sql
-- Find customers who made orders in the last 30 days
SELECT *
FROM customers
WHERE id IN (
    SELECT DISTINCT customer_id 
    FROM orders 
    WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
);
```

### 3. Table Subqueries (Multiple Columns)
```sql
-- Find top 5 customers by total spending
SELECT 
    c.first_name,
    c.last_name,
    customer_totals.total_spent
FROM customers c
INNER JOIN (
    SELECT 
        customer_id,
        SUM(total_amount) as total_spent
    FROM orders
    WHERE status = 'completed'
    GROUP BY customer_id
    ORDER BY total_spent DESC
    LIMIT 5
) customer_totals ON c.id = customer_totals.customer_id;
```

## Subquery Categories

### 1. WHERE Clause Subqueries

#### IN Subqueries
```sql
-- Products purchased by high-value customers
SELECT *
FROM products
WHERE id IN (
    SELECT DISTINCT product_id
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.id
    WHERE o.customer_id IN (
        SELECT customer_id
        FROM orders
        WHERE status = 'completed'
        GROUP BY customer_id
        HAVING SUM(total_amount) > 1000
    )
);
```

#### EXISTS Subqueries
```sql
-- Customers who have made at least one order
SELECT *
FROM customers c
WHERE EXISTS (
    SELECT 1 
    FROM orders o 
    WHERE o.customer_id = c.id
);

-- Customers who have NOT made any orders
SELECT *
FROM customers c
WHERE NOT EXISTS (
    SELECT 1 
    FROM orders o 
    WHERE o.customer_id = c.id
);
```

#### Comparison Subqueries
```sql
-- Employees with salary higher than their department average
SELECT 
    e.first_name,
    e.last_name,
    e.salary,
    d.name as department
FROM employees e
JOIN departments d ON e.department_id = d.id
WHERE e.salary > (
    SELECT AVG(salary) 
    FROM employees 
    WHERE department_id = e.department_id
);
```

### 2. FROM Clause Subqueries (Derived Tables)
```sql
-- Monthly sales with running totals
SELECT 
    month,
    total_sales,
    SUM(total_sales) OVER (ORDER BY month) as running_total
FROM (
    SELECT 
        DATE_FORMAT(created_at, '%Y-%m') as month,
        SUM(total_amount) as total_sales
    FROM orders
    WHERE status = 'completed'
    GROUP BY DATE_FORMAT(created_at, '%Y-%m')
) monthly_sales
ORDER BY month;
```

### 3. SELECT Clause Subqueries
```sql
-- Employee list with their order count
SELECT 
    e.first_name,
    e.last_name,
    (SELECT COUNT(*) FROM orders WHERE employee_id = e.id) as order_count,
    (SELECT SUM(total_amount) FROM orders WHERE employee_id = e.id) as total_sales
FROM employees e;
```

## Common Table Expressions (CTEs)

### Basic CTE Syntax
```sql
WITH cte_name AS (
    SELECT column1, column2
    FROM table_name
    WHERE condition
)
SELECT * FROM cte_name;
```

### Simple CTE Examples

#### Customer Spending Analysis
```sql
WITH customer_spending AS (
    SELECT 
        customer_id,
        SUM(total_amount) as total_spent,
        COUNT(*) as order_count
    FROM orders
    WHERE status = 'completed'
    GROUP BY customer_id
)
SELECT 
    c.first_name,
    c.last_name,
    cs.total_spent,
    cs.order_count,
    cs.total_spent / cs.order_count as avg_order_value
FROM customers c
JOIN customer_spending cs ON c.id = cs.customer_id
ORDER BY cs.total_spent DESC;
```

#### Department Performance
```sql
WITH dept_stats AS (
    SELECT 
        department_id,
        COUNT(*) as employee_count,
        AVG(salary) as avg_salary,
        SUM(salary) as total_salary
    FROM employees
    GROUP BY department_id
)
SELECT 
    d.name as department,
    ds.employee_count,
    ds.avg_salary,
    ds.total_salary
FROM departments d
JOIN dept_stats ds ON d.id = ds.department_id
ORDER BY ds.avg_salary DESC;
```

### Multiple CTEs
```sql
WITH 
monthly_sales AS (
    SELECT 
        DATE_FORMAT(created_at, '%Y-%m') as month,
        SUM(total_amount) as total_sales,
        COUNT(*) as order_count
    FROM orders
    WHERE status = 'completed'
    GROUP BY DATE_FORMAT(created_at, '%Y-%m')
),
sales_growth AS (
    SELECT 
        month,
        total_sales,
        order_count,
        LAG(total_sales) OVER (ORDER BY month) as prev_month_sales,
        LAG(order_count) OVER (ORDER BY month) as prev_month_orders
    FROM monthly_sales
)
SELECT 
    month,
    total_sales,
    order_count,
    ROUND(((total_sales - prev_month_sales) / prev_month_sales) * 100, 2) as sales_growth_pct,
    ROUND(((order_count - prev_month_orders) / prev_month_orders) * 100, 2) as order_growth_pct
FROM sales_growth
WHERE prev_month_sales IS NOT NULL
ORDER BY month;
```

### Recursive CTEs
```sql
-- Employee hierarchy (manager -> subordinates)
WITH RECURSIVE employee_hierarchy AS (
    -- Base case: top-level managers (no manager_id)
    SELECT 
        id,
        first_name,
        last_name,
        manager_id,
        0 as level,
        CAST(first_name AS CHAR(1000)) as hierarchy_path
    FROM employees
    WHERE manager_id IS NULL
    
    UNION ALL
    
    -- Recursive case: subordinates
    SELECT 
        e.id,
        e.first_name,
        e.last_name,
        e.manager_id,
        eh.level + 1,
        CONCAT(eh.hierarchy_path, ' -> ', e.first_name) as hierarchy_path
    FROM employees e
    JOIN employee_hierarchy eh ON e.manager_id = eh.id
)
SELECT 
    level,
    first_name,
    last_name,
    hierarchy_path
FROM employee_hierarchy
ORDER BY level, first_name;
```

## Advanced Subquery Techniques

### 1. Correlated Subqueries
```sql
-- Products with price higher than category average
SELECT 
    p.name,
    p.price,
    c.name as category,
    (SELECT AVG(price) FROM products WHERE category_id = p.category_id) as category_avg
FROM products p
JOIN categories c ON p.category_id = c.id
WHERE p.price > (
    SELECT AVG(price) 
    FROM products 
    WHERE category_id = p.category_id
);
```

### 2. Subqueries with Aggregations
```sql
-- Departments with above-average employee count
SELECT 
    d.name,
    COUNT(e.id) as employee_count
FROM departments d
LEFT JOIN employees e ON d.id = e.department_id
GROUP BY d.id
HAVING COUNT(e.id) > (
    SELECT AVG(dept_employee_count)
    FROM (
        SELECT COUNT(*) as dept_employee_count
        FROM employees
        GROUP BY department_id
    ) dept_counts
);
```

### 3. Window Functions in Subqueries
```sql
-- Top 3 products per category by sales
SELECT 
    category_name,
    product_name,
    total_sales,
    sales_rank
FROM (
    SELECT 
        c.name as category_name,
        p.name as product_name,
        SUM(oi.quantity * oi.unit_price) as total_sales,
        RANK() OVER (PARTITION BY c.id ORDER BY SUM(oi.quantity * oi.unit_price) DESC) as sales_rank
    FROM products p
    JOIN categories c ON p.category_id = c.id
    LEFT JOIN order_items oi ON p.id = oi.product_id
    GROUP BY p.id
) ranked_products
WHERE sales_rank <= 3;
```

## Real-World Complex Examples

### E-commerce Analytics Dashboard
```sql
WITH 
customer_segments AS (
    SELECT 
        customer_id,
        CASE 
            WHEN total_spent >= 1000 THEN 'High Value'
            WHEN total_spent >= 500 THEN 'Medium Value'
            ELSE 'Low Value'
        END as segment
    FROM (
        SELECT 
            customer_id,
            SUM(total_amount) as total_spent
        FROM orders
        WHERE status = 'completed'
        GROUP BY customer_id
    ) customer_totals
),
monthly_metrics AS (
    SELECT 
        DATE_FORMAT(created_at, '%Y-%m') as month,
        COUNT(*) as total_orders,
        SUM(total_amount) as total_revenue,
        COUNT(DISTINCT customer_id) as unique_customers,
        AVG(total_amount) as avg_order_value
    FROM orders
    WHERE status = 'completed'
    GROUP BY DATE_FORMAT(created_at, '%Y-%m')
),
product_performance AS (
    SELECT 
        p.name as product_name,
        c.name as category,
        SUM(oi.quantity) as units_sold,
        SUM(oi.quantity * oi.unit_price) as revenue,
        RANK() OVER (PARTITION BY c.id ORDER BY SUM(oi.quantity * oi.unit_price) DESC) as category_rank
    FROM products p
    JOIN categories c ON p.category_id = c.id
    LEFT JOIN order_items oi ON p.id = oi.product_id
    LEFT JOIN orders o ON oi.order_id = o.id AND o.status = 'completed'
    GROUP BY p.id
)
SELECT 
    'Monthly Metrics' as report_type,
    month as period,
    total_orders,
    total_revenue,
    unique_customers,
    avg_order_value
FROM monthly_metrics
UNION ALL
SELECT 
    'Product Performance' as report_type,
    product_name as period,
    units_sold,
    revenue,
    category_rank,
    NULL
FROM product_performance
WHERE category_rank <= 5;
```

### Employee Performance Analysis
```sql
WITH 
employee_sales AS (
    SELECT 
        e.id,
        e.first_name,
        e.last_name,
        d.name as department,
        COUNT(o.id) as orders_processed,
        SUM(o.total_amount) as total_sales,
        AVG(o.total_amount) as avg_order_value
    FROM employees e
    LEFT JOIN orders o ON e.id = o.employee_id AND o.status = 'completed'
    JOIN departments d ON e.department_id = d.id
    GROUP BY e.id
),
department_rankings AS (
    SELECT 
        *,
        RANK() OVER (ORDER BY total_sales DESC) as overall_rank,
        RANK() OVER (PARTITION BY department ORDER BY total_sales DESC) as dept_rank
    FROM employee_sales
),
manager_effectiveness AS (
    SELECT 
        m.id as manager_id,
        m.first_name as manager_name,
        COUNT(e.id) as team_size,
        AVG(e.salary) as avg_team_salary,
        SUM(es.total_sales) as team_total_sales
    FROM employees m
    JOIN employees e ON m.id = e.manager_id
    JOIN employee_sales es ON e.id = es.id
    GROUP BY m.id
)
SELECT 
    'Employee Performance' as analysis_type,
    first_name,
    last_name,
    department,
    orders_processed,
    total_sales,
    overall_rank,
    dept_rank
FROM department_rankings
WHERE overall_rank <= 10
UNION ALL
SELECT 
    'Manager Effectiveness' as analysis_type,
    manager_name,
    '',
    '',
    team_size,
    team_total_sales,
    NULL,
    NULL
FROM manager_effectiveness
ORDER BY analysis_type, total_sales DESC;
```

## Performance Optimization

### Subquery Optimization Tips
1. **Use EXISTS instead of IN** for large datasets
2. **Index columns used in subqueries**
3. **Avoid correlated subqueries** when possible
4. **Use CTEs for complex logic** instead of nested subqueries
5. **Limit subquery result sets** with WHERE clauses

### CTE Optimization
```sql
-- Create indexes for CTE performance
CREATE INDEX idx_orders_customer_status ON orders(customer_id, status);
CREATE INDEX idx_orders_created_status ON orders(created_at, status);
CREATE INDEX idx_employees_department ON employees(department_id);
CREATE INDEX idx_employees_manager ON employees(manager_id);
```

## Common Pitfalls

### 1. Subquery Returns Multiple Rows
```sql
-- ❌ Error: Subquery returns more than one row
SELECT name, price FROM products 
WHERE price > (SELECT price FROM products WHERE category_id = 1);

-- ✅ Correct: Use aggregate function
SELECT name, price FROM products 
WHERE price > (SELECT AVG(price) FROM products WHERE category_id = 1);
```

### 2. Correlated Subquery Performance
```sql
-- ❌ Inefficient: Correlated subquery for each row
SELECT 
    e.first_name,
    (SELECT COUNT(*) FROM orders WHERE employee_id = e.id) as order_count
FROM employees e;

-- ✅ Efficient: Use JOIN instead
SELECT 
    e.first_name,
    COUNT(o.id) as order_count
FROM employees e
LEFT JOIN orders o ON e.id = o.employee_id
GROUP BY e.id;
```

### 3. CTE Recursion Limits
```sql
-- Set recursion limit for recursive CTEs
SET SESSION cte_max_recursion_depth = 1000;
```

## Best Practices

1. **Use CTEs for complex logic** to improve readability
2. **Test subqueries independently** before combining
3. **Use meaningful CTE names** that describe the data
4. **Limit subquery result sets** with WHERE clauses
5. **Consider performance implications** of correlated subqueries
6. **Use EXISTS for existence checks** instead of IN with large datasets
7. **Document complex CTEs** with comments

## Practice Exercises

### Exercise 1: Customer Analysis
Write queries using subqueries and CTEs to find:
1. Customers who spent more than the average customer
2. Top 3 customers per month
3. Customers who haven't ordered in 90 days
4. Customer lifetime value calculation

### Exercise 2: Product Analytics
Write queries using subqueries and CTEs to find:
1. Products with above-average sales in their category
2. Top-selling products by quarter
3. Products with declining sales trends
4. Cross-selling opportunities

### Exercise 3: Employee Insights
Write queries using subqueries and CTEs to find:
1. Employees with above-average performance in their department
2. Manager effectiveness rankings
3. Employee promotion candidates
4. Team performance analysis

## Next Steps

In the next lesson, we'll explore **Window Functions** to perform advanced analytical operations like running totals, rankings, and time-series analysis.
