-- Customer 360 target tables for the JSONPlaceholder load.
-- Run in the training Azure SQL database before lake_to_sql_pl.

DROP TABLE IF EXISTS dbo.ApiUsers;
DROP TABLE IF EXISTS dbo.Todos;
DROP TABLE IF EXISTS dbo.Comments;
DROP TABLE IF EXISTS dbo.Posts;
DROP TABLE IF EXISTS dbo.Customers;

CREATE TABLE dbo.ApiUsers (
    id INT NOT NULL PRIMARY KEY,
    name VARCHAR(100) NULL,
    username VARCHAR(100) NULL,
    email VARCHAR(150) NULL,
    phone VARCHAR(100) NULL,
    website VARCHAR(100) NULL
);

CREATE TABLE dbo.Customers (
    id INT NOT NULL PRIMARY KEY,
    name VARCHAR(100) NULL,
    username VARCHAR(100) NULL,
    email VARCHAR(150) NULL,
    phone VARCHAR(50) NULL,
    website VARCHAR(100) NULL,
    street VARCHAR(100) NULL,
    suite VARCHAR(50) NULL,
    city VARCHAR(100) NULL,
    zipcode VARCHAR(20) NULL,
    lat VARCHAR(30) NULL,
    lng VARCHAR(30) NULL,
    company_name VARCHAR(100) NULL,
    company_catchphrase VARCHAR(200) NULL,
    company_bs VARCHAR(200) NULL
);

CREATE TABLE dbo.Posts (
    id INT NOT NULL PRIMARY KEY,
    user_id INT NULL,
    title VARCHAR(300) NULL,
    body VARCHAR(MAX) NULL
);

CREATE TABLE dbo.Comments (
    id INT NOT NULL PRIMARY KEY,
    post_id INT NULL,
    name VARCHAR(300) NULL,
    email VARCHAR(150) NULL,
    body VARCHAR(MAX) NULL
);

CREATE TABLE dbo.Todos (
    id INT NOT NULL PRIMARY KEY,
    user_id INT NULL,
    title VARCHAR(300) NULL,
    completed BIT NULL
);

SELECT TABLE_SCHEMA, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
