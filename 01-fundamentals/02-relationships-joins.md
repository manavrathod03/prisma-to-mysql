# Level 1: Relationships & Joins

## 🎯 Learning Objectives

By the end of this lesson, you'll understand:
- How Prisma handles relationships vs MySQL JOINs
- Different types of relationships (one-to-one, one-to-many, many-to-many)
- INNER JOIN, LEFT JOIN, RIGHT JOIN, and FULL JOIN
- Self-joins and complex relationship queries
- Best practices for join performance

## 📚 Understanding Relationships

### Prisma Relationship Syntax

Prisma uses intuitive relationship syntax that automatically handles JOINs:

```typescript
// Prisma: Include related data
const usersWithProfiles = await prisma.user.findMany({
  include: {
    profile: true  // One-to-one relationship
  }
});

// Prisma: Nested includes
const postsWithAuthorAndComments = await prisma.post.findMany({
  include: {
    author: true,
    comments: {
      include: {
        user: true
      }
    }
  }
});
```

### MySQL JOIN Syntax

MySQL requires explicit JOIN clauses to combine related data:

```sql
-- MySQL: Explicit JOIN syntax
SELECT u.*, up.*
FROM users u
LEFT JOIN user_profiles up ON u.id = up.user_id;

-- MySQL: Multiple JOINs
SELECT p.*, u.username, c.content
FROM posts p
INNER JOIN users u ON p.author_id = u.id
LEFT JOIN comments c ON p.id = c.post_id;
```

## 🔗 Types of Relationships

### 1. One-to-One Relationships

**Prisma Schema:**
```prisma
model User {
  id       Int           @id @default(autoincrement())
  email    String        @unique
  profile  UserProfile?
}

model UserProfile {
  id     Int  @id @default(autoincrement())
  userId Int  @unique
  user   User @relation(fields: [userId], references: [id])
}
```

**Prisma Query:**
```typescript
// Get user with profile
const userWithProfile = await prisma.user.findUnique({
  where: { id: 1 },
  include: { profile: true }
});

// Get profile with user
const profileWithUser = await prisma.userProfile.findUnique({
  where: { userId: 1 },
  include: { user: true }
});
```

**MySQL Queries:**
```sql
-- Get user with profile (LEFT JOIN to include users without profiles)
SELECT 
    u.id,
    u.email,
    u.username,
    up.first_name,
    up.last_name,
    up.bio
FROM users u
LEFT JOIN user_profiles up ON u.id = up.user_id
WHERE u.id = 1;

-- Get profile with user (INNER JOIN to exclude profiles without users)
SELECT 
    up.id,
    up.first_name,
    up.last_name,
    up.bio,
    u.email,
    u.username
FROM user_profiles up
INNER JOIN users u ON up.user_id = u.id
WHERE up.user_id = 1;
```

### 2. One-to-Many Relationships

**Prisma Schema:**
```prisma
model User {
  id      Int     @id @default(autoincrement())
  email   String  @unique
  posts   Post[]
  comments Comment[]
}

model Post {
  id       Int      @id @default(autoincrement())
  title    String
  content  String
  authorId Int
  author   User     @relation(fields: [authorId], references: [id])
  comments Comment[]
}
```

**Prisma Query:**
```typescript
// Get user with all their posts
const userWithPosts = await prisma.user.findUnique({
  where: { id: 1 },
  include: {
    posts: {
      orderBy: { createdAt: 'desc' }
    }
  }
});

// Get post with author and comments
const postWithDetails = await prisma.post.findUnique({
  where: { id: 1 },
  include: {
    author: true,
    comments: {
      include: { user: true },
      orderBy: { createdAt: 'asc' }
    }
  }
});
```

**MySQL Queries:**
```sql
-- Get user with all their posts
SELECT 
    u.id,
    u.email,
    u.username,
    p.id as post_id,
    p.title,
    p.content,
    p.created_at as post_created_at
FROM users u
LEFT JOIN posts p ON u.id = p.author_id
WHERE u.id = 1
ORDER BY p.created_at DESC;

-- Get post with author and comments
SELECT 
    p.id,
    p.title,
    p.content,
    u.username as author_name,
    u.email as author_email,
    c.id as comment_id,
    c.content as comment_content,
    cu.username as commenter_name
FROM posts p
INNER JOIN users u ON p.author_id = u.id
LEFT JOIN comments c ON p.id = c.post_id
LEFT JOIN users cu ON c.user_id = cu.id
WHERE p.id = 1
ORDER BY c.created_at ASC;
```

### 3. Many-to-Many Relationships

