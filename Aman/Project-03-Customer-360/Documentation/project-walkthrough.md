# Project walkthrough: Customer 360 data integration

Bootcamp Project 3

Use the project README for the current GitHub submission. Connection values, notebook names, and storage paths are placeholders.

## What this project is

This project has two parts.

Part 1 builds a metadata-driven ingestion framework. One Synapse pipeline reads `metadata_endpoints.json`, copies each REST endpoint to ADLS, flattens the JSON, and upserts Azure SQL tables.

Part 2 loads NYC yellow taxi parquet files for January through April, writes a Delta table partitioned by year and month, creates a serverless SQL view, and feeds Power BI.

## Requirements

- Ingest multiple REST endpoints with one reusable pipeline.
- Land raw files in ADLS Gen2.
- Load ADLS files into Azure SQL through metadata.
- Download yellow taxi parquet for January through April.
- Convert those files to Delta partitioned by year and month.
- Create an external data source and a view on the Delta table.
- Connect Power BI to that view.

## Architecture

See Documentation/architecture.png.

```
JSONPlaceholder
    -> api_to_lake_pl
    -> ADLS raw JSON
    -> flatten notebook
    -> ADLS curated parquet
    -> lake_to_sql_pl
    -> Azure SQL

TLC yellow parquet
    -> ADLS triprecord container
    -> 03_trip_record
    -> ADLS delta_table partitioned by pickup_year and pickup_month
    -> serverless SQL view
    -> Power BI

Published copy pipeline `cust_api_pl`:
    JSONPlaceholder /users
    -> restapidata/users parquet
    -> dbo.ApiUsers
```

## How the pieces fit together

- `metadata_endpoints.json` is the only list of APIs. A new endpoint is a new metadata row plus a matching SQL table.
- `api_to_lake_pl` looks up that file and copies each `relative_url` to `raw/{lake_folder}/{lake_folder}.json`.
- The flatten notebook writes parquet because `/users` contains nested address and company objects.
- `lake_to_sql_pl` upserts each curated folder into the SQL table named in metadata, using key `id`.
- `customer360_pl` runs those three steps in order.
- `cust_api_pl` is the published copy pipeline. `cprawdata` lands `/users` parquet. `cpdbdata` runs after that copy and upserts `dbo.ApiUsers` on `id`.
- The trip notebook reads the `triprecord` container, adds `pickup_year` and `pickup_month`, and writes Delta partitioned by those columns.
- Serverless SQL reads the Delta folder through `OPENROWSET`.
- Power BI reads `dbo.vw_YellowTaxi`.

## How to run

### 1. Prepare storage and SQL

Create containers `restapidata` and `triprecord`. Upload the metadata file to `restapidata/config/`. Run `SQL/create_tables.sql`. Upload the yellow taxi parquet files into the `triprecord` container.

TLC download page:

https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page

The monthly files are named like `yellow_tripdata_2024-01.parquet`. Use one year for all four months.

### 2. Run `customer360_pl`

1. Lookup reads the metadata array.
2. ForEach copies `/users`, `/posts`, `/comments`, and `/todos`.
3. The flatten notebook writes curated parquet.
4. ForEach upserts Customers, Posts, Comments, and Todos.

Expected SQL counts after a full load: 10, 100, 500, 200.

### 3. Run `cust_api_pl`

The integration runtime is `AutoResolveIntegrationRuntime`. The first copy activity reads `restresource` with relative URL `users` and writes parquet through `restapiparquet`. The second copy activity reads that `users` folder through `dbparquet` and upserts `dbo.ApiUsers`.

### 4. Run the trip notebook

Set the `storage_account` widget in `Notebooks/03_trip_record.ipynb`. The notebook lists the container, reads parquet, adds `pickup_year` and `pickup_month`, and writes `triprecord/delta_table`.

### 5. Create the serverless view

Run `SQL/serverless_taxi_view.sql` after replacing `yourstorageaccount`. Then run `SQL/check_taxi_view.sql`.

### 6. Build the Power BI report

Follow PowerBI/README.md. Use month, fare, payment type, and trip count visuals.

## Expected outputs

| Stage | Output |
| --- | --- |
| Raw API | JSON files for users, posts, comments, and todos |
| Curated API | Parquet folders for the same four endpoints |
| Azure SQL | 10 customers, 100 posts, 500 comments, 200 todos |
| Taxi raw | Four monthly yellow parquet files |
| Taxi Delta | `delta_table` partitioned by year and month |
| Serverless SQL | `dbo.vw_YellowTaxi` |
| Power BI | Report on the taxi view |

## Short explanation

This project loads Customer 360 REST data with one metadata-driven Synapse pipeline and loads yellow taxi trips into a partitioned Delta table for serverless SQL and Power BI. New API endpoints are added in `metadata_endpoints.json`. The taxi report reads `dbo.vw_YellowTaxi`.
