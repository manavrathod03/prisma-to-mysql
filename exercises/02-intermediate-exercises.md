# Level 2: Intermediate MySQL Exercises

## Overview
Practice exercises for Level 2 concepts: Aggregations & Grouping, Subqueries & CTEs, and Window Functions. Each exercise includes both Prisma and MySQL solutions for comparison.

## Exercise Set 1: Aggregations & Grouping

### Exercise 1.1: Sales Analytics Dashboard
**Task**: Create a comprehensive sales analytics dashboard with multiple aggregations.

**Prisma Approach**:
```typescript
// Multiple queries needed for complex aggregations
const monthlySales = await prisma.order.groupBy({
  by: ['createdAt'],
  where: { status: 'completed' },
  _sum: { totalAmount: true },
  _count: { id: true }
})

const customerSegments = await prisma.order.groupBy({
  by: ['customerId'],
  where: { status: 'completed' },
  _sum: { totalAmount: true },
  _count: { id: true }
})
// Process in application code for segmentation
```

**MySQL Solution**:
```sql
-- Comprehensive sales dashboard with customer segmentation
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
),
customer_segments AS (
    SELECT 
        customer_id,
        SUM(total_amount) as total_spent,
        COUNT(*) as order_count,
        CASE 
            WHEN SUM(total_amount) >= 1000 THEN 'High Value'
            WHEN SUM(total_amount) >= 500 THEN 'Medium Value'
            ELSE 'Low Value'
        END as segment
    FROM orders
    WHERE status = 'completed'
    GROUP BY customer_id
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
    'Customer Segments' as report_type,
    segment as period,
    COUNT(*) as total_orders,
    SUM(total_spent) as total_revenue,
    COUNT(*) as unique_customers,
    AVG(total_spent) as avg_order_value
FROM customer_segments
GROUP BY segment
ORDER BY report_type, period;
```

### Exercise 1.2: Product Performance Analysis
**Task**: Analyze product performance with multiple aggregation levels.

**MySQL Solution**:
```sql
-- Product performance with category and overall rankings
SELECT 
    p.name as product_name,
    c.name as category,
    COUNT(oi.id) as times_ordered,
    SUM(oi.quantity) as total_quantity_sold,
    SUM(oi.quantity * oi.unit_price) as total_revenue,
    AVG(oi.unit_price) as avg_selling_price,
    -- Category ranking
    RANK() OVER (PARTITION BY c.id ORDER BY SUM(oi.quantity * oi.unit_price) DESC) as category_rank,
    -- Overall ranking
    RANK() OVER (ORDER BY SUM(oi.quantity * oi.unit_price) DESC) as overall_rank,
    -- Performance score
    ROUND(
        (COUNT(oi.id) * 0.3) + 
        (SUM(oi.quantity) * 0.3) + 
        (SUM(oi.quantity * oi.unit_price) * 0.4), 
        2
    ) as performance_score
FROM products p
JOIN categories c ON p.category_id = c.id
LEFT JOIN order_items oi ON p.id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.id AND o.status = 'completed'
GROUP BY p.id
ORDER BY performance_score DESC;
```

### Exercise 1.3: Employee Performance Comparison
**Task**: Compare employee performance across departments with conditional aggregations.

**MySQL Solution**:
```sql
-- Employee performance with conditional aggregations
SELECT 
    d.name as department,
    COUNT(e.id) as total_employees,
    AVG(e.salary) as avg_salary,
    -- Conditional aggregations
    SUM(CASE WHEN e.salary > 50000 THEN 1 ELSE 0 END) as high_earners,
    SUM(CASE WHEN e.salary BETWEEN 30000 AND 50000 THEN 1 ELSE 0 END) as mid_earners,
    SUM(CASE WHEN e.salary < 30000 THEN 1 ELSE 0 END) as low_earners,
    -- Performance metrics
    SUM(CASE WHEN o.id IS NOT NULL THEN o.total_amount ELSE 0 END) as total_sales,
    AVG(CASE WHEN o.id IS NOT NULL THEN o.total_amount ELSE NULL END) as avg_order_value,
    -- Department efficiency
    SUM(CASE WHEN o.id IS NOT NULL THEN o.total_amount ELSE 0 END) / COUNT(e.id) as sales_per_employee
FROM departments d
LEFT JOIN employees e ON d.id = e.department_id
LEFT JOIN orders o ON e.id = o.employee_id AND o.status = 'completed'
GROUP BY d.id
ORDER BY sales_per_employee DESC;
```