**Prisma Schema:**
```prisma
model Post {
  id    Int      @id @default(autoincrement())
  title String
  tags  PostTag[]
}

model Tag {
  id    Int      @id @default(autoincrement())
  name  String   @unique
  posts PostTag[]
}

model PostTag {
  postId Int
  tagId  Int
  post   Post @relation(fields: [postId], references: [id])
  tag    Tag  @relation(fields: [tagId], references: [id])
  
  @@id([postId, tagId])
}
```

**Prisma Query:**
```typescript
// Get post with all tags
const postWithTags = await prisma.post.findUnique({
  where: { id: 1 },
  include: {
    tags: {
      include: { tag: true }
    }
  }
});

// Get tag with all posts
const tagWithPosts = await prisma.tag.findUnique({
  where: { id: 1 },
  include: {
    posts: {
      include: { post: true }
    }
  }
});
```

**MySQL Queries:**
```sql
-- Get post with all tags
SELECT 
    p.id,
    p.title,
    p.content,
    t.id as tag_id,
    t.name as tag_name
FROM posts p
LEFT JOIN post_tags pt ON p.id = pt.post_id
LEFT JOIN tags t ON pt.tag_id = t.id
WHERE p.id = 1;

-- Get tag with all posts
SELECT 
    t.id,
    t.name,
    p.id as post_id,
    p.title,
    p.content
FROM tags t
LEFT JOIN post_tags pt ON t.id = pt.tag_id
LEFT JOIN posts p ON pt.post_id = p.id
WHERE t.id = 1;
```

## 🔄 Types of JOINs

### 1. INNER JOIN

Returns only records that have matching values in both tables.

**Prisma:**
```typescript
// Prisma automatically uses INNER JOIN for required relationships
const postsWithAuthors = await prisma.post.findMany({
  include: { author: true }  // author is required, so INNER JOIN
});
```

**MySQL:**
```sql
-- INNER JOIN: Only posts with authors
SELECT 
    p.title,
    p.content,
    u.username as author_name
FROM posts p
INNER JOIN users u ON p.author_id = u.id;
```

### 2. LEFT JOIN (LEFT OUTER JOIN)

Returns all records from the left table and matching records from the right table.

**Prisma:**
```typescript
// Prisma uses LEFT JOIN for optional relationships
const usersWithProfiles = await prisma.user.findMany({
  include: { profile: true }  // profile is optional, so LEFT JOIN
});
```

**MySQL:**
```sql
-- LEFT JOIN: All users, even those without profiles
SELECT 
    u.username,
    u.email,
    up.first_name,
    up.last_name
FROM users u
LEFT JOIN user_profiles up ON u.id = up.user_id;
```

### 3. RIGHT JOIN (RIGHT OUTER JOIN)

Returns all records from the right table and matching records from the left table.

**MySQL:**
```sql
-- RIGHT JOIN: All profiles, even those without users (shouldn't happen with FK)
SELECT 
    u.username,
    u.email,
    up.first_name,
    up.last_name
FROM users u
RIGHT JOIN user_profiles up ON u.id = up.user_id;
```

### 4. FULL JOIN (FULL OUTER JOIN)

Returns all records when there's a match in either table.

**MySQL:**
```sql
-- FULL JOIN: All users and all profiles
SELECT 
    u.username,
    u.email,
    up.first_name,
    up.last_name
FROM users u
FULL JOIN user_profiles up ON u.id = up.user_id;
```

## 🎯 Complex Relationship Examples

### Example 1: Employee Hierarchy (Self-Join)

**Prisma:**
```typescript
// Get employees with their managers
const employeesWithManagers = await prisma.employee.findMany({
  include: {
    manager: {
      select: { firstName: true, lastName: true, email: true }
    }
  }
});

// Get managers with their direct reports
const managersWithReports = await prisma.employee.findMany({
  where: { managerId: null },  // Top-level managers
  include: {
    employees: {
      select: { firstName: true, lastName: true, email: true }
    }
  }
});
```

**MySQL:**
```sql
-- Get employees with their managers
SELECT 
    e.id,
    e.first_name,
    e.last_name,
    e.email,
    m.first_name as manager_first_name,
    m.last_name as manager_last_name,
    m.email as manager_email
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.id;

-- Get managers with their direct reports
SELECT 
    m.id,
    m.first_name,
    m.last_name,
    m.email,
    e.first_name as employee_first_name,
    e.last_name as employee_last_name,
    e.email as employee_email
FROM employees m
LEFT JOIN employees e ON m.id = e.manager_id
WHERE m.manager_id IS NULL;
```

### Example 2: E-commerce Order Analysis

