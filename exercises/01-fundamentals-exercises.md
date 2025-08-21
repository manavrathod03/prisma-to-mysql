# Level 1: Fundamental Exercises

## 🎯 Exercise Overview

These exercises will help you practice the fundamental concepts covered in Level 1. Each exercise includes both Prisma and MySQL solutions.

## 📋 Prerequisites

Before starting these exercises:
1. Complete the database setup from `setup/database-setup.sql`
2. Load sample data from `setup/sample-data.sql`
3. Have MySQL client ready for testing queries

## 🧪 Exercise Set 1: Basic CRUD Operations

### Exercise 1.1: User Management

**Task:** Create a complete user management workflow.

**Steps:**
1. Create a new user with email 'exercise@example.com'
2. Add a profile for this user
3. Update the user's email to 'updated@example.com'
4. Retrieve the user with their profile
5. Soft delete the user

**Prisma Solution:**
```typescript
// 1. Create user
const newUser = await prisma.user.create({
  data: {
    email: 'exercise@example.com',
    username: 'exercise_user',
    passwordHash: 'hashed_password_123'
  }
});

// 2. Add profile
const userProfile = await prisma.userProfile.create({
  data: {
    userId: newUser.id,
    firstName: 'Exercise',
    lastName: 'User',
    bio: 'Learning MySQL with Prisma'
  }
});

// 3. Update email
const updatedUser = await prisma.user.update({
  where: { id: newUser.id },
  data: { email: 'updated@example.com' }
});

// 4. Retrieve with profile
const userWithProfile = await prisma.user.findUnique({
  where: { id: newUser.id },
  include: { profile: true }
});

// 5. Soft delete
const softDeletedUser = await prisma.user.update({
  where: { id: newUser.id },
  data: { isActive: false }
});
```

**MySQL Solution:**
```sql
-- 1. Create user
INSERT INTO users (email, username, password_hash) 
VALUES ('exercise@example.com', 'exercise_user', 'hashed_password_123');

SET @new_user_id = LAST_INSERT_ID();

-- 2. Add profile
INSERT INTO user_profiles (user_id, first_name, last_name, bio) 
VALUES (@new_user_id, 'Exercise', 'User', 'Learning MySQL with Prisma');

-- 3. Update email
UPDATE users 
SET email = 'updated@example.com',
    updated_at = CURRENT_TIMESTAMP
WHERE id = @new_user_id;

-- 4. Retrieve with profile
SELECT 
    u.id,
    u.email,
    u.username,
    up.first_name,
    up.last_name,
    up.bio
FROM users u
LEFT JOIN user_profiles up ON u.id = up.user_id
WHERE u.id = @new_user_id;

-- 5. Soft delete
UPDATE users 
SET is_active = false,
    updated_at = CURRENT_TIMESTAMP
WHERE id = @new_user_id;
```

### Exercise 1.2: Product Inventory Management

**Task:** Manage product inventory with bulk operations.

**Steps:**
1. Insert 3 new products in the Electronics category
2. Update all product prices to add 5% tax
3. Find products with stock quantity less than 20
4. Delete any products with zero stock

**Prisma Solution:**
```typescript
// 1. Insert products
const newProducts = await prisma.product.createMany({
  data: [
    {
      name: 'Wireless Mouse',
      description: 'Ergonomic wireless mouse',
      price: 29.99,
      cost: 15.00,
      sku: 'WM-001',
      categoryId: 8, // Laptops category
      stockQuantity: 50
    },
    {
      name: 'USB-C Cable',
      description: 'High-speed USB-C cable',
      price: 19.99,
      cost: 8.00,
      sku: 'USB-C-001',
      categoryId: 8,
      stockQuantity: 100
    },
    {
      name: 'Laptop Stand',
      description: 'Adjustable laptop stand',
      price: 39.99,
      cost: 20.00,
      sku: 'LS-001',
      categoryId: 8,
      stockQuantity: 25
    }
  ]
});

// 2. Update prices (5% increase)
const updateResult = await prisma.product.updateMany({
  data: {
    price: {
      increment: {
        multiply: [1.05]
      }
    }
  }
});

// 3. Find low stock products
const lowStockProducts = await prisma.product.findMany({
  where: {
    stockQuantity: { lt: 20 },
    isActive: true
  },
  include: { category: true }
});

// 4. Delete zero stock products
const deleteResult = await prisma.product.deleteMany({
  where: { stockQuantity: 0 }
});
```

