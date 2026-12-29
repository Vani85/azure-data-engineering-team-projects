# Project walkthrough: Amazon Prime titles

Bootcamp Project 2

Use the project README for the current GitHub submission. This walkthrough explains the project steps and how the pieces fit together. Connection values, notebook paths, and catalog names are placeholders.

## What this project is

This is a data engineering pipeline for Amazon Prime titles. Azure Data Factory copies `amazon_prime_titles.csv` into bronze parquet, then runs the Databricks silver and gold notebooks. The notebooks clean the rows, split movies and TV shows, and load gold tables with SCD Type 1.

## Requirements

- Copy `amazon_prime_titles.csv` into bronze storage.
- Read bronze parquet in Databricks.
- Cast dates, years, and duration values.
- Keep bad rows aside in a quarantine table.
- Keep one row per `show_id`.
- Fill missing non-critical values.
- Split movies and TV shows.
- Insert new gold keys and update changed gold rows.
- Publish analysis tables and views.

## Architecture

1. **Source.** `rawdata/amazon_prime_titles.csv`.
2. **Bronze.** Pipeline `amazon_pl` copies the CSV to parquet in `amazonprimedata/bronze`.
3. **Silver.** `01_silver_amazon_prime` reads bronze, quarantines bad rows, removes duplicate `show_id` values, and writes movie and TV silver tables.
4. **Gold.** `02_gold_amazon_prime` merges silver into gold with SCD Type 1, then publishes analysis tables from silver.

```
amazon_prime_titles.csv
      |
      v
ADF copy activity
      |
      v
Bronze parquet
      |
      v
Silver notebook ---- quarantine_silver
      |
      +---- movies_silver
      +---- tv_shows_silver
      |
      v
Gold notebook
      |
      +---- movies_gold / tv_shows_gold
      +---- analysis tables and views
```

## How the pieces fit together

- The copy activity only lands bronze parquet. Cleaning happens in Databricks.
- The silver notebook decides which rows are valid and unique.
- Quarantine keeps rows with a missing or blank `show_id` or `title`, a missing `release_year`, and rows whose `type` is not `Movie` or `TV Show`.
- Duplicate `show_id` rows are dropped. They are not written to quarantine.
- The gold notebook hashes the current silver columns. A new `show_id` is inserted. A changed hash updates the existing key.
- Audit columns show whether a gold row was first loaded or later changed.
- The analysis cells read the silver tables.
- Pipeline parameters pass `storage_account`, `container`, `catalog`, and `schema` into the notebooks.

The published ADF export only copied the CSV. Documentation/original-amazon_pl.json keeps that copy-only pipeline. The pipeline in ADF/pipeline/amazon_pl.json adds the two notebook activities so one run completes the load.

## How to run

### 1. Prepare the training workspace

Upload the source CSV. Import the notebooks to `/Shared/Project-02-Amazon-Prime/`. Replace linked-service placeholders. Set `amazon_pl` parameters to the training storage account and catalog.

### 2. Run `amazon_pl`

The pipeline does three steps:

1. Copy `rawdata/amazon_prime_titles.csv` to parquet in `amazonprimedata/bronze`.
2. Run the silver notebook.
3. Run the gold notebook.

The source dataset is named `tvrawparquet`. The sink dataset is named `tvsilverparquet` and writes folder `bronze`.

Confirm parquet files exist in `amazonprimedata/bronze`.

### 3. Silver notebook

`Notebooks/01_silver_amazon_prime.ipynb` reads the widgets, lists the container, reads bronze parquet, and saves `{catalog}.{schema}.bronze_table`.

Silver then:

1. Casts `release_year` to integer, `date_added` with format `MMMM d, yyyy`, and the number at the start of `duration`.
2. Marks a row bad when `show_id` or `title` is missing or blank, when `release_year` is missing, or when `type` is not `Movie` or `TV Show`.
3. Keeps one row per `show_id`, ordered by `date_added` descending and `title`.
4. Fills missing director, cast, country, rating, listed_in, and description with `Unknown`.
5. Sets `is_adult` for ratings `16+`, `18+`, `TV-MA`, `R`, `NC-17`, `AGES_16_`, and `AGES_18_`.
6. Writes movies to `movies_silver` with `duration_minutes`, TV shows to `tv_shows_silver` with `season_count`, and bad rows to `quarantine_silver`.
7. Prints bronze, bad, duplicate, movie, and TV show counts.

For SampleData/amazon_prime_titles.csv the printed counts should be:

```
bronze: 5 bad: 1 duplicates: 1 movies: 2 tv shows: 1
```

### 4. Gold notebook

`Notebooks/02_gold_amazon_prime.ipynb` reads the catalog widgets.

`scd_type1` reads a silver table, hashes the business columns with `crc32`, creates the gold table on the first run, inserts new `show_id` values, and updates a matched row when the hash changed. Inserts set `created_at` and `created_by`. Updates set `updated_at` and `updated_by`.

The notebook runs that function for movies and TV shows, then publishes:

- `gold_type_summary` and `vw_type_summary`
- `gold_top_longest` and `vw_top_longest`
- `gold_rating_duration_stats` and `vw_rating_duration_stats`
- `gold_adult_summary` and `vw_adult_summary`
- `gold_country_breakdown` and `vw_country_breakdown`
- `gold_country_13_plus` and `vw_country_13_plus`
- `gold_country_16_plus` and `vw_country_16_plus`
- `gold_tv_growth_yearly` and `vw_tv_growth_yearly`
- `gold_tv_growth_monthly` and `vw_tv_growth_monthly`

After the first sample load, `movies_gold` should have 2 rows and `tv_shows_gold` should have 1 row.

### 5. Prove insert and update

1. Change `s1` so a hashed column changes, for example rating `13+` to `16+`.
2. Keep `show_id` `s1`.
3. Add one new movie `show_id`.
4. Run `amazon_pl` again.
5. Confirm the existing gold row was updated and has `updated_by = 'databricks'`.
6. Confirm the new gold row was inserted and has `created_by = 'databricks'`.
7. Run SQL/check_gold_tables.sql. Movie gold count is now 3 if one new movie was added.

## Expected outputs

| Stage | Output |
| --- | --- |
| Bronze | Parquet copy of the titles file |
| Silver movies | `movies_silver` with `duration_minutes` and `is_adult` |
| Silver TV shows | `tv_shows_silver` with `season_count` and `is_adult` |
| Quarantine | `quarantine_silver` with bad rows |
| Gold | One current row per `show_id` in `movies_gold` and `tv_shows_gold` |
| Analysis | Gold analysis tables and matching views |
| Sample first load | 2 movie gold rows, 1 TV gold row, 1 quarantine row |

## Short explanation

This project loads Amazon Prime titles with Azure Data Factory and Databricks. `amazon_pl` copies the CSV into bronze parquet, runs the silver notebook, and runs the gold notebook. The silver notebook casts columns, quarantines bad rows, keeps one row per `show_id`, and writes movie and TV silver tables. The gold notebook applies SCD Type 1 and publishes analysis tables. SampleData/amazon_prime_titles.csv is a fictional file a reviewer can use to check quarantine, duplicate removal, and the gold upsert.
