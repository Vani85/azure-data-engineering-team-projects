# Customer 360 data integration

## Goal
Ingest JSONPlaceholder REST endpoints with one metadata-driven Synapse pipeline, land the files in ADLS Gen2, load Azure SQL, then build a yellow-taxi Delta table for serverless SQL and Power BI.

## Status
The folder contains the metadata file, Synapse pipeline exports, flatten and taxi notebooks, SQL scripts, sample payloads, and Power BI connection notes. End-to-end execution in a training workspace is pending. Storage, SQL, and notebook values are placeholders.

## Tools and inputs
Azure Synapse Analytics, ADLS Gen2, serverless SQL pool, Azure SQL Database, and Power BI.

REST source:
- https://jsonplaceholder.typicode.com/

Taxi source:
- https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page

Architecture: Documentation/architecture.png

Customer 360 mapping used in this project:
- `/users` -> customers
- `/posts` -> online activity
- `/comments` -> customer service
- `/todos` -> loyalty tasks

## Setup
1. Create a training Synapse workspace, ADLS Gen2 account, and Azure SQL database.
2. Create containers `restapidata` and `triprecord`.
3. Upload SampleData/metadata_endpoints.json to `restapidata/config/metadata_endpoints.json`.
4. Run SQL/create_tables.sql in the Azure SQL database.
5. Download yellow taxi parquet files for January, February, March, and April from the TLC page. Upload them to `triprecord/raw/yellow/`. SampleData/yellow_taxi_sample.csv is a small column sample only.
6. Open the linked services and replace the placeholder storage URL, SQL server, database, and user. Store secrets in the training environment. Do not commit passwords or keys.
7. Import the files under Synapse/. Keep the exported names.
8. Import Notebooks/01_flatten_api_json.ipynb as `01_flatten_api_json` and Notebooks/02_yellow_taxi_delta.ipynb as `02_yellow_taxi_delta`.
9. Give the workspace identity permission to read and write the training storage account.

## How to run
### Customer 360
1. Run pipeline `customer360_pl` with the training `storage_account` and `container`.
2. Confirm JSON files exist under `restapidata/raw/users`, `posts`, `comments`, and `todos`.
3. Confirm parquet folders exist under `restapidata/curated/`.
4. Confirm dbo.Customers, dbo.Posts, dbo.Comments, and dbo.Todos have rows.
5. Add one new metadata row only if you also add a matching SQL table. The current metadata file lists the four JSONPlaceholder endpoints.

The child pipelines can also be run by hand: `api_to_lake_pl`, then the flatten notebook, then `lake_to_sql_pl`.

### Yellow taxi
1. Run notebook `02_yellow_taxi_delta` with the training storage account, container `triprecord`, and trip year.
2. Confirm Delta files exist under `triprecord/delta_table/` with `trip_year` and `trip_month` partitions.
3. Run SQL/serverless_taxi_view.sql in the serverless SQL pool after replacing `yourstorageaccount`.
4. Connect Power BI using PowerBI/README.md.

## Expected result
A full JSONPlaceholder load writes:
- dbo.Customers: 10 rows
- dbo.Posts: 100 rows
- dbo.Comments: 500 rows
- dbo.Todos: 200 rows

A reload upserts on `id` and does not add a second row for the same key.

The taxi notebook writes one Delta table partitioned by `trip_year` and `trip_month`. `dbo.vw_YellowTaxi` returns January through April rows for the chosen year.

## Validation
Run SQL/check_customer360.sql. Expect the four table counts above, zero duplicate `id` rows, and customer 1.

Run SQL/check_taxi_view.sql after the view is created. Expect four month groups for the loaded year.

Actual result: Pending.

## File map
The original Synapse export at the Aman folder root copied `/users` and loaded a `todos` parquet folder. This project folder replaces that with one metadata-driven framework. Documentation/original-cust_api_pl.json keeps the earlier pipeline.

| Path | What it is |
| --- | --- |
| SampleData/metadata_endpoints.json | Endpoint, lake folder, SQL table, and expected row counts |
| SampleData/users_sample.json | First 3 `/users` records |
| SampleData/posts_sample.json | First 5 `/posts` records |
| SampleData/comments_sample.json | First 5 `/comments` records |
| SampleData/todos_sample.json | First 5 `/todos` records |
| SampleData/yellow_taxi_sample.csv | Small yellow-taxi column sample |
| Synapse/pipeline/api_to_lake_pl.json | Lookup metadata and copy each REST endpoint to raw JSON |
| Synapse/pipeline/lake_to_sql_pl.json | Lookup metadata and upsert each curated parquet folder to SQL |
| Synapse/pipeline/customer360_pl.json | REST to lake, flatten notebook, then lake to SQL |
| Synapse/dataset/ | Metadata, REST, raw JSON, curated parquet, and SQL datasets |
| Synapse/linkedService/ | REST, ADLS, and Azure SQL placeholders |
| Notebooks/01_flatten_api_json.ipynb | Flatten nested `/users` fields and write curated parquet |
| Notebooks/02_yellow_taxi_delta.ipynb | Read yellow parquet and write partitioned Delta |
| SQL/create_tables.sql | Create the four Azure SQL tables |
| SQL/check_customer360.sql | Count, duplicate, and sample-key checks |
| SQL/serverless_taxi_view.sql | External data source and `dbo.vw_YellowTaxi` |
| SQL/check_taxi_view.sql | Month counts from the taxi view |
| PowerBI/README.md | Power BI connection and suggested visuals |
| Documentation/project-walkthrough.md | Step-by-step notes |
| Documentation/architecture.png | Pipeline diagram |
| Documentation/original-bootcamp-brief.md | Project brief used for this folder |

This export has no trigger folder.

## Owner
Aman