**MySQL Solution:**
```sql
-- 1. Insert products
INSERT INTO products (name, description, price, cost, sku, category_id, stock_quantity) VALUES
  ('Wireless Mouse', 'Ergonomic wireless mouse', 29.99, 15.00, 'WM-001', 8, 50),
  ('USB-C Cable', 'High-speed USB-C cable', 19.99, 8.00, 'USB-C-001', 8, 100),
  ('Laptop Stand', 'Adjustable laptop stand', 39.99, 20.00, 'LS-001', 8, 25);

-- 2. Update prices (5% increase)
UPDATE products 
SET price = price * 1.05,
    updated_at = CURRENT_TIMESTAMP;

-- 3. Find low stock products
SELECT 
    p.name,
    p.price,
    p.stock_quantity,
    c.name as category_name
FROM products p
INNER JOIN categories c ON p.category_id = c.id
WHERE p.stock_quantity < 20 
  AND p.is_active = true
ORDER BY p.stock_quantity ASC;

-- 4. Delete zero stock products
DELETE FROM products WHERE stock_quantity = 0;
```

## 🧪 Exercise Set 2: Relationships & Joins

### Exercise 2.1: User Analytics

**Task:** Analyze user behavior and relationships.

**Steps:**
1. Find all users who have written posts but haven't commented
2. Get the top 5 users by number of posts written
3. Find users who have commented on their own posts
4. Get users with their profile information and post count

**Prisma Solution:**
```typescript
// 1. Users with posts but no comments
const usersWithPostsNoComments = await prisma.user.findMany({
  where: {
    posts: { some: {} },
    comments: { none: {} }
  },
  include: {
    posts: { select: { id: true, title: true } }
  }
});

// 2. Top 5 users by post count
const topUsersByPosts = await prisma.user.findMany({
  include: {
    _count: { select: { posts: true } }
  },
  orderBy: {
    posts: { _count: 'desc' }
  },
  take: 5
});

// 3. Users who commented on their own posts
const selfCommenters = await prisma.user.findMany({
  where: {
    comments: {
      some: {
        post: {
          authorId: { equals: { path: ['userId'] } }
        }
      }
    }
  },
  include: {
    posts: { select: { id: true, title: true } },
    comments: { select: { id: true, content: true } }
  }
});

// 4. Users with profile and post count
const usersWithProfileAndCount = await prisma.user.findMany({
  include: {
    profile: true,
    _count: { select: { posts: true } }
  }
});
```

**MySQL Solution:**
```sql
-- 1. Users with posts but no comments
SELECT 
    u.id,
    u.username,
    u.email,
    COUNT(p.id) as post_count
FROM users u
INNER JOIN posts p ON u.id = p.author_id
LEFT JOIN comments c ON u.id = c.user_id
WHERE c.id IS NULL
GROUP BY u.id, u.username, u.email;

-- 2. Top 5 users by post count
SELECT 
    u.username,
    u.email,
    COUNT(p.id) as post_count
FROM users u
LEFT JOIN posts p ON u.id = p.author_id
GROUP BY u.id, u.username, u.email
ORDER BY post_count DESC
LIMIT 5;

-- 3. Users who commented on their own posts
SELECT DISTINCT
    u.username,
    u.email,
    p.title as post_title,
    c.content as comment_content
FROM users u
INNER JOIN posts p ON u.id = p.author_id
INNER JOIN comments c ON p.id = c.post_id AND u.id = c.user_id;

-- 4. Users with profile and post count
SELECT 
    u.username,
    u.email,
    up.first_name,
    up.last_name,
    up.bio,
    COUNT(p.id) as post_count
FROM users u
LEFT JOIN user_profiles up ON u.id = up.user_id
LEFT JOIN posts p ON u.id = p.author_id
GROUP BY u.id, u.username, u.email, up.first_name, up.last_name, up.bio;
```

### Exercise 2.2: Product Relationships

**Task:** Analyze product relationships and performance.

**Steps:**
1. Find products that have been ordered multiple times
2. Get categories with their product count and average price
3. Find customers who have ordered products from multiple categories
4. Get the most popular product in each category

