# E-commerce Analytics Dashboard

## 🎯 Project Overview

This example demonstrates how to build a comprehensive e-commerce analytics dashboard using advanced MySQL queries. It shows the transition from Prisma to raw SQL for complex analytical queries.

## 📊 Dashboard Features

### 1. Sales Analytics
- Revenue trends by month/quarter/year
- Top-performing products and categories
- Customer purchase patterns
- Seasonal analysis

### 2. Customer Insights
- Customer lifetime value (CLV)
- Customer segmentation
- Retention analysis
- Churn prediction

### 3. Inventory Management
- Stock level monitoring
- Reorder point analysis
- Product performance metrics
- Supplier analysis

### 4. Marketing Analytics
- Campaign performance
- Customer acquisition costs
- Conversion funnel analysis
- A/B testing results

## 🏗️ Architecture

```
ecommerce-analytics/
├── README.md
├── database/
│   ├── schema.sql
│   ├── sample-data.sql
│   └── views.sql
├── queries/
│   ├── sales-analytics.sql
│   ├── customer-insights.sql
│   ├── inventory-management.sql
│   └── marketing-analytics.sql
├── prisma/
│   ├── schema.prisma
│   └── queries.ts
└── api/
    ├── dashboard.ts
    ├── reports.ts
    └── exports.ts
```

## 📈 Key Analytics Queries

### 1. Revenue Analytics

**Monthly Revenue Trend:**
```sql
SELECT 
    DATE_FORMAT(order_date, '%Y-%m') as month,
    COUNT(DISTINCT o.id) as total_orders,
    SUM(o.total_amount) as total_revenue,
    AVG(o.total_amount) as average_order_value,
    COUNT(DISTINCT o.customer_id) as unique_customers
FROM orders o
WHERE o.status = 'delivered'
  AND o.order_date >= DATE_SUB(NOW(), INTERVAL 12 MONTH)
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY month DESC;
```

**Product Performance:**
```sql
SELECT 
    p.name as product_name,
    p.sku,
    c.name as category_name,
    COUNT(oi.id) as times_ordered,
    SUM(oi.quantity) as total_quantity_sold,
    SUM(oi.total_price) as total_revenue,
    AVG(oi.unit_price) as average_price,
    (SUM(oi.total_price) - SUM(oi.quantity * p.cost)) as gross_profit
FROM products p
INNER JOIN categories c ON p.category_id = c.id
LEFT JOIN order_items oi ON p.id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.id
WHERE o.status = 'delivered'
  AND o.order_date >= DATE_SUB(NOW(), INTERVAL 6 MONTH)
GROUP BY p.id, p.name, p.sku, c.name
ORDER BY total_revenue DESC
LIMIT 20;
```

### 2. Customer Analytics

**Customer Lifetime Value:**
```sql
WITH customer_metrics AS (
    SELECT 
        c.id,
        c.first_name,
        c.last_name,
        c.email,
        COUNT(DISTINCT o.id) as total_orders,
        SUM(o.total_amount) as total_spent,
        AVG(o.total_amount) as average_order_value,
        MIN(o.order_date) as first_order_date,
        MAX(o.order_date) as last_order_date,
        DATEDIFF(MAX(o.order_date), MIN(o.order_date)) as customer_lifespan_days
    FROM customers c
    LEFT JOIN orders o ON c.id = o.customer_id
    WHERE o.status = 'delivered'
    GROUP BY c.id, c.first_name, c.last_name, c.email
)
SELECT 
    *,
    CASE 
        WHEN total_spent >= 1000 THEN 'High Value'
        WHEN total_spent >= 500 THEN 'Medium Value'
        ELSE 'Low Value'
    END as customer_segment,
    CASE 
        WHEN customer_lifespan_days >= 365 THEN 'Long-term'
        WHEN customer_lifespan_days >= 90 THEN 'Medium-term'
        ELSE 'Short-term'
    END as customer_type
FROM customer_metrics
ORDER BY total_spent DESC;
```

**Customer Retention Analysis:**
```sql
WITH customer_order_months AS (
    SELECT 
        customer_id,
        DATE_FORMAT(order_date, '%Y-%m') as order_month,
        COUNT(*) as orders_in_month
    FROM orders
    WHERE status = 'delivered'
    GROUP BY customer_id, DATE_FORMAT(order_date, '%Y-%m')
),
monthly_cohorts AS (
    SELECT 
        customer_id,
        MIN(order_month) as cohort_month
    FROM customer_order_months
    GROUP BY customer_id
),
retention_data AS (
    SELECT 
        mc.cohort_month,
        com.order_month,
        COUNT(DISTINCT mc.customer_id) as cohort_size,
        COUNT(DISTINCT com.customer_id) as retained_customers
    FROM monthly_cohorts mc
    LEFT JOIN customer_order_months com ON mc.customer_id = com.customer_id
    GROUP BY mc.cohort_month, com.order_month
)
SELECT 
    cohort_month,
    order_month,
    cohort_size,
    retained_customers,
    ROUND((retained_customers / cohort_size) * 100, 2) as retention_rate
FROM retention_data
WHERE order_month >= cohort_month
ORDER BY cohort_month, order_month;
```

