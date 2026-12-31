-- Customer 360 checks after customer360_pl.
-- JSONPlaceholder full load counts: Customers 10, Posts 100, Comments 500, Todos 200.

SELECT 'ApiUsers' AS table_name, COUNT(*) AS row_count FROM dbo.ApiUsers;   -- expect 10 after cust_api_pl
SELECT 'Customers' AS table_name, COUNT(*) AS row_count FROM dbo.Customers; -- expect 10
SELECT 'Posts' AS table_name, COUNT(*) AS row_count FROM dbo.Posts;         -- expect 100
SELECT 'Comments' AS table_name, COUNT(*) AS row_count FROM dbo.Comments;   -- expect 500
SELECT 'Todos' AS table_name, COUNT(*) AS row_count FROM dbo.Todos;         -- expect 200

SELECT id, COUNT(*) AS row_count FROM dbo.Customers GROUP BY id HAVING COUNT(*) <> 1;
SELECT id, COUNT(*) AS row_count FROM dbo.Posts GROUP BY id HAVING COUNT(*) <> 1;
SELECT id, COUNT(*) AS row_count FROM dbo.Comments GROUP BY id HAVING COUNT(*) <> 1;
SELECT id, COUNT(*) AS row_count FROM dbo.Todos GROUP BY id HAVING COUNT(*) <> 1;

-- Sample customer from /users.
SELECT id, name, username, email, city, company_name
FROM dbo.Customers
WHERE id = 1;

-- Posts and todos for customer 1, comments for post 1.
SELECT COUNT(*) AS customer_1_posts FROM dbo.Posts WHERE user_id = 1;
SELECT COUNT(*) AS customer_1_todos FROM dbo.Todos WHERE user_id = 1;
SELECT COUNT(*) AS post_1_comments FROM dbo.Comments WHERE post_id = 1;
