# Level 3: Advanced MySQL - Advanced Data Types & Functions

## Overview
Master MySQL's advanced data types and functions to handle complex data transformations, JSON operations, date/time manipulations, and string processing for sophisticated applications.

## Prisma vs MySQL: Advanced Data Handling

### Prisma Data Handling
```typescript
// Prisma handles JSON and complex types through Prisma Client
const user = await prisma.user.findFirst({
  where: { id: 1 },
  select: {
    id: true,
    profile: {
      select: {
        metadata: true // JSON field
      }
    }
  }
})
// Process JSON in application code
const metadata = user.profile.metadata as any
```

### MySQL Advanced Functions
```sql
-- MySQL handles JSON and complex types natively
SELECT 
    id,
    JSON_EXTRACT(profile_metadata, '$.preferences.theme') as theme,
    JSON_UNQUOTE(JSON_EXTRACT(profile_metadata, '$.settings.notifications')) as notifications
FROM users
WHERE JSON_CONTAINS(profile_metadata, '"dark"', '$.preferences.theme');
```

## JSON Data Type & Functions

### JSON Column Operations

#### 1. Creating JSON Data
```sql
-- Insert JSON data
INSERT INTO users (name, profile_metadata) VALUES 
('John Doe', JSON_OBJECT(
    'preferences', JSON_OBJECT(
        'theme', 'dark',
        'language', 'en'
    ),
    'settings', JSON_OBJECT(
        'notifications', true,
        'email_frequency', 'daily'
    ),
    'tags', JSON_ARRAY('premium', 'verified')
));

-- Update JSON data
UPDATE users 
SET profile_metadata = JSON_SET(
    profile_metadata,
    '$.preferences.theme', 'light',
    '$.last_updated', NOW()
)
WHERE id = 1;
```

#### 2. Extracting JSON Values
```sql
-- Extract single value
SELECT 
    name,
    JSON_EXTRACT(profile_metadata, '$.preferences.theme') as theme,
    JSON_UNQUOTE(JSON_EXTRACT(profile_metadata, '$.preferences.theme')) as theme_string
FROM users;

-- Extract multiple values
SELECT 
    name,
    JSON_EXTRACT(profile_metadata, '$.preferences.theme') as theme,
    JSON_EXTRACT(profile_metadata, '$.settings.notifications') as notifications,
    JSON_EXTRACT(profile_metadata, '$.tags[0]') as first_tag
FROM users;
```

#### 3. JSON Path Expressions
```sql
-- Using JSON path with column operator
SELECT 
    name,
    profile_metadata->'$.preferences.theme' as theme,
    profile_metadata->'$.settings.notifications' as notifications,
    profile_metadata->'$.tags[0]' as first_tag
FROM users;

-- Extract as string (removes quotes)
SELECT 
    name,
    profile_metadata->>'$.preferences.theme' as theme,
    profile_metadata->>'$.settings.email_frequency' as email_freq
FROM users;
```

#### 4. JSON Search & Filtering
```sql
-- Search for JSON containing specific values
SELECT * FROM users 
WHERE JSON_CONTAINS(profile_metadata, '"dark"', '$.preferences.theme');

-- Search for JSON containing any value in array
SELECT * FROM users 
WHERE JSON_CONTAINS(profile_metadata, '"premium"', '$.tags');

-- Search for JSON containing specific object
SELECT * FROM users 
WHERE JSON_CONTAINS(profile_metadata, 
    JSON_OBJECT('theme', 'dark'), 
    '$.preferences'
);

-- Search with JSON_SEARCH
SELECT * FROM users 
WHERE JSON_SEARCH(profile_metadata, 'one', 'dark') IS NOT NULL;
```

