-- Training tables for Project-01-ADF-Banking.
-- SCD Type 1: one current row per business key.

CREATE TABLE dbo.Customers (
    customer_id INT NOT NULL PRIMARY KEY,
    first_name VARCHAR(100) NULL,
    last_name VARCHAR(100) NULL,
    address VARCHAR(200) NULL,
    city VARCHAR(100) NULL,
    state CHAR(2) NULL,
    zip VARCHAR(20) NULL,
    hash BIGINT NULL,
    created_at DATETIME2(0) NULL,
    created_by VARCHAR(50) NULL,
    updated_at DATETIME2(0) NULL,
    updated_by VARCHAR(50) NULL
);

CREATE TABLE dbo.Accounts (
    account_id INT NOT NULL PRIMARY KEY,
    customer_id INT NULL,
    account_type VARCHAR(50) NULL,
    balance FLOAT NULL,
    hash BIGINT NULL,
    created_at DATETIME2(0) NULL,
    created_by VARCHAR(50) NULL,
    updated_at DATETIME2(0) NULL,
    updated_by VARCHAR(50) NULL
);

CREATE TABLE dbo.Loans (
    loan_id INT NOT NULL PRIMARY KEY,
    customer_id INT NULL,
    loan_amount FLOAT NULL,
    interest_rate FLOAT NULL,
    loan_term INT NULL,
    hash BIGINT NULL,
    created_at DATETIME2(0) NULL,
    created_by VARCHAR(50) NULL,
    updated_at DATETIME2(0) NULL,
    updated_by VARCHAR(50) NULL
);

CREATE TABLE dbo.LoanPayments (
    payment_id INT NOT NULL PRIMARY KEY,
    loan_id INT NULL,
    payment_date DATE NULL,
    payment_amount FLOAT NULL,
    hash BIGINT NULL,
    created_at DATETIME2(0) NULL,
    created_by VARCHAR(50) NULL,
    updated_at DATETIME2(0) NULL,
    updated_by VARCHAR(50) NULL
);

CREATE TABLE dbo.Transactions (
    transaction_id INT NOT NULL PRIMARY KEY,
    account_id INT NULL,
    transaction_date DATE NULL,
    transaction_amount FLOAT NULL,
    transaction_type VARCHAR(50) NULL,
    hash BIGINT NULL,
    created_at DATETIME2(0) NULL,
    created_by VARCHAR(50) NULL,
    updated_at DATETIME2(0) NULL,
    updated_by VARCHAR(50) NULL
);
