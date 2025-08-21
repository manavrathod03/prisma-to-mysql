# Level 2: Intermediate MySQL - Window Functions

## Overview
Learn how to translate Prisma's analytical operations into MySQL's powerful window functions for advanced data analysis, rankings, running totals, and time-series calculations.

## Prisma vs MySQL: Analytical Operations

### Prisma Analytical Queries
```typescript
// Prisma doesn't have built-in window functions
// You'd typically need to process data in application code
const orders = await prisma.order.findMany({
  orderBy: { createdAt: 'asc' }
})
// Then calculate running totals in JavaScript
```

### MySQL Window Functions
```sql
-- MySQL window functions for analytical operations
SELECT 
    created_at,
    total_amount,
    SUM(total_amount) OVER (ORDER BY created_at) as running_total,
    ROW_NUMBER() OVER (ORDER BY total_amount DESC) as rank
FROM orders
ORDER BY created_at;
```

## Window Function Basics

### Syntax Structure
```sql
SELECT 
    column1,
    column2,
    window_function(column3) OVER (
        [PARTITION BY column4, column5]
        [ORDER BY column6 [ASC|DESC]]
        [ROWS|RANGE frame_specification]
    ) as result_column
FROM table_name;
```

### Core Window Functions

#### 1. ROW_NUMBER() - Sequential Row Numbers
```sql
-- Rank employees by salary
SELECT 
    first_name,
    last_name,
    salary,
    ROW_NUMBER() OVER (ORDER BY salary DESC) as salary_rank
FROM employees;

-- Rank within departments
SELECT 
    first_name,
    last_name,
    department_id,
    salary,
    ROW_NUMBER() OVER (PARTITION BY department_id ORDER BY salary DESC) as dept_rank
FROM employees;
```

#### 2. RANK() - Ranking with Ties
```sql
-- Rank products by sales (ties get same rank, gaps in sequence)
SELECT 
    p.name as product,
    SUM(oi.quantity * oi.unit_price) as total_sales,
    RANK() OVER (ORDER BY SUM(oi.quantity * oi.unit_price) DESC) as sales_rank
FROM products p
LEFT JOIN order_items oi ON p.id = oi.product_id
GROUP BY p.id
ORDER BY total_sales DESC;
```

#### 3. DENSE_RANK() - Dense Ranking
```sql
-- Dense rank (no gaps in sequence)
SELECT 
    first_name,
    last_name,
    salary,
    DENSE_RANK() OVER (ORDER BY salary DESC) as dense_rank
FROM employees;
```

#### 4. NTILE() - Bucket Distribution
```sql
-- Divide employees into 4 salary quartiles
SELECT 
    first_name,
    last_name,
    salary,
    NTILE(4) OVER (ORDER BY salary DESC) as salary_quartile
FROM employees;
```

## Aggregate Window Functions

### 1. SUM() - Running Totals
```sql
-- Running total of sales
SELECT 
    created_at,
    total_amount,
    SUM(total_amount) OVER (ORDER BY created_at) as running_total
FROM orders
ORDER BY created_at;

-- Running total by customer
SELECT 
    customer_id,
    created_at,
    total_amount,
    SUM(total_amount) OVER (
        PARTITION BY customer_id 
        ORDER BY created_at
    ) as customer_running_total
FROM orders
ORDER BY customer_id, created_at;
```

### 2. AVG() - Moving Averages
```sql
-- 3-month moving average of sales
SELECT 
    DATE_FORMAT(created_at, '%Y-%m') as month,
    SUM(total_amount) as monthly_sales,
    AVG(SUM(total_amount)) OVER (
        ORDER BY DATE_FORMAT(created_at, '%Y-%m')
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) as moving_avg_3months
FROM orders
WHERE status = 'completed'
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY month;
```

### 3. COUNT() - Cumulative Counts
```sql
-- Cumulative order count by customer
SELECT 
    customer_id,
    created_at,
    COUNT(*) OVER (
        PARTITION BY customer_id 
        ORDER BY created_at
    ) as cumulative_orders
FROM orders
ORDER BY customer_id, created_at;
```