### 3. Inventory Analytics

**Stock Level Analysis:**
```sql
SELECT 
    p.name as product_name,
    p.sku,
    c.name as category_name,
    p.stock_quantity as current_stock,
    p.price as unit_price,
    (p.stock_quantity * p.price) as stock_value,
    CASE 
        WHEN p.stock_quantity = 0 THEN 'Out of Stock'
        WHEN p.stock_quantity < 10 THEN 'Low Stock'
        WHEN p.stock_quantity < 50 THEN 'Medium Stock'
        ELSE 'Well Stocked'
    END as stock_status,
    COALESCE(
        (SELECT SUM(oi.quantity) 
         FROM order_items oi 
         INNER JOIN orders o ON oi.order_id = o.id 
         WHERE oi.product_id = p.id 
           AND o.order_date >= DATE_SUB(NOW(), INTERVAL 30 DAY)
        ), 0
    ) as monthly_demand,
    CASE 
        WHEN p.stock_quantity = 0 THEN 'Immediate'
        WHEN p.stock_quantity < 10 THEN 'Urgent'
        WHEN p.stock_quantity < 50 THEN 'Soon'
        ELSE 'No Action'
    END as reorder_priority
FROM products p
INNER JOIN categories c ON p.category_id = c.id
WHERE p.is_active = true
ORDER BY reorder_priority, stock_value DESC;
```

**Product Performance by Category:**
```sql
SELECT 
    c.name as category_name,
    COUNT(p.id) as total_products,
    AVG(p.price) as average_price,
    SUM(p.stock_quantity) as total_stock,
    SUM(p.stock_quantity * p.price) as total_stock_value,
    COUNT(CASE WHEN p.stock_quantity = 0 THEN 1 END) as out_of_stock_count,
    COUNT(CASE WHEN p.stock_quantity < 10 THEN 1 END) as low_stock_count,
    ROUND(
        (COUNT(CASE WHEN p.stock_quantity = 0 THEN 1 END) / COUNT(p.id)) * 100, 2
    ) as out_of_stock_percentage
FROM categories c
LEFT JOIN products p ON c.id = p.category_id
WHERE p.is_active = true
GROUP BY c.id, c.name
ORDER BY total_stock_value DESC;
```

### 4. Marketing Analytics

**Customer Acquisition by Source:**
```sql
-- Assuming we have a marketing_sources table
SELECT 
    ms.source_name,
    COUNT(DISTINCT c.id) as customers_acquired,
    COUNT(DISTINCT o.id) as total_orders,
    SUM(o.total_amount) as total_revenue,
    AVG(o.total_amount) as average_order_value,
    COUNT(DISTINCT o.customer_id) / COUNT(DISTINCT c.id) as conversion_rate
FROM marketing_sources ms
LEFT JOIN customers c ON ms.customer_id = c.id
LEFT JOIN orders o ON c.id = o.customer_id
WHERE o.status = 'delivered'
GROUP BY ms.source_name
ORDER BY total_revenue DESC;
```

**Seasonal Analysis:**
```sql
SELECT 
    MONTH(o.order_date) as month,
    MONTHNAME(o.order_date) as month_name,
    COUNT(DISTINCT o.id) as total_orders,
    SUM(o.total_amount) as total_revenue,
    AVG(o.total_amount) as average_order_value,
    COUNT(DISTINCT o.customer_id) as unique_customers,
    COUNT(DISTINCT oi.product_id) as unique_products_sold
FROM orders o
LEFT JOIN order_items oi ON o.id = oi.order_id
WHERE o.status = 'delivered'
  AND o.order_date >= DATE_SUB(NOW(), INTERVAL 2 YEAR)
GROUP BY MONTH(o.order_date), MONTHNAME(o.order_date)
ORDER BY month;
```

## 🔧 Performance Optimization

### 1. Create Analytical Views

```sql
-- Create a view for daily sales summary
CREATE VIEW daily_sales_summary AS
SELECT 
    DATE(o.order_date) as sale_date,
    COUNT(DISTINCT o.id) as total_orders,
    SUM(o.total_amount) as total_revenue,
    COUNT(DISTINCT o.customer_id) as unique_customers,
    AVG(o.total_amount) as average_order_value
FROM orders o
WHERE o.status = 'delivered'
GROUP BY DATE(o.order_date);

-- Create a view for product performance
CREATE VIEW product_performance AS
SELECT 
    p.id,
    p.name,
    p.sku,
    c.name as category_name,
    COUNT(oi.id) as times_ordered,
    SUM(oi.quantity) as total_quantity_sold,
    SUM(oi.total_price) as total_revenue,
    AVG(oi.unit_price) as average_price
FROM products p
INNER JOIN categories c ON p.category_id = c.id
LEFT JOIN order_items oi ON p.id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.id
WHERE o.status = 'delivered'
GROUP BY p.id, p.name, p.sku, c.name;
```

