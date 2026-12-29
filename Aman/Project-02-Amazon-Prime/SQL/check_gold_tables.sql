-- Databricks SQL checks for the Amazon Prime gold tables.
-- Replace your_catalog before running.
-- Run after pipeline amazon_pl, or after both notebooks.
-- SampleData/amazon_prime_titles.csv has 5 rows: 2 movies, 1 TV show, 1 missing title, 1 duplicate show_id.

-- Sample counts after the first successful load. Expect the listed values.
SELECT COUNT(*) AS movie_gold_rows FROM your_catalog.default.movies_gold;          -- expect 2
SELECT COUNT(*) AS tv_gold_rows FROM your_catalog.default.tv_shows_gold;           -- expect 1
SELECT COUNT(*) AS quarantine_rows FROM your_catalog.default.quarantine_silver;    -- expect 1

-- Duplicate movie keys. SCD Type 1 keeps one current row per show_id.
SELECT show_id, COUNT(*) AS row_count
FROM your_catalog.default.movies_gold
GROUP BY show_id
HAVING COUNT(*) <> 1;

-- Duplicate TV show keys.
SELECT show_id, COUNT(*) AS row_count
FROM your_catalog.default.tv_shows_gold
GROUP BY show_id
HAVING COUNT(*) <> 1;

-- Gold rows missing the change-detection hash.
SELECT show_id
FROM your_catalog.default.movies_gold
WHERE hash_value IS NULL;

SELECT show_id
FROM your_catalog.default.tv_shows_gold
WHERE hash_value IS NULL;

-- Inserted rows should have created audit values.
SELECT show_id
FROM your_catalog.default.movies_gold
WHERE created_at IS NULL
   OR created_by IS NULL;

SELECT show_id
FROM your_catalog.default.tv_shows_gold
WHERE created_at IS NULL
   OR created_by IS NULL;

-- Sample keys from SampleData/amazon_prime_titles.csv.
-- Expect one movies_gold row for s1 with rating 13+ and duration_minutes 102.
SELECT show_id, title, rating, duration_minutes, hash_value, created_at, created_by, updated_at, updated_by
FROM your_catalog.default.movies_gold
WHERE show_id = 's1';

-- Expect one tv_shows_gold row for s2 with rating 16+ and season_count 2.
SELECT show_id, title, rating, season_count, hash_value, created_at, created_by, updated_at, updated_by
FROM your_catalog.default.tv_shows_gold
WHERE show_id = 's2';

-- Quarantine should hold the missing-title sample row s4.
SELECT show_id, title, type, release_year
FROM your_catalog.default.quarantine_silver
WHERE show_id = 's4'
   OR title IS NULL
   OR TRIM(title) = '';

-- Analysis tables published by the gold notebook. Each query should return rows.
SELECT * FROM your_catalog.default.gold_type_summary;
SELECT * FROM your_catalog.default.vw_type_summary;