## Exercise Set 2: Subqueries & CTEs

### Exercise 2.1: Customer Lifetime Value Analysis
**Task**: Calculate customer lifetime value using complex subqueries and CTEs.

**MySQL Solution**:
```sql
-- Customer lifetime value with complex calculations
WITH customer_metrics AS (
    SELECT 
        customer_id,
        COUNT(*) as total_orders,
        SUM(total_amount) as total_spent,
        MIN(created_at) as first_order,
        MAX(created_at) as last_order,
        AVG(total_amount) as avg_order_value,
        DATEDIFF(MAX(created_at), MIN(created_at)) as customer_lifespan_days
    FROM orders
    WHERE status = 'completed'
    GROUP BY customer_id
),
customer_segments AS (
    SELECT 
        *,
        -- RFM Scoring
        NTILE(5) OVER (ORDER BY total_spent DESC) as recency_score,
        NTILE(5) OVER (ORDER BY DATEDIFF(NOW(), last_order) ASC) as frequency_score,
        NTILE(5) OVER (ORDER BY total_orders DESC) as monetary_score,
        -- CLV calculation
        total_spent * (total_orders / GREATEST(customer_lifespan_days, 1)) * 365 as estimated_clv
    FROM customer_metrics
)
SELECT 
    c.first_name,
    c.last_name,
    c.email,
    cs.total_orders,
    cs.total_spent,
    cs.avg_order_value,
    cs.customer_lifespan_days,
    cs.estimated_clv,
    -- Customer segment
    CASE 
        WHEN cs.estimated_clv >= 1000 THEN 'VIP'
        WHEN cs.estimated_clv >= 500 THEN 'Loyal'
        WHEN cs.estimated_clv >= 100 THEN 'Active'
        ELSE 'Regular'
    END as customer_segment,
    -- RFM Score
    CONCAT(cs.recency_score, cs.frequency_score, cs.monetary_score) as rfm_score
FROM customers c
JOIN customer_segments cs ON c.id = cs.customer_id
ORDER BY cs.estimated_clv DESC;
```

### Exercise 2.2: Product Recommendation Engine
**Task**: Build a product recommendation system using subqueries and CTEs.

**MySQL Solution**:
```sql
-- Product recommendation engine
WITH customer_purchases AS (
    SELECT 
        o.customer_id,
        oi.product_id,
        COUNT(*) as purchase_count,
        SUM(oi.quantity) as total_quantity
    FROM orders o
    JOIN order_items oi ON o.id = oi.order_id
    WHERE o.status = 'completed'
    GROUP BY o.customer_id, oi.product_id
),
product_similarity AS (
    SELECT 
        p1.product_id as product_1,
        p2.product_id as product_2,
        COUNT(DISTINCT cp.customer_id) as common_customers,
        -- Similarity score
        COUNT(DISTINCT cp.customer_id) / 
        SQRT(
            (SELECT COUNT(DISTINCT customer_id) FROM customer_purchases WHERE product_id = p1.product_id) *
            (SELECT COUNT(DISTINCT customer_id) FROM customer_purchases WHERE product_id = p2.product_id)
        ) as similarity_score
    FROM customer_purchases p1
    JOIN customer_purchases p2 ON p1.customer_id = p2.customer_id AND p1.product_id < p2.product_id
    JOIN customer_purchases cp ON cp.product_id = p1.product_id
    GROUP BY p1.product_id, p2.product_id
    HAVING common_customers >= 3
),
customer_recommendations AS (
    SELECT 
        cp.customer_id,
        ps.product_2 as recommended_product,
        ps.similarity_score,
        ROW_NUMBER() OVER (PARTITION BY cp.customer_id ORDER BY ps.similarity_score DESC) as recommendation_rank
    FROM customer_purchases cp
    JOIN product_similarity ps ON cp.product_id = ps.product_1
    WHERE NOT EXISTS (
        SELECT 1 FROM customer_purchases cp2 
        WHERE cp2.customer_id = cp.customer_id AND cp2.product_id = ps.product_2
    )
)
SELECT 
    c.first_name,
    c.last_name,
    p.name as recommended_product,
    p.price,
    cr.similarity_score,
    cr.recommendation_rank
FROM customer_recommendations cr
JOIN customers c ON cr.customer_id = c.id
JOIN products p ON cr.recommended_product = p.id
WHERE cr.recommendation_rank <= 5
ORDER BY c.id, cr.recommendation_rank;
```

