-- =============================================================
-- Validation queries: run these and screenshot the results
-- =============================================================

-- 1. INITIAL LOAD (after the first full pipeline run)
--    Expected: 88 rows, total balance 291231.00
SELECT COUNT(*)      AS row_count,
       SUM(balance)  AS total_balance
FROM dbo.customer_accounts;

-- 2. Every row has a 64-character hash (expected: 88, 88)
SELECT COUNT(*) AS rows_total,
       SUM(CASE WHEN LEN(row_hash) = 64 THEN 1 ELSE 0 END) AS rows_with_hash
FROM dbo.customer_accounts;

-- 3. No duplicate keys (expected: no rows returned)
SELECT account_id, COUNT(*) AS copies
FROM dbo.customer_accounts
GROUP BY account_id
HAVING COUNT(*) > 1;

-- 4. Note the load time of every row before any rerun
SELECT MIN(last_updated) AS first_load_time, MAX(last_updated) AS latest_change
FROM dbo.customer_accounts;

-- ---- HASH CHECK: rerun Pl0_Master WITHOUT changing any file ----
-- Expected: Monitor shows 0 rows written by sinkSql,
-- and query 4 returns the same times as before (nothing was rewritten).

-- 5. BEFORE the upsert test: the record we will change
--    Expected: account 1, Christopher Ward, balance 1000.50
SELECT account_id, customer_id, full_name, balance, row_hash, last_updated
FROM dbo.customer_accounts
WHERE account_id = 1;

-- 6. BEFORE: the new record should not exist yet (expected: no rows)
SELECT * FROM dbo.customer_accounts WHERE account_id = 101;

-- ---- upload data/test/accounts.csv to the backend container, rerun Pl0_Master ----
-- Expected: Monitor shows 2 rows written by sinkSql (1 update + 1 insert)

-- 7. AFTER: updated record (SCD-1 overwrite)
--    Expected: balance 99999.99, a different row_hash, a newer last_updated
SELECT account_id, customer_id, full_name, balance, row_hash, last_updated
FROM dbo.customer_accounts
WHERE account_id = 1;

-- 8. AFTER: inserted record
--    Expected: account 101, customer 50 (Evelyn Barnes), Savings, 5000.00
SELECT account_id, customer_id, full_name, account_type, balance, last_updated
FROM dbo.customer_accounts
WHERE account_id = 101;

-- 9. AFTER: count went up by exactly 1
--    Expected: 89 rows, total balance 395230.49
SELECT COUNT(*) AS row_count, SUM(balance) AS total_balance
FROM dbo.customer_accounts;

-- 10. AFTER: only 2 rows have the new timestamp (expected: account_id 1 and 101)
SELECT account_id, full_name, last_updated
FROM dbo.customer_accounts
WHERE last_updated = (SELECT MAX(last_updated) FROM dbo.customer_accounts);

-- 11. Balance by account type (optional summary)
SELECT account_type,
       COUNT(*)              AS accounts,
       SUM(balance)          AS total_balance,
       CAST(AVG(balance) AS DECIMAL(18,2)) AS avg_balance
FROM dbo.customer_accounts
GROUP BY account_type
ORDER BY total_balance DESC;
