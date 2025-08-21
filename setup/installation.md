# MySQL Installation Guide

## 🛠️ Prerequisites

Before installing MySQL, ensure you have:
- Windows 10/11 (for this guide)
- At least 4GB RAM
- 2GB free disk space

## 📥 Installation Options

### Option 1: MySQL Installer (Recommended for Windows)

1. **Download MySQL Installer**
   - Go to [MySQL Downloads](https://dev.mysql.com/downloads/installer/)
   - Download "MySQL Installer for Windows"
   - Choose the larger download (includes all products)

2. **Run the Installer**
   ```bash
   # Run as Administrator
   mysql-installer-community-8.0.xx.x.msi
   ```

3. **Choose Installation Type**
   - Select "Developer Default" (includes MySQL Server, Workbench, etc.)
   - Click "Next" and follow the wizard

4. **Configure MySQL Server**
   - Set root password (remember this!)
   - Create additional user accounts if needed
   - Configure MySQL as a Windows Service

### Option 2: Docker (Alternative)

```bash
# Pull MySQL image
docker pull mysql:8.0

# Run MySQL container
docker run --name mysql-prisma-learning \
  -e MYSQL_ROOT_PASSWORD=your_password \
  -e MYSQL_DATABASE=prisma_learning \
  -p 3306:3306 \
  -d mysql:8.0
```

## 🔧 Post-Installation Setup

### 1. Verify Installation

```bash
# Check if MySQL is running
mysql --version

# Connect to MySQL
mysql -u root -p
```

### 2. Install MySQL Workbench (GUI Tool)

MySQL Workbench comes with the installer, but you can also:
- Download separately from MySQL website
- Provides visual interface for database management
- Great for learning and debugging queries

### 3. Install Node.js and npm

```bash
# Download from https://nodejs.org/
# Verify installation
node --version
npm --version
```

### 4. Install Prisma CLI

```bash
npm install -g prisma
```

## 🗄️ Database Setup

After installation, run the setup scripts:

```bash
# Connect to MySQL
mysql -u root -p

# Run the database setup script
source setup/database-setup.sql

# Load sample data
source setup/sample-data.sql
```

## 🔐 Security Configuration

### 1. Create Application User

```sql
-- Connect as root
mysql -u root -p

-- Create user for applications
CREATE USER 'app_user'@'localhost' IDENTIFIED BY 'secure_password';
GRANT ALL PRIVILEGES ON prisma_learning.* TO 'app_user'@'localhost';
FLUSH PRIVILEGES;
```

### 2. Configure MySQL Security

```sql
-- Remove anonymous users
DELETE FROM mysql.user WHERE User='';

-- Remove test database
DROP DATABASE IF EXISTS test;
DELETE FROM mysql.db WHERE Db='test' OR Db='test\\_%';

-- Reload privileges
FLUSH PRIVILEGES;
```

## 🧪 Test Your Installation

```bash
# Test connection
mysql -u app_user -p prisma_learning

# Run a simple query
SELECT VERSION();
```

## 📚 Next Steps

1. ✅ MySQL installed and running
2. ✅ Database created
3. ✅ Sample data loaded
4. 🚀 Ready to start learning!

Proceed to [Level 1: Basic CRUD Operations](../01-fundamentals/01-basic-crud.md)

## 🆘 Troubleshooting

### Common Issues

1. **"Access denied" error**
   - Check username/password
   - Verify user privileges
   - Try connecting as root first

2. **"Can't connect to MySQL server"**
   - Check if MySQL service is running
   - Verify port 3306 is not blocked
   - Check firewall settings

3. **"Command not found"**
   - Add MySQL to PATH environment variable
   - Restart terminal/command prompt

### Getting Help

- [MySQL Documentation](https://dev.mysql.com/doc/)
- [MySQL Community Forums](https://forums.mysql.com/)
- [Stack Overflow](https://stackoverflow.com/questions/tagged/mysql)