## Navigation Window Functions

### 1. LAG() - Previous Row Values
```sql
-- Compare current month sales with previous month
SELECT 
    DATE_FORMAT(created_at, '%Y-%m') as month,
    SUM(total_amount) as current_month_sales,
    LAG(SUM(total_amount)) OVER (ORDER BY DATE_FORMAT(created_at, '%Y-%m')) as prev_month_sales,
    ROUND(((SUM(total_amount) - LAG(SUM(total_amount)) OVER (ORDER BY DATE_FORMAT(created_at, '%Y-%m'))) / 
           LAG(SUM(total_amount)) OVER (ORDER BY DATE_FORMAT(created_at, '%Y-%m'))) * 100, 2) as growth_pct
FROM orders
WHERE status = 'completed'
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY month;
```

### 2. LEAD() - Next Row Values
```sql
-- Compare current month with next month
SELECT 
    DATE_FORMAT(created_at, '%Y-%m') as month,
    SUM(total_amount) as current_month_sales,
    LEAD(SUM(total_amount)) OVER (ORDER BY DATE_FORMAT(created_at, '%Y-%m')) as next_month_sales
FROM orders
WHERE status = 'completed'
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY month;
```

### 3. FIRST_VALUE() / LAST_VALUE() - First/Last in Window
```sql
-- Compare each employee's salary with department highest
SELECT 
    first_name,
    last_name,
    department_id,
    salary,
    FIRST_VALUE(salary) OVER (
        PARTITION BY department_id 
        ORDER BY salary DESC
    ) as dept_highest_salary,
    salary / FIRST_VALUE(salary) OVER (
        PARTITION BY department_id 
        ORDER BY salary DESC
    ) * 100 as salary_percentage
FROM employees;
```

## Frame Specifications

### ROWS vs RANGE
```sql
-- ROWS: Physical row count
SELECT 
    created_at,
    total_amount,
    AVG(total_amount) OVER (
        ORDER BY created_at 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) as avg_3rows
FROM orders;

-- RANGE: Logical value range
SELECT 
    created_at,
    total_amount,
    AVG(total_amount) OVER (
        ORDER BY DATE(created_at) 
        RANGE BETWEEN INTERVAL 7 DAY PRECEDING AND CURRENT ROW
    ) as avg_7days
FROM orders;
```

### Frame Options
```sql
-- Unbounded preceding (all previous rows)
SELECT 
    created_at,
    total_amount,
    SUM(total_amount) OVER (
        ORDER BY created_at 
        ROWS UNBOUNDED PRECEDING
    ) as cumulative_total
FROM orders;

-- Current row and following
SELECT 
    created_at,
    total_amount,
    AVG(total_amount) OVER (
        ORDER BY created_at 
        ROWS BETWEEN CURRENT ROW AND 2 FOLLOWING
    ) as avg_current_and_next_2
FROM orders;
```

## Advanced Window Function Patterns

### 1. Multiple Window Functions
```sql
-- Comprehensive employee analysis
SELECT 
    first_name,
    last_name,
    department_id,
    salary,
    ROW_NUMBER() OVER (ORDER BY salary DESC) as overall_rank,
    ROW_NUMBER() OVER (PARTITION BY department_id ORDER BY salary DESC) as dept_rank,
    AVG(salary) OVER (PARTITION BY department_id) as dept_avg_salary,
    salary - AVG(salary) OVER (PARTITION BY department_id) as salary_diff_from_dept_avg,
    LAG(salary) OVER (ORDER BY salary DESC) as next_higher_salary
FROM employees;
```