### Exercise 2.3: Employee Hierarchy Analysis
**Task**: Analyze employee hierarchy and team performance using recursive CTEs.

**MySQL Solution**:
```sql
-- Employee hierarchy with performance analysis
WITH RECURSIVE employee_hierarchy AS (
    -- Base case: top-level managers
    SELECT 
        id,
        first_name,
        last_name,
        manager_id,
        department_id,
        0 as level,
        CAST(CONCAT(first_name, ' ', last_name) AS CHAR(1000)) as hierarchy_path,
        salary
    FROM employees
    WHERE manager_id IS NULL
    
    UNION ALL
    
    -- Recursive case: subordinates
    SELECT 
        e.id,
        e.first_name,
        e.last_name,
        e.manager_id,
        e.department_id,
        eh.level + 1,
        CONCAT(eh.hierarchy_path, ' -> ', e.first_name, ' ', e.last_name) as hierarchy_path,
        e.salary
    FROM employees e
    JOIN employee_hierarchy eh ON e.manager_id = eh.id
),
team_performance AS (
    SELECT 
        eh.id,
        eh.first_name,
        eh.last_name,
        eh.level,
        eh.hierarchy_path,
        eh.salary,
        d.name as department,
        -- Team size (subordinates)
        (SELECT COUNT(*) FROM employees WHERE manager_id = eh.id) as team_size,
        -- Team total salary
        (SELECT COALESCE(SUM(salary), 0) FROM employees WHERE manager_id = eh.id) as team_salary,
        -- Team performance
        (SELECT COALESCE(SUM(o.total_amount), 0) 
         FROM employees e2 
         LEFT JOIN orders o ON e2.id = o.employee_id AND o.status = 'completed'
         WHERE e2.manager_id = eh.id) as team_sales
    FROM employee_hierarchy eh
    JOIN departments d ON eh.department_id = d.id
)
SELECT 
    first_name,
    last_name,
    level,
    department,
    team_size,
    salary,
    team_salary,
    team_sales,
    -- Manager effectiveness
    CASE 
        WHEN team_size > 0 THEN team_sales / team_size
        ELSE 0
    END as sales_per_team_member,
    -- Salary efficiency
    CASE 
        WHEN team_salary > 0 THEN team_sales / team_salary
        ELSE 0
    END as sales_per_salary_dollar,
    hierarchy_path
FROM team_performance
ORDER BY level, team_sales DESC;
```

## Exercise Set 3: Window Functions

### Exercise 3.1: Time Series Analysis
**Task**: Perform comprehensive time series analysis with multiple window functions.

**MySQL Solution**:
```sql
-- Time series analysis with multiple window functions
WITH daily_sales AS (
    SELECT 
        DATE(created_at) as sale_date,
        COUNT(*) as daily_orders,
        SUM(total_amount) as daily_revenue,
        COUNT(DISTINCT customer_id) as daily_customers,
        AVG(total_amount) as daily_avg_order
    FROM orders
    WHERE status = 'completed'
    GROUP BY DATE(created_at)
),
sales_analysis AS (
    SELECT 
        sale_date,
        daily_orders,
        daily_revenue,
        daily_customers,
        daily_avg_order,
        -- Running totals
        SUM(daily_orders) OVER (ORDER BY sale_date) as cumulative_orders,
        SUM(daily_revenue) OVER (ORDER BY sale_date) as cumulative_revenue,
        -- Moving averages
        AVG(daily_revenue) OVER (
            ORDER BY sale_date 
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ) as moving_avg_7days,
        AVG(daily_revenue) OVER (
            ORDER BY sale_date 
            ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
        ) as moving_avg_30days,
        -- Growth rates
        ROUND(((daily_revenue - LAG(daily_revenue) OVER (ORDER BY sale_date)) / 
               LAG(daily_revenue) OVER (ORDER BY sale_date)) * 100, 2) as daily_growth_pct,
        -- Rankings
        RANK() OVER (ORDER BY daily_revenue DESC) as revenue_rank,
        RANK() OVER (PARTITION BY YEAR(sale_date), MONTH(sale_date) ORDER BY daily_revenue DESC) as monthly_rank
    FROM daily_sales
)
SELECT 
    sale_date,
    daily_orders,
    daily_revenue,
    daily_customers,
    daily_avg_order,
    cumulative_orders,
    cumulative_revenue,
    moving_avg_7days,
    moving_avg_30days,
    daily_growth_pct,
    revenue_rank,
    monthly_rank,
    -- Performance indicators
    CASE 
        WHEN daily_revenue > moving_avg_7days THEN 'Above Average'
        ELSE 'Below Average'
    END as performance_vs_7day_avg,
    CASE 
        WHEN daily_revenue > moving_avg_30days THEN 'Above Average'
        ELSE 'Below Average'
    END as performance_vs_30day_avg
FROM sales_analysis
ORDER BY sale_date DESC;
```