#### 5. JSON Aggregation
```sql
-- Aggregate JSON arrays
SELECT 
    department_id,
    JSON_ARRAYAGG(
        JSON_OBJECT(
            'id', id,
            'name', CONCAT(first_name, ' ', last_name),
            'salary', salary
        )
    ) as employees_json
FROM employees
GROUP BY department_id;

-- Merge JSON objects
SELECT 
    id,
    JSON_MERGE(
        JSON_OBJECT('id', id, 'name', name),
        profile_metadata
    ) as complete_profile
FROM users;
```

### Advanced JSON Operations

#### 1. JSON Schema Validation
```sql
-- Validate JSON structure
SELECT 
    id,
    JSON_VALID(profile_metadata) as is_valid,
    JSON_TYPE(JSON_EXTRACT(profile_metadata, '$.preferences.theme')) as theme_type
FROM users;

-- Check if JSON path exists
SELECT 
    id,
    JSON_EXTRACT(profile_metadata, '$.preferences.theme') IS NOT NULL as has_theme,
    JSON_EXTRACT(profile_metadata, '$.preferences.language') IS NOT NULL as has_language
FROM users;
```

#### 2. JSON Transformation
```sql
-- Transform JSON structure
SELECT 
    id,
    JSON_OBJECT(
        'user_info', JSON_OBJECT(
            'id', id,
            'name', name
        ),
        'preferences', JSON_EXTRACT(profile_metadata, '$.preferences'),
        'settings', JSON_EXTRACT(profile_metadata, '$.settings')
    ) as transformed_profile
FROM users;

-- Flatten JSON to columns
SELECT 
    id,
    name,
    JSON_UNQUOTE(JSON_EXTRACT(profile_metadata, '$.preferences.theme')) as theme,
    JSON_UNQUOTE(JSON_EXTRACT(profile_metadata, '$.preferences.language')) as language,
    JSON_EXTRACT(profile_metadata, '$.settings.notifications') as notifications
FROM users;
```

## Advanced String Functions

### 1. String Manipulation
```sql
-- Complex string operations
SELECT 
    first_name,
    last_name,
    -- Concatenation with formatting
    CONCAT(UPPER(LEFT(first_name, 1)), LOWER(SUBSTRING(first_name, 2)), ' ', 
           UPPER(LEFT(last_name, 1)), LOWER(SUBSTRING(last_name, 2))) as formatted_name,
    -- Extract initials
    CONCAT(LEFT(first_name, 1), LEFT(last_name, 1)) as initials,
    -- Generate username
    LOWER(CONCAT(LEFT(first_name, 1), last_name, FLOOR(RAND() * 100))) as suggested_username
FROM employees;
```

### 2. Pattern Matching & Extraction
```sql
-- Extract domain from email
SELECT 
    email,
    SUBSTRING_INDEX(email, '@', -1) as domain,
    SUBSTRING_INDEX(email, '@', 1) as username
FROM users;

-- Extract phone number parts
SELECT 
    phone,
    SUBSTRING(phone, 1, 3) as area_code,
    SUBSTRING(phone, 5, 3) as prefix,
    SUBSTRING(phone, 9, 4) as line_number
FROM customers
WHERE phone REGEXP '^[0-9]{3}-[0-9]{3}-[0-9]{4}$';

-- Complex pattern matching
SELECT 
    name,
    CASE 
        WHEN name REGEXP '^[A-Z][a-z]+ [A-Z][a-z]+$' THEN 'Proper Case'
        WHEN name REGEXP '^[A-Z]+$' THEN 'All Caps'
        WHEN name REGEXP '^[a-z]+$' THEN 'All Lowercase'
        ELSE 'Mixed Case'
    END as name_format
FROM users;
```

### 3. String Aggregation
```sql
-- Group concatenation with custom separators
SELECT 
    department_id,
    GROUP_CONCAT(
        CONCAT(first_name, ' ', last_name) 
        ORDER BY salary DESC 
        SEPARATOR ' | '
    ) as employees_by_salary
FROM employees
GROUP BY department_id;

-- Conditional string aggregation
SELECT 
    category_id,
    GROUP_CONCAT(
        CASE 
            WHEN price > 100 THEN CONCAT(name, ' (Premium)')
            ELSE name
        END
        ORDER BY price DESC
        SEPARATOR ', '
    ) as products_with_labels
FROM products
GROUP BY category_id;
```