**Prisma Solution:**
```typescript
// 1. Products ordered multiple times
const popularProducts = await prisma.product.findMany({
  include: {
    _count: { select: { orderItems: true } }
  },
  where: {
    orderItems: {
      some: {}
    }
  },
  orderBy: {
    orderItems: { _count: 'desc' }
  }
});

// 2. Categories with product count and average price
const categoryStats = await prisma.category.findMany({
  include: {
    _count: { select: { products: true } },
    products: {
      select: { price: true }
    }
  },
  where: {
    products: { some: {} }
  }
});

// 3. Customers with orders from multiple categories
const customersWithMultipleCategories = await prisma.customer.findMany({
  include: {
    orders: {
      include: {
        items: {
          include: {
            product: {
              include: { category: true }
            }
          }
        }
      }
    }
  }
});

// 4. Most popular product per category
// This requires a more complex query with subqueries
```

**MySQL Solution:**
```sql
-- 1. Products ordered multiple times
SELECT 
    p.name,
    p.sku,
    COUNT(oi.id) as order_count,
    SUM(oi.quantity) as total_quantity_sold
FROM products p
INNER JOIN order_items oi ON p.id = oi.product_id
GROUP BY p.id, p.name, p.sku
HAVING order_count > 1
ORDER BY order_count DESC;

-- 2. Categories with product count and average price
SELECT 
    c.name as category_name,
    COUNT(p.id) as product_count,
    AVG(p.price) as average_price,
    MIN(p.price) as min_price,
    MAX(p.price) as max_price
FROM categories c
LEFT JOIN products p ON c.id = p.category_id
WHERE p.is_active = true
GROUP BY c.id, c.name
ORDER BY product_count DESC;

-- 3. Customers who ordered from multiple categories
SELECT 
    c.first_name,
    c.last_name,
    c.email,
    COUNT(DISTINCT cat.id) as categories_ordered_from
FROM customers c
INNER JOIN orders o ON c.id = o.customer_id
INNER JOIN order_items oi ON o.id = oi.order_id
INNER JOIN products p ON oi.product_id = p.id
INNER JOIN categories cat ON p.category_id = cat.id
GROUP BY c.id, c.first_name, c.last_name, c.email
HAVING categories_ordered_from > 1
ORDER BY categories_ordered_from DESC;

-- 4. Most popular product in each category
SELECT 
    c.name as category_name,
    p.name as product_name,
    p.sku,
    COUNT(oi.id) as order_count,
    SUM(oi.quantity) as total_quantity
FROM categories c
INNER JOIN products p ON c.id = p.category_id
LEFT JOIN order_items oi ON p.id = oi.product_id
WHERE p.is_active = true
GROUP BY c.id, c.name, p.id, p.name, p.sku
HAVING order_count = (
    SELECT COUNT(oi2.id)
    FROM products p2
    LEFT JOIN order_items oi2 ON p2.id = oi2.product_id
    WHERE p2.category_id = c.id AND p2.is_active = true
    GROUP BY p2.id
    ORDER BY COUNT(oi2.id) DESC
    LIMIT 1
)
ORDER BY c.name, order_count DESC;
```

## 🧪 Exercise Set 3: Advanced Filtering & Sorting

### Exercise 3.1: Employee Hierarchy Analysis

**Task:** Analyze employee relationships and organizational structure.

**Steps:**
1. Find all employees and their managers (3 levels deep)
2. Get the total salary budget for each department
3. Find employees who earn more than their managers
4. Get the organizational chart (tree structure)

**Prisma Solution:**
```typescript
// 1. Employees with managers (3 levels)
const employeesWithManagers = await prisma.employee.findMany({
  include: {
    manager: {
      include: {
        manager: {
          include: {
            manager: true
          }
        }
      }
    }
  }
});

// 2. Department salary budgets
const departmentBudgets = await prisma.department.findMany({
  include: {
    _count: { select: { employees: true } },
    employees: {
      select: { salary: true }
    }
  }
});

// 3. Employees earning more than managers
const highEarningEmployees = await prisma.employee.findMany({
  include: {
    manager: {
      select: { firstName: true, lastName: true, salary: true }
    }
  },
  where: {
    salary: {
      gt: {
        path: ['manager', 'salary']
      }
    }
  }
});

// 4. Organizational chart
const orgChart = await prisma.employee.findMany({
  where: { managerId: null }, // Top level
  include: {
    employees: {
      include: {
        employees: {
          include: {
            employees: true
          }
        }
      }
    }
  }
});
```