### Exercise 3.2: Customer Cohort Analysis
**Task**: Perform customer cohort analysis with retention rates and lifetime value.

**MySQL Solution**:
```sql
-- Customer cohort analysis
WITH customer_cohorts AS (
    SELECT 
        customer_id,
        MIN(DATE(created_at)) as cohort_date,
        DATE_FORMAT(MIN(created_at), '%Y-%m') as cohort_month
    FROM orders
    WHERE status = 'completed'
    GROUP BY customer_id
),
customer_orders AS (
    SELECT 
        o.customer_id,
        cc.cohort_month,
        DATE_FORMAT(o.created_at, '%Y-%m') as order_month,
        DATEDIFF(o.created_at, cc.cohort_date) as days_since_cohort,
        FLOOR(DATEDIFF(o.created_at, cc.cohort_date) / 30) as months_since_cohort,
        o.total_amount
    FROM orders o
    JOIN customer_cohorts cc ON o.customer_id = cc.customer_id
    WHERE o.status = 'completed'
),
cohort_retention AS (
    SELECT 
        cohort_month,
        months_since_cohort,
        COUNT(DISTINCT customer_id) as active_customers,
        COUNT(DISTINCT CASE WHEN months_since_cohort = 0 THEN customer_id END) as cohort_size,
        SUM(total_amount) as total_revenue,
        AVG(total_amount) as avg_order_value
    FROM customer_orders
    GROUP BY cohort_month, months_since_cohort
),
retention_rates AS (
    SELECT 
        cohort_month,
        months_since_cohort,
        active_customers,
        cohort_size,
        total_revenue,
        avg_order_value,
        -- Retention rate
        ROUND((active_customers / FIRST_VALUE(cohort_size) OVER (
            PARTITION BY cohort_month ORDER BY months_since_cohort
        )) * 100, 2) as retention_rate,
        -- Cumulative revenue
        SUM(total_revenue) OVER (
            PARTITION BY cohort_month ORDER BY months_since_cohort
        ) as cumulative_revenue,
        -- Average customer lifetime value
        SUM(total_revenue) OVER (
            PARTITION BY cohort_month ORDER BY months_since_cohort
        ) / FIRST_VALUE(cohort_size) OVER (
            PARTITION BY cohort_month ORDER BY months_since_cohort
        ) as avg_clv
    FROM cohort_retention
)
SELECT 
    cohort_month,
    months_since_cohort,
    active_customers,
    cohort_size,
    retention_rate,
    total_revenue,
    avg_order_value,
    cumulative_revenue,
    avg_clv,
    -- Performance indicators
    CASE 
        WHEN retention_rate >= 50 THEN 'High Retention'
        WHEN retention_rate >= 25 THEN 'Medium Retention'
        ELSE 'Low Retention'
    END as retention_category
FROM retention_rates
ORDER BY cohort_month DESC, months_since_cohort;
```

### Exercise 3.3: Product Performance Tracking
**Task**: Track product performance over time with rankings and trends.

