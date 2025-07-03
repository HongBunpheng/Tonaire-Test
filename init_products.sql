-- Step 1: Create the database
CREATE DATABASE ProductDB;
GO

-- Step 2: Create SQL login
USE master;
GO
CREATE LOGIN Bpheng WITH PASSWORD = '123';
GO

-- Step 3: Create user and grant permissions
USE ProductDB;
GO
CREATE USER Bpheng FOR LOGIN Bpheng;
ALTER ROLE db_owner ADD MEMBER Bpheng;
GO

-- Step 4: Create the PRODUCTS table
CREATE TABLE PRODUCTS (
    PRODUCTID INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
    PRODUCTNAME NVARCHAR(100) NOT NULL,
    PRICE DECIMAL(10,2) NOT NULL,
    STOCK INT NOT NULL
);
GO

-- Step 5: Insert sample data
INSERT INTO products (name, price, stock) VALUES
('shirt', 20.99, 22),
('jacket', 33.89, 33),
('shoes', 29.90, 3),
('sandal', 10.80, 2);
GO