## Advanced Date/Time Functions

### 1. Complex Date Calculations
```sql
-- Business day calculations (excluding weekends)
SELECT 
    order_date,
    DATE_ADD(order_date, INTERVAL 5 DAY) as simple_add,
    -- Add 5 business days
    CASE 
        WHEN WEEKDAY(DATE_ADD(order_date, INTERVAL 5 DAY)) >= 5 THEN
            DATE_ADD(order_date, INTERVAL 7 DAY)
        ELSE DATE_ADD(order_date, INTERVAL 5 DAY)
    END as business_days_add
FROM orders;

-- Fiscal year calculations
SELECT 
    created_at,
    CASE 
        WHEN MONTH(created_at) >= 7 THEN YEAR(created_at) + 1
        ELSE YEAR(created_at)
    END as fiscal_year,
    CONCAT(
        'FY', 
        CASE 
            WHEN MONTH(created_at) >= 7 THEN YEAR(created_at) + 1
            ELSE YEAR(created_at)
        END
    ) as fiscal_year_label
FROM orders;
```

### 2. Time Series Analysis
```sql
-- Generate date series
WITH RECURSIVE date_series AS (
    SELECT DATE('2024-01-01') as date_value
    UNION ALL
    SELECT DATE_ADD(date_value, INTERVAL 1 DAY)
    FROM date_series
    WHERE date_value < '2024-12-31'
)
SELECT 
    date_value,
    DAYNAME(date_value) as day_name,
    WEEK(date_value) as week_number,
    QUARTER(date_value) as quarter
FROM date_series
WHERE WEEKDAY(date_value) < 5; -- Business days only
```

### 3. Date Range Analysis
```sql
-- Customer retention analysis
SELECT 
    customer_id,
    MIN(created_at) as first_order,
    MAX(created_at) as last_order,
    COUNT(*) as total_orders,
    DATEDIFF(MAX(created_at), MIN(created_at)) as customer_lifespan_days,
    -- Days between orders
    AVG(DATEDIFF(
        created_at, 
        LAG(created_at) OVER (PARTITION BY customer_id ORDER BY created_at)
    )) as avg_days_between_orders
FROM orders
GROUP BY customer_id
HAVING total_orders > 1;
```

## Advanced Mathematical Functions

### 1. Statistical Calculations
```sql
-- Calculate percentiles
SELECT 
    department_id,
    AVG(salary) as avg_salary,
    STDDEV(salary) as salary_stddev,
    VARIANCE(salary) as salary_variance,
    -- Custom percentile calculation
    (
        SELECT salary 
        FROM employees e2 
        WHERE e2.department_id = e1.department_id 
        ORDER BY salary 
        LIMIT 1 OFFSET FLOOR(COUNT(*) * 0.9)
    ) as salary_90th_percentile
FROM employees e1
GROUP BY department_id;
```

### 2. Financial Calculations
```sql
-- Compound interest calculation
SELECT 
    principal,
    rate,
    years,
    principal * POWER(1 + rate/100, years) as compound_amount,
    principal * POWER(1 + rate/100, years) - principal as interest_earned
FROM (
    SELECT 1000 as principal, 5 as rate, 10 as years
) financial_data;

-- Loan payment calculation
SELECT 
    loan_amount,
    annual_rate,
    loan_years,
    (loan_amount * (annual_rate/12/100) * POWER(1 + annual_rate/12/100, loan_years*12)) /
    (POWER(1 + annual_rate/12/100, loan_years*12) - 1) as monthly_payment
FROM (
    SELECT 100000 as loan_amount, 5 as annual_rate, 30 as loan_years
) loan_data;
```

