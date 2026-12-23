-- =====================================================
-- STEP 1: DROP EXISTING TABLES
-- =====================================================

DROP TABLE IF EXISTS dbo.RejectedTransactions;
DROP TABLE IF EXISTS dbo.RejectedLoans;
DROP TABLE IF EXISTS dbo.RejectedLoanPayments;
DROP TABLE IF EXISTS dbo.RejectedAccounts;
DROP TABLE IF EXISTS dbo.RejectedCustomers;

DROP TABLE IF EXISTS dbo.Transactions;
DROP TABLE IF EXISTS dbo.Loans;
DROP TABLE IF EXISTS dbo.LoanPayments;
DROP TABLE IF EXISTS dbo.Accounts;
DROP TABLE IF EXISTS dbo.Customers;


-- =====================================================
-- STEP 2: CREATE  TABLES
-- =====================================================

CREATE TABLE dbo.Customers (
    customer_id INT NOT NULL PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    address VARCHAR(255),
    city VARCHAR(50),
    state CHAR(2),
    zip VARCHAR(7),
    hash BIGINT,

    created_at DATETIME2(0) NOT NULL ,
    created_by VARCHAR(50) NOT NULL ,
    updated_at DATETIME2(0) NULL,
    updated_by VARCHAR(50) NULL
);

CREATE TABLE dbo.Accounts (
    account_id INT NOT NULL PRIMARY KEY,
    customer_id INT,
    account_type VARCHAR(50),
    balance FLOAT,
    hash BIGINT,

    created_at DATETIME2(0) NOT NULL ,
    created_by VARCHAR(50) NOT NULL ,
    updated_at DATETIME2(0) NULL,
    updated_by VARCHAR(50) NULL
);

CREATE TABLE dbo.LoanPayments (
    payment_id INT NOT NULL PRIMARY KEY,
    loan_id INT,
    payment_date DATE,
    payment_amount FLOAT,
    hash BIGINT,

    created_at DATETIME2(0) NOT NULL ,
    created_by VARCHAR(50) NOT NULL ,
    updated_at DATETIME2(0) NULL,
    updated_by VARCHAR(50) NULL
);

CREATE TABLE dbo.Loans (
    loan_id INT NOT NULL PRIMARY KEY,
    customer_id INT,
    loan_amount FLOAT,
    interest_rate FLOAT,
    loan_term INT,
    hash BIGINT,

    created_at DATETIME2(0) NOT NULL ,
    created_by VARCHAR(50) NOT NULL ,
    updated_at DATETIME2(0) NULL,
    updated_by VARCHAR(50) NULL
);

CREATE TABLE dbo.Transactions (
    transaction_id INT NOT NULL PRIMARY KEY,
    account_id INT,
    transaction_date DATE,
    transaction_amount FLOAT,
    transaction_type VARCHAR(50),
    hash BIGINT,

    created_at DATETIME2(0) NOT NULL ,
    created_by VARCHAR(50) NOT NULL ,
    updated_at DATETIME2(0) NULL,
    updated_by VARCHAR(50) NULL
);


-- =====================================================
-- STEP 3: CREATE REJECTED TABLES
-- =====================================================

CREATE TABLE dbo.RejectedCustomers (
    customer_id INT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    address VARCHAR(255),
    city VARCHAR(50),
    state CHAR(2),
    zip VARCHAR(7),
    rejection_reason VARCHAR(255),

    created_at DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    created_by VARCHAR(50) NOT NULL DEFAULT 'ADF_PIPELINE',
    updated_at DATETIME2(0) NULL,
    updated_by VARCHAR(50) NULL
);

CREATE TABLE dbo.RejectedAccounts (
    account_id INT,
    customer_id INT,
    account_type VARCHAR(50),
    balance FLOAT,
    rejection_reason VARCHAR(255),

    created_at DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    created_by VARCHAR(50) NOT NULL DEFAULT 'ADF_PIPELINE',
    updated_at DATETIME2(0) NULL,
    updated_by VARCHAR(50) NULL
);

CREATE TABLE dbo.RejectedLoanPayments (
    payment_id INT,
    loan_id INT,
    payment_date DATE,
    payment_amount FLOAT,
    rejection_reason VARCHAR(255),

    created_at DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    created_by VARCHAR(50) NOT NULL DEFAULT 'ADF_PIPELINE',
    updated_at DATETIME2(0) NULL,
    updated_by VARCHAR(50) NULL
);

CREATE TABLE dbo.RejectedLoans (
    loan_id INT,
    customer_id INT,
    loan_amount FLOAT,
    interest_rate FLOAT,
    loan_term INT,
    rejection_reason VARCHAR(255),

    created_at DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    created_by VARCHAR(50) NOT NULL DEFAULT 'ADF_PIPELINE',
    updated_at DATETIME2(0) NULL,
    updated_by VARCHAR(50) NULL
);

CREATE TABLE dbo.RejectedTransactions (
    transaction_id INT,
    account_id INT,
    transaction_date DATE,
    transaction_amount FLOAT,
    transaction_type VARCHAR(50),
    rejection_reason VARCHAR(255),

    created_at DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    created_by VARCHAR(50) NOT NULL DEFAULT 'ADF_PIPELINE',
    updated_at DATETIME2(0) NULL,
    updated_by VARCHAR(50) NULL
);


-- =====================================================
-- STEP 4: VERIFY TABLE CREATION
-- =====================================================

SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

SELECT * FROM Customers
SELECT * FROM Accounts
SELECT * FROM LoanPayments
SELECT * FROM Loans
SELECT * FROM Transactions