**Prisma:**
```typescript
// Get customer with all their orders and order items
const customerWithOrders = await prisma.customer.findUnique({
  where: { id: 1 },
  include: {
    orders: {
      include: {
        items: {
          include: { product: true }
        }
      },
      orderBy: { orderDate: 'desc' }
    }
  }
});
```

**MySQL:**
```sql
-- Get customer with all their orders and order items
SELECT 
    c.first_name,
    c.last_name,
    c.email,
    o.id as order_id,
    o.order_date,
    o.status,
    o.total_amount,
    p.name as product_name,
    p.price as product_price,
    oi.quantity,
    oi.unit_price
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
LEFT JOIN order_items oi ON o.id = oi.order_id
LEFT JOIN products p ON oi.product_id = p.id
WHERE c.id = 1
ORDER BY o.order_date DESC;
```

### Example 3: Blog Post Analytics

**Prisma:**
```typescript
// Get post with author, comments, and tags
const postWithEverything = await prisma.post.findUnique({
  where: { id: 1 },
  include: {
    author: {
      select: { username: true, email: true }
    },
    comments: {
      include: {
        user: {
          select: { username: true }
        }
      },
      orderBy: { createdAt: 'asc' }
    },
    tags: {
      include: { tag: true }
    }
  }
});
```

**MySQL:**
```sql
-- Get post with author, comments, and tags
SELECT 
    p.title,
    p.content,
    u.username as author_name,
    c.content as comment_content,
    cu.username as commenter_name,
    t.name as tag_name
FROM posts p
INNER JOIN users u ON p.author_id = u.id
LEFT JOIN comments c ON p.id = c.post_id
LEFT JOIN users cu ON c.user_id = cu.id
LEFT JOIN post_tags pt ON p.id = pt.post_id
LEFT JOIN tags t ON pt.tag_id = t.id
WHERE p.id = 1
ORDER BY c.created_at ASC;
```

## 🔧 Performance Optimization

### 1. Use Appropriate JOIN Types

```sql
-- ❌ Unnecessary LEFT JOIN when INNER JOIN is sufficient
SELECT p.title, u.username
FROM posts p
LEFT JOIN users u ON p.author_id = u.id;  -- author_id is NOT NULL

-- ✅ Use INNER JOIN for required relationships
SELECT p.title, u.username
FROM posts p
INNER JOIN users u ON p.author_id = u.id;
```

### 2. Index Foreign Keys

```sql
-- Ensure foreign keys are indexed
CREATE INDEX idx_posts_author_id ON posts(author_id);
CREATE INDEX idx_comments_post_id ON comments(post_id);
CREATE INDEX idx_comments_user_id ON comments(user_id);
```

### 3. Limit Selected Columns

```sql
-- ❌ Selecting all columns
SELECT * FROM users u
LEFT JOIN user_profiles up ON u.id = up.user_id;

-- ✅ Select only needed columns
SELECT 
    u.id,
    u.email,
    u.username,
    up.first_name,
    up.last_name
FROM users u
LEFT JOIN user_profiles up ON u.id = up.user_id;
```

### 4. Use Subqueries for Complex Logic

```sql
-- Get users with post count
SELECT 
    u.username,
    u.email,
    (SELECT COUNT(*) FROM posts p WHERE p.author_id = u.id) as post_count
FROM users u;
```

## 🧪 Practice Exercises

### Exercise 1: User Relationships
1. Find all users who have written posts but haven't commented
2. Get the top 5 users by number of posts written
3. Find users who have commented on their own posts
4. Get users with their profile information and post count

### Exercise 2: Product Relationships
1. Find products that have been ordered multiple times
2. Get categories with their product count and average price
3. Find customers who have ordered products from multiple categories
4. Get the most popular product in each category

### Exercise 3: Employee Hierarchy
1. Find all employees and their managers (3 levels deep)
2. Get the total salary budget for each department
3. Find employees who earn more than their managers
4. Get the organizational chart (tree structure)

## 📝 Key Takeaways

1. **Prisma** automatically handles JOINs based on relationship definitions
2. **MySQL** requires explicit JOIN syntax for maximum control
3. **INNER JOIN** for required relationships, **LEFT JOIN** for optional ones
4. **Index foreign keys** for better join performance
5. **Self-joins** are useful for hierarchical data
6. **Many-to-many** relationships require junction tables

## 🚀 Next Steps

Ready for more advanced querying? Move on to:
- [Filtering & Sorting](./03-filtering-sorting.md)
- [Aggregations](./04-aggregations.md)
- [Subqueries & CTEs](../02-intermediate/01-subqueries-ctes.md)

---

**💡 Pro Tip**: When writing complex joins, start with the main table and add related tables one by one. This helps you understand the data flow and debug issues more easily.