## Advanced Conditional Logic

### 1. Complex CASE Statements
```sql
-- Multi-level categorization
SELECT 
    name,
    price,
    CASE 
        WHEN price >= 1000 THEN 'Premium'
        WHEN price >= 500 THEN 'High-End'
        WHEN price >= 100 THEN 'Mid-Range'
        WHEN price >= 50 THEN 'Budget'
        ELSE 'Economy'
    END as price_tier,
    CASE 
        WHEN price >= 1000 AND category_id = 1 THEN 'Premium Electronics'
        WHEN price >= 500 AND category_id = 2 THEN 'High-End Clothing'
        WHEN price >= 100 AND category_id = 3 THEN 'Mid-Range Books'
        ELSE 'Other'
    END as detailed_category
FROM products;
```

### 2. Dynamic SQL Generation
```sql
-- Build dynamic WHERE clause
SELECT 
    id,
    name,
    price,
    category_id
FROM products
WHERE 1=1
    AND (category_id = 1 OR category_id = 2)
    AND (price BETWEEN 100 AND 1000)
    AND (name LIKE '%phone%' OR name LIKE '%laptop%');
```

## Performance Optimization

### 1. Function Indexes
```sql
-- Create indexes on function results
CREATE INDEX idx_users_email_domain ON users(SUBSTRING_INDEX(email, '@', -1));
CREATE INDEX idx_orders_fiscal_year ON orders(
    CASE 
        WHEN MONTH(created_at) >= 7 THEN YEAR(created_at) + 1
        ELSE YEAR(created_at)
    END
);
```

### 2. Computed Columns
```sql
-- Add computed columns for frequently used calculations
ALTER TABLE users 
ADD COLUMN email_domain VARCHAR(255) 
GENERATED ALWAYS AS (SUBSTRING_INDEX(email, '@', -1)) STORED;

-- Create index on computed column
CREATE INDEX idx_users_email_domain_idx ON users(email_domain);
```

## Real-World Examples

### E-commerce Product Analytics
```sql
-- Advanced product analysis with JSON and complex functions
WITH product_analytics AS (
    SELECT 
        p.id,
        p.name,
        p.price,
        c.name as category,
        p.metadata,
        -- Extract JSON attributes
        JSON_UNQUOTE(JSON_EXTRACT(p.metadata, '$.brand')) as brand,
        JSON_EXTRACT(p.metadata, '$.rating') as rating,
        JSON_EXTRACT(p.metadata, '$.tags') as tags,
        -- Sales metrics
        COUNT(oi.id) as times_ordered,
        SUM(oi.quantity) as total_quantity_sold,
        SUM(oi.quantity * oi.unit_price) as total_revenue,
        AVG(oi.unit_price) as avg_selling_price
    FROM products p
    JOIN categories c ON p.category_id = c.id
    LEFT JOIN order_items oi ON p.id = oi.product_id
    LEFT JOIN orders o ON oi.order_id = o.id AND o.status = 'completed'
    GROUP BY p.id
)
SELECT 
    name,
    category,
    brand,
    price,
    rating,
    times_ordered,
    total_quantity_sold,
    total_revenue,
    -- Profit margin calculation
    ROUND(((avg_selling_price - price) / price) * 100, 2) as profit_margin_pct,
    -- Performance score
    ROUND(
        (rating * 0.3) + 
        (LOG10(times_ordered + 1) * 0.4) + 
        (LOG10(total_revenue + 1) * 0.3), 
        2
    ) as performance_score,
    -- Tags as readable string
    JSON_UNQUOTE(JSON_EXTRACT(tags, '$[*]')) as tag_list
FROM product_analytics
ORDER BY performance_score DESC;
```

