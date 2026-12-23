-- SCD Type 1 check for dbo.Customers.
-- Expect zero rows from each query.

-- Duplicate customer keys. Type 1 keeps one current row per customer_id.
SELECT customer_id, COUNT(*) AS row_count
FROM dbo.Customers
GROUP BY customer_id
HAVING COUNT(*) <> 1;

-- Rows missing the change-detection hash.
SELECT customer_id
FROM dbo.Customers
WHERE hash IS NULL;

-- Inserted rows should have created audit values.
SELECT customer_id
FROM dbo.Customers
WHERE created_at IS NULL
   OR created_by IS NULL;

-- Sample key from SampleData/customers.csv.
SELECT customer_id, first_name, last_name, city, hash, created_at, created_by, updated_at, updated_by
FROM dbo.Customers
WHERE customer_id = 1;