**MySQL Solution:**
```sql
-- 1. Employees with managers (3 levels deep)
SELECT 
    e1.first_name as employee_name,
    e1.last_name as employee_last,
    e1.salary as employee_salary,
    e2.first_name as manager_name,
    e2.last_name as manager_last,
    e2.salary as manager_salary,
    e3.first_name as grand_manager_name,
    e3.last_name as grand_manager_last,
    e3.salary as grand_manager_salary
FROM employees e1
LEFT JOIN employees e2 ON e1.manager_id = e2.id
LEFT JOIN employees e3 ON e2.manager_id = e3.id
WHERE e1.is_active = true;

-- 2. Department salary budgets
SELECT 
    d.name as department_name,
    COUNT(e.id) as employee_count,
    SUM(e.salary) as total_salary_budget,
    AVG(e.salary) as average_salary,
    MIN(e.salary) as min_salary,
    MAX(e.salary) as max_salary
FROM departments d
LEFT JOIN employees e ON d.id = e.department_id
WHERE e.is_active = true
GROUP BY d.id, d.name
ORDER BY total_salary_budget DESC;

-- 3. Employees earning more than their managers
SELECT 
    e.first_name,
    e.last_name,
    e.salary as employee_salary,
    m.first_name as manager_name,
    m.last_name as manager_last,
    m.salary as manager_salary,
    (e.salary - m.salary) as salary_difference
FROM employees e
INNER JOIN employees m ON e.manager_id = m.id
WHERE e.salary > m.salary
  AND e.is_active = true
ORDER BY salary_difference DESC;

-- 4. Organizational chart (tree structure)
WITH RECURSIVE org_tree AS (
    -- Base case: top-level employees (no manager)
    SELECT 
        id,
        first_name,
        last_name,
        manager_id,
        0 as level,
        CAST(CONCAT(first_name, ' ', last_name) AS CHAR(1000)) as path
    FROM employees 
    WHERE manager_id IS NULL AND is_active = true
    
    UNION ALL
    
    -- Recursive case: employees with managers
    SELECT 
        e.id,
        e.first_name,
        e.last_name,
        e.manager_id,
        ot.level + 1,
        CAST(CONCAT(ot.path, ' > ', e.first_name, ' ', e.last_name) AS CHAR(1000)) as path
    FROM employees e
    INNER JOIN org_tree ot ON e.manager_id = ot.id
    WHERE e.is_active = true
)
SELECT 
    level,
    path,
    first_name,
    last_name
FROM org_tree
ORDER BY path;
```

## 🎯 Challenge Exercises

### Challenge 1: E-commerce Analytics Dashboard

Create a comprehensive query that provides all the data needed for an e-commerce dashboard:

**Requirements:**
- Total revenue by month
- Top 5 customers by order value
- Most popular product categories
- Average order value
- Customer retention rate (customers with multiple orders)

### Challenge 2: Blog Performance Analysis

Create queries to analyze blog performance:

**Requirements:**
- Posts with highest engagement (comments + views)
- Author performance ranking
- Tag popularity analysis
- Comment sentiment analysis (by comment length)
- User engagement patterns

### Challenge 3: Employee Performance Review

Create a comprehensive employee evaluation system:

**Requirements:**
- Employee performance metrics
- Department comparison analysis
- Salary distribution analysis
- Manager effectiveness rating
- Promotion recommendations

## 📝 Exercise Solutions

Solutions for all exercises are available in the `solutions/` directory. Try to solve the exercises first, then check the solutions to compare your approach.

## 🚀 Next Steps

After completing these exercises:
1. Move on to [Level 2: Intermediate Concepts](../02-intermediate/)
2. Practice with real-world scenarios
3. Build your own projects using these concepts
4. Explore advanced MySQL features

---

**💡 Pro Tip**: Practice these exercises regularly. The key to mastering MySQL is consistent practice with real-world scenarios.
