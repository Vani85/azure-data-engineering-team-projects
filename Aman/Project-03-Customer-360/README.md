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
5. Download yellow taxi parquet files for January, February, March, and April from the TLC page. Upload them to the `triprecord` container. SampleData/yellow_taxi_sample.csv is a small column sample only.
6. Open the linked services and replace the placeholder storage URL, SQL server, database, and user. Store secrets in the training environment. Do not commit passwords or keys.
7. Import the files under Synapse/. Keep the exported names.
8. Import Notebooks/01_flatten_api_json.ipynb as `01_flatten_api_json` and Notebooks/03_trip_record.ipynb as `03_trip_record`.
9. Give the workspace identity permission to read and write the training storage account.

## How to run
### Customer 360
1. Run pipeline `customer360_pl` with the training `storage_account` and `container`.
2. Confirm JSON files exist under `restapidata/raw/users`, `posts`, `comments`, and `todos`.
3. Confirm parquet folders exist under `restapidata/curated/`.
4. Confirm dbo.Customers, dbo.Posts, dbo.Comments, and dbo.Todos have rows.
5. Add one new metadata row only if you also add a matching SQL table. The current metadata file lists the four JSONPlaceholder endpoints.

The child pipelines can also be run by hand: `api_to_lake_pl`, then the flatten notebook, then `lake_to_sql_pl`.

### Published copy pipeline
1. Run pipeline `cust_api_pl`.
2. `cprawdata` copies JSONPlaceholder `/users` into `restapidata/users`.
3. `cpdbdata` waits for that copy, then upserts the parquet into `dbo.ApiUsers`.

### Yellow taxi
1. Upload the yellow taxi parquet files into the `triprecord` container.
2. Run notebook `03_trip_record` after setting the `storage_account` widget.
3. Confirm Delta files exist under `triprecord/delta_table/` with `pickup_year` and `pickup_month` partitions.
4. Run Synapse/sqlscript/trip_script.json, or SQL/serverless_taxi_view.sql, after replacing `yourstorageaccount`.
5. Connect Power BI using PowerBI/README.md.

## Expected result
A full JSONPlaceholder load writes:
- dbo.Customers: 10 rows
- dbo.Posts: 100 rows
- dbo.Comments: 500 rows
- dbo.Todos: 200 rows

A reload upserts on `id` and does not add a second row for the same key.

`cust_api_pl` loads 10 rows into `dbo.ApiUsers` from `/users`.

The trip notebook writes one Delta table partitioned by `pickup_year` and `pickup_month`. `dbo.vw_YellowTaxi` reads `triprecord/delta_table`.

## Validation
Run SQL/check_customer360.sql. Expect the four table counts above, zero duplicate `id` rows, and customer 1.

Run SQL/check_taxi_view.sql after the view is created. Expect four month groups for the loaded year.

Actual result: Pending.

## File map
The published Synapse copy pipeline, datasets, linked services, integration runtime, credential, and SQL script now live in this folder. `cust_api_pl` copies `/users` to ADLS and then upserts `dbo.ApiUsers`.

| Path | What it is |
| --- | --- |
| SampleData/metadata_endpoints.json | Endpoint, lake folder, SQL table, and expected row counts |
| SampleData/users_sample.json | First 3 `/users` records |
| SampleData/posts_sample.json | First 5 `/posts` records |
| SampleData/comments_sample.json | First 5 `/comments` records |
| SampleData/todos_sample.json | First 5 `/todos` records |
| SampleData/yellow_taxi_sample.csv | Small yellow-taxi column sample |
| Synapse/pipeline/cust_api_pl.json | Published copy activities: REST `/users` to ADLS, then parquet upsert to `dbo.ApiUsers` |
| Synapse/pipeline/api_to_lake_pl.json | Lookup metadata and copy each REST endpoint to raw JSON |
| Synapse/pipeline/lake_to_sql_pl.json | Lookup metadata and upsert each curated parquet folder to SQL |
| Synapse/pipeline/customer360_pl.json | REST to lake, flatten notebook, then lake to SQL |
| Synapse/dataset/ | Metadata, REST, raw JSON, curated parquet, and SQL datasets |
| Synapse/linkedService/ | REST, ADLS, Azure SQL, and workspace storage placeholders |
| Synapse/integrationRuntime/AutoResolveIntegrationRuntime.json | Integration runtime used by the copy activities |
| Synapse/credential/WorkspaceSystemIdentity.json | Workspace managed identity credential |
| Synapse/sqlscript/trip_script.json | Serverless SQL external data source and `dbo.vw_YellowTaxi` |
| Notebooks/01_flatten_api_json.ipynb | Flatten nested `/users` fields and write curated parquet |
| Notebooks/03_trip_record.ipynb | Read yellow parquet and write Delta partitioned by pickup year and month |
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