**MySQL Solution**:
```sql
-- Product performance tracking with window functions
WITH monthly_product_sales AS (
    SELECT 
        p.id as product_id,
        p.name as product_name,
        c.name as category,
        DATE_FORMAT(o.created_at, '%Y-%m') as month,
        COUNT(oi.id) as orders_count,
        SUM(oi.quantity) as units_sold,
        SUM(oi.quantity * oi.unit_price) as revenue,
        AVG(oi.unit_price) as avg_selling_price
    FROM products p
    JOIN categories c ON p.category_id = c.id
    LEFT JOIN order_items oi ON p.id = oi.product_id
    LEFT JOIN orders o ON oi.order_id = o.id AND o.status = 'completed'
    GROUP BY p.id, DATE_FORMAT(o.created_at, '%Y-%m')
),
product_performance AS (
    SELECT 
        product_id,
        product_name,
        category,
        month,
        orders_count,
        units_sold,
        revenue,
        avg_selling_price,
        -- Rankings
        RANK() OVER (PARTITION BY month ORDER BY revenue DESC) as monthly_revenue_rank,
        RANK() OVER (PARTITION BY category, month ORDER BY revenue DESC) as category_revenue_rank,
        RANK() OVER (PARTITION BY product_id ORDER BY month) as month_rank,
        -- Running totals
        SUM(revenue) OVER (PARTITION BY product_id ORDER BY month) as cumulative_revenue,
        SUM(units_sold) OVER (PARTITION BY product_id ORDER BY month) as cumulative_units,
        -- Growth rates
        ROUND(((revenue - LAG(revenue) OVER (PARTITION BY product_id ORDER BY month)) / 
               LAG(revenue) OVER (PARTITION BY product_id ORDER BY month)) * 100, 2) as revenue_growth_pct,
        -- Moving averages
        AVG(revenue) OVER (
            PARTITION BY product_id 
            ORDER BY month 
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) as moving_avg_3months,
        -- Performance trends
        CASE 
            WHEN revenue > LAG(revenue) OVER (PARTITION BY product_id ORDER BY month) THEN 'Growing'
            WHEN revenue < LAG(revenue) OVER (PARTITION BY product_id ORDER BY month) THEN 'Declining'
            ELSE 'Stable'
        END as trend
    FROM monthly_product_sales
)
SELECT 
    product_name,
    category,
    month,
    orders_count,
    units_sold,
    revenue,
    avg_selling_price,
    monthly_revenue_rank,
    category_revenue_rank,
    cumulative_revenue,
    cumulative_units,
    revenue_growth_pct,
    moving_avg_3months,
    trend,
    -- Performance indicators
    CASE 
        WHEN monthly_revenue_rank <= 10 THEN 'Top Performer'
        WHEN monthly_revenue_rank <= 50 THEN 'Good Performer'
        ELSE 'Average Performer'
    END as performance_category
FROM product_performance
ORDER BY month DESC, monthly_revenue_rank;
```

## Challenge Exercises

### Challenge 1: E-commerce Analytics Platform
**Task**: Build a comprehensive e-commerce analytics platform combining all Level 2 concepts.

**Requirements**:
1. Customer segmentation with RFM analysis
2. Product performance tracking with seasonal analysis
3. Sales forecasting using moving averages
4. Inventory optimization recommendations
5. Marketing campaign effectiveness analysis

### Challenge 2: Employee Performance Management System
**Task**: Create a complete employee performance management system.

**Requirements**:
1. Hierarchical team performance analysis
2. Individual performance tracking with benchmarks
3. Promotion candidate identification
4. Salary optimization recommendations
5. Training needs analysis

### Challenge 3: Financial Analytics Dashboard
**Task**: Develop a financial analytics dashboard for business intelligence.

**Requirements**:
1. Revenue trend analysis with seasonality
2. Customer lifetime value forecasting
3. Profit margin analysis by product/category
4. Cash flow projections
5. Risk assessment and alerts

## Solutions and Explanations

Each exercise demonstrates:
- **Prisma limitations** in complex analytics
- **MySQL advantages** for data analysis
- **Performance considerations** for large datasets
- **Best practices** for query optimization
- **Real-world applications** of each concept

## Next Steps

After completing these exercises, you should be able to:
1. Build complex analytical queries from scratch
2. Optimize queries for performance
3. Design efficient database schemas for analytics
4. Create comprehensive reporting systems
5. Apply these concepts to real-world business problems

Move on to **Level 3: Advanced MySQL** to learn about advanced data types, stored procedures, and database design patterns.
