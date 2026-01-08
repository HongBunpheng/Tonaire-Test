CREATE DATABASE ProductDB;
GO

USE ProductDB;
GO

CREATE TABLE users
(
    id INT IDENTITY PRIMARY KEY,
    email NVARCHAR(150) NOT NULL UNIQUE,
    password NVARCHAR(255) NOT NULL,
    otp NVARCHAR(10),
    otp_expired_at DATETIME,
    created_at DATETIME DEFAULT GETDATE()
);

CREATE TABLE categories
(
    id INT IDENTITY PRIMARY KEY,
    name NVARCHAR(100) NOT NULL,
    description NVARCHAR(255)
);

CREATE TABLE products
(
    id INT IDENTITY PRIMARY KEY,
    name NVARCHAR(100) NOT NULL,
    description NVARCHAR(255),
    price DECIMAL(10,2) NOT NULL,
    category_id INT NOT NULL,
    image_url NVARCHAR(255),
    created_at DATETIME DEFAULT GETDATE(),

    CONSTRAINT fk_product_category
        FOREIGN KEY (category_id)
        REFERENCES categories(id)
        ON DELETE CASCADE
);

INSERT INTO users (email, password)
VALUES ('test@mail.com', '$2b$10$hashedpasswordexample');

INSERT INTO categories (name)
VALUES (N'ភេសជ្ជៈ'), (N'សម្លៀកបំពាក់');

INSERT INTO products (name, price, category_id)
VALUES (N'កាហ្វេ', 2.50, 1);

