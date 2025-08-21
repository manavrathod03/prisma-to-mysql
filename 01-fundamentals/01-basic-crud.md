# Level 1: Basic CRUD Operations

## 🎯 Learning Objectives

By the end of this lesson, you'll understand:
- How to translate Prisma CRUD operations to raw MySQL queries
- Basic SELECT, INSERT, UPDATE, and DELETE syntax
- MySQL data types and constraints
- Best practices for basic operations

## 📚 Prisma vs MySQL: The Foundation

### Understanding the Relationship

**Prisma** provides a type-safe, intuitive API for database operations, while **MySQL** uses SQL syntax. The key is understanding how Prisma translates to SQL.

```typescript
// Prisma: Type-safe, intuitive
const users = await prisma.user.findMany({
  where: { isActive: true },
  select: { id: true, email: true, name: true }
});
```

```sql
-- MySQL: Raw SQL equivalent
SELECT id, email, name 
FROM users 
WHERE is_active = true;
```

## 🔍 SELECT Operations (READ)

### 1. Basic SELECT

**Prisma:**
```typescript
// Get all users
const allUsers = await prisma.user.findMany();

// Get specific fields
const userEmails = await prisma.user.findMany({
  select: { email: true, username: true }
});
```

**MySQL:**
```sql
-- Get all users
SELECT * FROM users;

-- Get specific fields
SELECT email, username FROM users;
```

### 2. Filtering with WHERE

**Prisma:**
```typescript
// Filter by single condition
const activeUsers = await prisma.user.findMany({
  where: { isActive: true }
});

// Filter by multiple conditions
const recentActiveUsers = await prisma.user.findMany({
  where: {
    isActive: true,
    createdAt: {
      gte: new Date('2024-01-01')
    }
  }
});
```

**MySQL:**
```sql
-- Filter by single condition
SELECT * FROM users WHERE is_active = true;

-- Filter by multiple conditions
SELECT * FROM users 
WHERE is_active = true 
  AND created_at >= '2024-01-01';
```

### 3. Sorting with ORDER BY

**Prisma:**
```typescript
// Sort by single field
const sortedUsers = await prisma.user.findMany({
  orderBy: { createdAt: 'desc' }
});

// Sort by multiple fields
const multiSortedUsers = await prisma.user.findMany({
  orderBy: [
    { isActive: 'desc' },
    { createdAt: 'asc' }
  ]
});
```

**MySQL:**
```sql
-- Sort by single field
SELECT * FROM users ORDER BY created_at DESC;

-- Sort by multiple fields
SELECT * FROM users 
ORDER BY is_active DESC, created_at ASC;
```

### 4. Limiting Results

**Prisma:**
```typescript
// Limit results
const limitedUsers = await prisma.user.findMany({
  take: 10,
  skip: 20  // offset
});
```

**MySQL:**
```sql
-- Limit results
SELECT * FROM users LIMIT 10 OFFSET 20;
-- or
SELECT * FROM users LIMIT 20, 10;
```

## ➕ INSERT Operations (CREATE)

### 1. Single Record Insert

**Prisma:**
```typescript
// Insert single user
const newUser = await prisma.user.create({
  data: {
    email: 'john@example.com',
    username: 'john_doe',
    passwordHash: 'hashed_password'
  }
});
```

**MySQL:**
```sql
-- Insert single user
INSERT INTO users (email, username, password_hash) 
VALUES ('john@example.com', 'john_doe', 'hashed_password');

-- Get the inserted ID
SELECT LAST_INSERT_ID();
```

### 2. Multiple Records Insert

**Prisma:**
```typescript
// Insert multiple users
const newUsers = await prisma.user.createMany({
  data: [
    { email: 'user1@example.com', username: 'user1', passwordHash: 'hash1' },
    { email: 'user2@example.com', username: 'user2', passwordHash: 'hash2' }
  ]
});
```

**MySQL:**
```sql
-- Insert multiple users
INSERT INTO users (email, username, password_hash) VALUES
  ('user1@example.com', 'user1', 'hash1'),
  ('user2@example.com', 'user2', 'hash2');
```

### 3. Insert with Default Values

**Prisma:**
```typescript
// Prisma automatically handles defaults
const user = await prisma.user.create({
  data: {
    email: 'test@example.com',
    username: 'test_user',
    passwordHash: 'hash'
  }
});
```

**MySQL:**
```sql
-- MySQL uses DEFAULT keyword or omits columns
INSERT INTO users (email, username, password_hash) 
VALUES ('test@example.com', 'test_user', 'hash');
-- is_active defaults to TRUE, timestamps auto-generate
```

## ✏️ UPDATE Operations

### 1. Update Single Record

**Prisma:**
```typescript
// Update by ID
const updatedUser = await prisma.user.update({
  where: { id: 1 },
  data: { 
    email: 'newemail@example.com',
    isActive: false 
  }
});
```

**MySQL:**
```sql
-- Update by ID
UPDATE users 
SET email = 'newemail@example.com', 
    is_active = false,
    updated_at = CURRENT_TIMESTAMP
WHERE id = 1;
```

### 2. Update Multiple Records

**Prisma:**
```typescript
// Update multiple records
const updateResult = await prisma.user.updateMany({
  where: { isActive: false },
  data: { isActive: true }
});
```

**MySQL:**
```sql
-- Update multiple records
UPDATE users 
SET is_active = true,
    updated_at = CURRENT_TIMESTAMP
WHERE is_active = false;
```

### 3. Conditional Updates