### Customer Segmentation Engine
```sql
-- Advanced customer segmentation using multiple data types
WITH customer_metrics AS (
    SELECT 
        c.id,
        c.first_name,
        c.last_name,
        c.email,
        c.profile_metadata,
        -- Extract JSON preferences
        JSON_UNQUOTE(JSON_EXTRACT(c.profile_metadata, '$.preferences.category')) as preferred_category,
        JSON_EXTRACT(c.profile_metadata, '$.preferences.price_range') as price_range,
        -- Order metrics
        COUNT(o.id) as total_orders,
        SUM(o.total_amount) as total_spent,
        AVG(o.total_amount) as avg_order_value,
        MIN(o.created_at) as first_order,
        MAX(o.created_at) as last_order,
        DATEDIFF(MAX(o.created_at), MIN(o.created_at)) as customer_lifespan_days,
        -- Frequency metrics
        COUNT(DISTINCT DATE(o.created_at)) as unique_order_days,
        COUNT(o.id) / GREATEST(COUNT(DISTINCT DATE(o.created_at)), 1) as orders_per_day
    FROM customers c
    LEFT JOIN orders o ON c.id = o.customer_id AND o.status = 'completed'
    GROUP BY c.id
),
customer_segments AS (
    SELECT 
        *,
        -- RFM Scoring
        NTILE(5) OVER (ORDER BY total_spent DESC) as recency_score,
        NTILE(5) OVER (ORDER BY DATEDIFF(NOW(), last_order) ASC) as frequency_score,
        NTILE(5) OVER (ORDER BY total_orders DESC) as monetary_score,
        -- Custom segments
        CASE 
            WHEN total_spent >= 1000 AND DATEDIFF(NOW(), last_order) <= 30 THEN 'VIP'
            WHEN total_spent >= 500 AND DATEDIFF(NOW(), last_order) <= 90 THEN 'Loyal'
            WHEN total_spent >= 100 AND DATEDIFF(NOW(), last_order) <= 180 THEN 'Active'
            WHEN DATEDIFF(NOW(), last_order) > 365 THEN 'Inactive'
            ELSE 'Regular'
        END as customer_segment
    FROM customer_metrics
)
SELECT 
    first_name,
    last_name,
    email,
    preferred_category,
    price_range,
    total_orders,
    total_spent,
    avg_order_value,
    customer_lifespan_days,
    orders_per_day,
    customer_segment,
    -- RFM Score
    CONCAT(recency_score, frequency_score, monetary_score) as rfm_score,
    -- Personalized greeting
    CASE 
        WHEN JSON_CONTAINS(profile_metadata, '"dark"', '$.preferences.theme') THEN 'Dark Mode User'
        ELSE 'Light Mode User'
    END as theme_preference
FROM customer_segments
ORDER BY total_spent DESC;
```

## Best Practices

1. **Use JSON functions efficiently** - Index JSON paths when possible
2. **Avoid complex functions in WHERE clauses** - Use computed columns instead
3. **Cache frequently used calculations** - Use generated columns for performance
4. **Validate JSON data** - Use JSON_VALID() for data integrity
5. **Use appropriate data types** - Choose the right type for your data
6. **Document complex functions** - Add comments for maintainability
7. **Test performance impact** - Monitor query execution times

## Practice Exercises

### Exercise 1: JSON Data Analysis
Write queries to:
1. Extract and analyze user preferences from JSON metadata
2. Create dynamic product filters based on JSON attributes
3. Generate user recommendations using JSON tags
4. Build a flexible search system using JSON fields

### Exercise 2: Advanced String Processing
Write queries to:
1. Normalize and clean user input data
2. Generate unique identifiers from names
3. Extract structured data from unstructured text
4. Create search-friendly text transformations

### Exercise 3: Complex Date/Time Analysis
Write queries to:
1. Calculate business metrics excluding holidays
2. Generate time-based customer cohorts
3. Analyze seasonal patterns in sales data
4. Create dynamic date range reports

## Next Steps

In the next lesson, we'll explore **Stored Procedures, Functions, and Triggers** to create reusable database logic and automate complex operations.
