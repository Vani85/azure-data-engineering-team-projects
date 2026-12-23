-- SCD Type 1 checks for the five banking tables.
-- Expect zero rows from each duplicate or missing-hash query.

SELECT 'Customers' AS table_name, customer_id AS business_key, COUNT(*) AS row_count
FROM dbo.Customers
GROUP BY customer_id
HAVING COUNT(*) <> 1;

SELECT 'Accounts' AS table_name, account_id AS business_key, COUNT(*) AS row_count
FROM dbo.Accounts
GROUP BY account_id
HAVING COUNT(*) <> 1;

SELECT 'Loans' AS table_name, loan_id AS business_key, COUNT(*) AS row_count
FROM dbo.Loans
GROUP BY loan_id
HAVING COUNT(*) <> 1;

SELECT 'LoanPayments' AS table_name, payment_id AS business_key, COUNT(*) AS row_count
FROM dbo.LoanPayments
GROUP BY payment_id
HAVING COUNT(*) <> 1;

SELECT 'Transactions' AS table_name, transaction_id AS business_key, COUNT(*) AS row_count
FROM dbo.Transactions
GROUP BY transaction_id
HAVING COUNT(*) <> 1;

SELECT 'Customers' AS table_name, customer_id AS business_key
FROM dbo.Customers
WHERE hash IS NULL
UNION ALL
SELECT 'Accounts', account_id
FROM dbo.Accounts
WHERE hash IS NULL
UNION ALL
SELECT 'Loans', loan_id
FROM dbo.Loans
WHERE hash IS NULL
UNION ALL
SELECT 'LoanPayments', payment_id
FROM dbo.LoanPayments
WHERE hash IS NULL
UNION ALL
SELECT 'Transactions', transaction_id
FROM dbo.Transactions
WHERE hash IS NULL;