**Prisma:**
```typescript
// Update with conditions
const updateResult = await prisma.user.updateMany({
  where: {
    createdAt: {
      lt: new Date('2024-01-01')
    }
  },
  data: { isActive: false }
});
```

**MySQL:**
```sql
-- Update with conditions
UPDATE users 
SET is_active = false,
    updated_at = CURRENT_TIMESTAMP
WHERE created_at < '2024-01-01';
```

## 🗑️ DELETE Operations

### 1. Delete Single Record

**Prisma:**
```typescript
// Delete by ID
const deletedUser = await prisma.user.delete({
  where: { id: 1 }
});
```

**MySQL:**
```sql
-- Delete by ID
DELETE FROM users WHERE id = 1;
```

### 2. Delete Multiple Records

**Prisma:**
```typescript
// Delete multiple records
const deleteResult = await prisma.user.deleteMany({
  where: { isActive: false }
});
```

**MySQL:**
```sql
-- Delete multiple records
DELETE FROM users WHERE is_active = false;
```

### 3. Soft Delete (Recommended)

**Prisma:**
```typescript
// Soft delete (update isActive instead of deleting)
const softDeleteResult = await prisma.user.updateMany({
  where: { id: 1 },
  data: { isActive: false }
});
```

**MySQL:**
```sql
-- Soft delete
UPDATE users 
SET is_active = false,
    updated_at = CURRENT_TIMESTAMP
WHERE id = 1;
```

## 🎯 Practical Examples

### Example 1: User Management System

```sql
-- Get all active users with their profiles
SELECT 
    u.id,
    u.email,
    u.username,
    up.first_name,
    up.last_name,
    up.bio
FROM users u
LEFT JOIN user_profiles up ON u.id = up.user_id
WHERE u.is_active = true
ORDER BY u.created_at DESC;

-- Create a new user with profile
INSERT INTO users (email, username, password_hash) 
VALUES ('alice@example.com', 'alice_dev', 'hashed_password');

SET @new_user_id = LAST_INSERT_ID();

INSERT INTO user_profiles (user_id, first_name, last_name, bio) 
VALUES (@new_user_id, 'Alice', 'Johnson', 'Full-stack developer');
```

### Example 2: Product Inventory Management

```sql
-- Get low stock products
SELECT 
    name,
    price,
    stock_quantity,
    CASE 
        WHEN stock_quantity = 0 THEN 'Out of Stock'
        WHEN stock_quantity < 10 THEN 'Low Stock'
        ELSE 'In Stock'
    END as stock_status
FROM products 
WHERE is_active = true
ORDER BY stock_quantity ASC;

-- Update product prices (10% increase for electronics)
UPDATE products 
SET price = price * 1.10,
    updated_at = CURRENT_TIMESTAMP
WHERE category_id IN (
    SELECT id FROM categories 
    WHERE name = 'Electronics' OR parent_id IN (
        SELECT id FROM categories WHERE name = 'Electronics'
    )
);
```

## 🔧 Best Practices

### 1. Always Use WHERE Clauses
```sql
-- ❌ Dangerous - updates all records
UPDATE users SET is_active = false;

-- ✅ Safe - updates specific records
UPDATE users SET is_active = false WHERE id = 1;
```

### 2. Use Transactions for Multiple Operations
```sql
START TRANSACTION;

INSERT INTO users (email, username, password_hash) 
VALUES ('user@example.com', 'username', 'hash');

SET @user_id = LAST_INSERT_ID();

INSERT INTO user_profiles (user_id, first_name, last_name) 
VALUES (@user_id, 'John', 'Doe');

COMMIT;
```

### 3. Use Prepared Statements (in applications)
```sql
-- Instead of string concatenation, use prepared statements
PREPARE stmt FROM 'SELECT * FROM users WHERE email = ?';
EXECUTE stmt USING 'user@example.com';
DEALLOCATE PREPARE stmt;
```

### 4. Handle NULL Values Properly
```sql
-- Check for NULL values
SELECT * FROM users WHERE email IS NULL;

-- Use COALESCE for default values
SELECT 
    id,
    COALESCE(first_name, 'Unknown') as first_name,
    COALESCE(last_name, 'Unknown') as last_name
FROM user_profiles;
```

## 🧪 Practice Exercises

### Exercise 1: Basic CRUD
1. Create a new user with email 'practice@example.com'
2. Update their profile with first name 'Practice' and last name 'User'
3. Retrieve all users created today
4. Soft delete the user you just created

### Exercise 2: Product Management
1. Insert 3 new products in the Electronics category
2. Update all product prices to add 5% tax
3. Find products with stock quantity less than 20
4. Delete any products with zero stock

### Exercise 3: User Analytics
1. Count total users by creation month
2. Find users who haven't updated their profile
3. Get the 5 most recently active users
4. Calculate the average time between user creation and profile update

## 📝 Key Takeaways

1. **Prisma** provides type safety and intuitive syntax
2. **MySQL** gives you direct control and performance optimization
3. Always use **WHERE** clauses to avoid unintended updates/deletes
4. **Soft deletes** are often better than hard deletes
5. **Transactions** ensure data consistency for multiple operations
6. **Prepared statements** prevent SQL injection in applications

## 🚀 Next Steps

Ready for more complex operations? Move on to:
- [Relationships & Joins](./02-relationships-joins.md)
- [Filtering & Sorting](./03-filtering-sorting.md)
- [Aggregations](./04-aggregations.md)

---

**💡 Pro Tip**: Practice writing both Prisma and MySQL queries for the same operations. This will help you understand the translation and choose the right tool for each situation.