### 2. Optimize Indexes

```sql
-- Indexes for analytics queries
CREATE INDEX idx_orders_date_status ON orders(order_date, status);
CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_date);
CREATE INDEX idx_order_items_product ON order_items(product_id);
CREATE INDEX idx_products_category_active ON products(category_id, is_active);
CREATE INDEX idx_customers_created ON customers(created_at);
```

### 3. Partition Large Tables

```sql
-- Partition orders table by date for better performance
ALTER TABLE orders 
PARTITION BY RANGE (YEAR(order_date)) (
    PARTITION p2022 VALUES LESS THAN (2023),
    PARTITION p2023 VALUES LESS THAN (2024),
    PARTITION p2024 VALUES LESS THAN (2025),
    PARTITION p_future VALUES LESS THAN MAXVALUE
);
```

## 📊 Dashboard Implementation

### 1. API Endpoints

```typescript
// dashboard.ts
export class DashboardService {
  async getSalesOverview(period: string) {
    const query = `
      SELECT 
        DATE_FORMAT(order_date, '%Y-%m') as period,
        COUNT(DISTINCT o.id) as orders,
        SUM(o.total_amount) as revenue,
        AVG(o.total_amount) as avg_order_value
      FROM orders o
      WHERE o.status = 'delivered'
        AND o.order_date >= DATE_SUB(NOW(), INTERVAL ? MONTH)
      GROUP BY DATE_FORMAT(order_date, '%Y-%m')
      ORDER BY period DESC
    `;
    
    return await this.db.query(query, [period]);
  }

  async getTopProducts(limit: number = 10) {
    const query = `
      SELECT 
        p.name,
        p.sku,
        COUNT(oi.id) as orders,
        SUM(oi.quantity) as quantity_sold,
        SUM(oi.total_price) as revenue
      FROM products p
      LEFT JOIN order_items oi ON p.id = oi.product_id
      LEFT JOIN orders o ON oi.order_id = o.id
      WHERE o.status = 'delivered'
      GROUP BY p.id, p.name, p.sku
      ORDER BY revenue DESC
      LIMIT ?
    `;
    
    return await this.db.query(query, [limit]);
  }

  async getCustomerSegments() {
    const query = `
      SELECT 
        CASE 
          WHEN total_spent >= 1000 THEN 'High Value'
          WHEN total_spent >= 500 THEN 'Medium Value'
          ELSE 'Low Value'
        END as segment,
        COUNT(*) as customer_count,
        AVG(total_spent) as avg_spent
      FROM (
        SELECT 
          c.id,
          SUM(o.total_amount) as total_spent
        FROM customers c
        LEFT JOIN orders o ON c.id = o.customer_id
        WHERE o.status = 'delivered'
        GROUP BY c.id
      ) customer_totals
      GROUP BY segment
    `;
    
    return await this.db.query(query);
  }
}
```

### 2. Real-time Updates

```typescript
// real-time-analytics.ts
export class RealTimeAnalytics {
  async getLiveMetrics() {
    const queries = {
      todayOrders: `
        SELECT COUNT(*) as count
        FROM orders 
        WHERE DATE(order_date) = CURDATE()
      `,
      todayRevenue: `
        SELECT SUM(total_amount) as amount
        FROM orders 
        WHERE DATE(order_date) = CURDATE() 
          AND status = 'delivered'
      `,
      lowStockProducts: `
        SELECT COUNT(*) as count
        FROM products 
        WHERE stock_quantity < 10 
          AND is_active = true
      `
    };

    const results = await Promise.all(
      Object.values(queries).map(query => this.db.query(query))
    );

    return {
      todayOrders: results[0][0].count,
      todayRevenue: results[1][0].amount || 0,
      lowStockProducts: results[2][0].count
    };
  }
}
```

## 🚀 Deployment Considerations

### 1. Database Optimization

- Use read replicas for analytics queries
- Implement query caching with Redis
- Schedule heavy analytics queries during off-peak hours
- Use materialized views for complex aggregations

### 2. Application Performance

- Implement pagination for large result sets
- Use background jobs for heavy computations
- Cache dashboard data with appropriate TTL
- Implement progressive loading for charts

### 3. Monitoring

- Monitor query performance with slow query logs
- Set up alerts for system resource usage
- Track dashboard load times
- Monitor data freshness and accuracy

## 📚 Learning Outcomes

After completing this example, you'll understand:

1. **Complex Analytics Queries**: How to write sophisticated analytical queries
2. **Performance Optimization**: Techniques for optimizing large datasets
3. **Real-world Patterns**: Common patterns used in production systems
4. **Data Modeling**: How to structure data for analytics
5. **Dashboard Architecture**: Building scalable analytics systems

## 🎯 Next Steps

1. Implement the dashboard with a frontend framework
2. Add more advanced analytics (predictive modeling, ML)
3. Implement real-time data streaming
4. Add export functionality for reports
5. Build automated alerting systems

---

**💡 Pro Tip**: Start with simple queries and gradually add complexity. Always test performance with realistic data volumes before deploying to production.