### 2. Window Functions with Aggregations
```sql
-- Monthly sales with multiple metrics
SELECT 
    DATE_FORMAT(created_at, '%Y-%m') as month,
    COUNT(*) as total_orders,
    SUM(total_amount) as total_revenue,
    AVG(total_amount) as avg_order_value,
    -- Running totals
    SUM(COUNT(*)) OVER (ORDER BY DATE_FORMAT(created_at, '%Y-%m')) as cumulative_orders,
    SUM(SUM(total_amount)) OVER (ORDER BY DATE_FORMAT(created_at, '%Y-%m')) as cumulative_revenue,
    -- Growth rates
    ROUND(((SUM(total_amount) - LAG(SUM(total_amount)) OVER (ORDER BY DATE_FORMAT(created_at, '%Y-%m'))) / 
           LAG(SUM(total_amount)) OVER (ORDER BY DATE_FORMAT(created_at, '%Y-%m'))) * 100, 2) as revenue_growth_pct
FROM orders
WHERE status = 'completed'
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY month;
```

### 3. Conditional Window Functions
```sql
-- Conditional running totals
SELECT 
    created_at,
    customer_id,
    total_amount,
    SUM(CASE WHEN total_amount > 100 THEN total_amount ELSE 0 END) OVER (
        PARTITION BY customer_id 
        ORDER BY created_at
    ) as high_value_running_total
FROM orders
ORDER BY customer_id, created_at;
```

## Real-World Examples

### E-commerce Analytics Dashboard
```sql
-- Comprehensive sales dashboard
WITH monthly_metrics AS (
    SELECT 
        DATE_FORMAT(created_at, '%Y-%m') as month,
        COUNT(*) as total_orders,
        SUM(total_amount) as total_revenue,
        COUNT(DISTINCT customer_id) as unique_customers,
        AVG(total_amount) as avg_order_value
    FROM orders
    WHERE status = 'completed'
    GROUP BY DATE_FORMAT(created_at, '%Y-%m')
)
SELECT 
    month,
    total_orders,
    total_revenue,
    unique_customers,
    avg_order_value,
    -- Running totals
    SUM(total_orders) OVER (ORDER BY month) as cumulative_orders,
    SUM(total_revenue) OVER (ORDER BY month) as cumulative_revenue,
    -- Growth metrics
    ROUND(((total_revenue - LAG(total_revenue) OVER (ORDER BY month)) / 
           LAG(total_revenue) OVER (ORDER BY month)) * 100, 2) as revenue_growth_pct,
    -- Rankings
    RANK() OVER (ORDER BY total_revenue DESC) as revenue_rank,
    -- Moving averages
    AVG(total_revenue) OVER (
        ORDER BY month 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) as moving_avg_3months
FROM monthly_metrics
ORDER BY month;
```

### Customer Lifetime Value Analysis
```sql
-- Customer CLV with window functions
WITH customer_metrics AS (
    SELECT 
        customer_id,
        COUNT(*) as total_orders,
        SUM(total_amount) as total_spent,
        MIN(created_at) as first_order,
        MAX(created_at) as last_order,
        AVG(total_amount) as avg_order_value
    FROM orders
    WHERE status = 'completed'
    GROUP BY customer_id
)
SELECT 
    c.first_name,
    c.last_name,
    cm.total_orders,
    cm.total_spent,
    cm.avg_order_value,
    DATEDIFF(cm.last_order, cm.first_order) as customer_lifespan_days,
    -- Customer segments based on spending
    NTILE(4) OVER (ORDER BY cm.total_spent DESC) as spending_quartile,
    -- Rank within spending quartile
    ROW_NUMBER() OVER (
        PARTITION BY NTILE(4) OVER (ORDER BY cm.total_spent DESC) 
        ORDER BY cm.total_spent DESC
    ) as rank_in_quartile,
    -- CLV calculation
    cm.total_spent * (cm.total_orders / GREATEST(DATEDIFF(cm.last_order, cm.first_order), 1)) as estimated_clv
FROM customers c
JOIN customer_metrics cm ON c.id = cm.customer_id
ORDER BY cm.total_spent DESC;
```

### Employee Performance Tracking
```sql
-- Employee performance with window functions
WITH employee_performance AS (
    SELECT 
        e.id,
        e.first_name,
        e.last_name,
        d.name as department,
        COUNT(o.id) as orders_processed,
        SUM(o.total_amount) as total_sales,
        AVG(o.total_amount) as avg_order_value,
        COUNT(DISTINCT DATE(o.created_at)) as active_days
    FROM employees e
    LEFT JOIN orders o ON e.id = o.employee_id AND o.status = 'completed'
    JOIN departments d ON e.department_id = d.id
    GROUP BY e.id
)
SELECT 
    first_name,
    last_name,
    department,
    orders_processed,
    total_sales,
    avg_order_value,
    active_days,
    -- Overall rankings
    RANK() OVER (ORDER BY total_sales DESC) as overall_sales_rank,
    RANK() OVER (ORDER BY orders_processed DESC) as overall_orders_rank,
    -- Department rankings
    ROW_NUMBER() OVER (PARTITION BY department ORDER BY total_sales DESC) as dept_sales_rank,
    -- Performance percentiles
    NTILE(10) OVER (ORDER BY total_sales DESC) as performance_decile,
    -- Performance vs department average
    total_sales - AVG(total_sales) OVER (PARTITION BY department) as sales_vs_dept_avg,
    -- Efficiency metric
    total_sales / NULLIF(active_days, 0) as sales_per_active_day
FROM employee_performance
ORDER BY total_sales DESC;
```

## Performance Optimization

### Indexes for Window Functions
```sql
-- Create indexes for window function performance
CREATE INDEX idx_orders_created_status ON orders(created_at, status);
CREATE INDEX idx_orders_customer_created ON orders(customer_id, created_at);
CREATE INDEX idx_employees_department_salary ON employees(department_id, salary);
CREATE INDEX idx_employees_salary ON employees(salary);
```

### Optimization Tips
1. **Index columns used in PARTITION BY and ORDER BY**
2. **Use ROWS instead of RANGE** when possible for better performance
3. **Limit window frame size** for large datasets
4. **Consider materialized views** for complex window function queries
5. **Use CTEs to break down complex window function logic**

## Common Pitfalls

### 1. Missing ORDER BY in Window
```sql
-- ❌ Unpredictable results without ORDER BY
SELECT 
    first_name,
    salary,
    ROW_NUMBER() OVER (PARTITION BY department_id) as rank
FROM employees;

-- ✅ Predictable results with ORDER BY
SELECT 
    first_name,
    salary,
    ROW_NUMBER() OVER (PARTITION BY department_id ORDER BY salary DESC) as rank
FROM employees;
```

### 2. Confusing RANK() vs ROW_NUMBER()
```sql
-- RANK() gives same rank to ties, creates gaps
SELECT salary, RANK() OVER (ORDER BY salary DESC) as rank FROM employees;

-- ROW_NUMBER() gives unique numbers, no gaps
SELECT salary, ROW_NUMBER() OVER (ORDER BY salary DESC) as row_num FROM employees;
```

### 3. Frame Specification Issues
```sql
-- Be careful with RANGE vs ROWS
-- RANGE considers duplicate values as the same row
SELECT 
    salary,
    AVG(salary) OVER (ORDER BY salary RANGE BETWEEN 1000 PRECEDING AND CURRENT ROW) as avg_range,
    AVG(salary) OVER (ORDER BY salary ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) as avg_rows
FROM employees;
```

## Best Practices

1. **Always use ORDER BY** in window functions for predictable results
2. **Use meaningful aliases** for window function results
3. **Test window functions with small datasets** first
4. **Consider performance implications** of complex window functions
5. **Use CTEs to break down complex window function logic**
6. **Document complex window function logic** with comments
7. **Validate results** with manual calculations

## Practice Exercises

### Exercise 1: Sales Analytics
Write window function queries to find:
1. Running total of daily sales
2. Top 3 products by sales each month
3. Sales growth percentage month-over-month
4. Moving average of order values

### Exercise 2: Customer Analysis
Write window function queries to find:
1. Customer spending rankings
2. Customer lifetime value trends
3. Purchase frequency analysis
4. Customer retention patterns

### Exercise 3: Employee Performance
Write window function queries to find:
1. Employee performance rankings within departments
2. Salary percentile rankings
3. Performance trends over time
4. Manager effectiveness comparisons

## Next Steps

In the next lesson, we'll explore **Advanced Data Types and Functions** to handle complex data transformations, JSON operations, and date/time manipulations.
