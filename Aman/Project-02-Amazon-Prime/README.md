# Amazon Prime titles load

## Goal
Copy the Amazon Prime titles file into Azure Data Lake Storage, clean movies and TV shows in Databricks, and keep one current gold row per `show_id` using SCD Type 1.

## Status
The folder contains the ADF copy objects, Databricks silver and gold notebooks, fictional sample data, and validation SQL. Pipeline `amazon_pl` copies bronze parquet, then runs the silver notebook, then the gold notebook. End-to-end execution from this repository is pending. Storage, catalog, workspace, and notebook-path values are placeholders.

## Tools and inputs
Azure Data Factory, Azure Data Lake Storage, Azure Databricks, and Amazon Prime title records.

Input file:
- SampleData/amazon_prime_titles.csv

The ADF source dataset `tvrawparquet` expects `amazon_prime_titles.csv` in the `rawdata` container. The copy activity writes parquet to the `bronze` folder in `amazonprimedata`.

Architecture: Documentation/project-walkthrough.md

## Setup
1. Create a training Azure Data Factory, ADLS Gen2 account, and Azure Databricks workspace.
2. Upload SampleData/amazon_prime_titles.csv to the `rawdata` container as `amazon_prime_titles.csv`. The sample file is fictional.
3. Open the linked services and replace the placeholder storage URL, Databricks workspace URL, and cluster id with training values. Store secrets in the training environment. Do not commit passwords, keys, or access tokens.
4. Import or publish the files under ADF/. Keep the exported dataset and linked-service names.
5. Import Notebooks/01_silver_amazon_prime.ipynb and Notebooks/02_gold_amazon_prime.ipynb into Databricks at:
   - `/Shared/Project-02-Amazon-Prime/01_silver_amazon_prime`
   - `/Shared/Project-02-Amazon-Prime/02_gold_amazon_prime`
6. Give the notebooks permission to read bronze and write the silver path in the training storage account.
7. When you run `amazon_pl`, set pipeline parameters `storage_account`, `container`, `catalog`, and `schema` to the training values.

## How to run
1. Run pipeline `amazon_pl` with the training parameters.
2. Confirm bronze parquet exists under `amazonprimedata/bronze`.
3. Confirm the silver notebook printed `bronze: 5 bad: 1 duplicates: 1 movies: 2 tv shows: 1`.
4. Confirm `movies_silver`, `tv_shows_silver`, and `quarantine_silver` exist.
5. Confirm `movies_gold` has 2 rows and `tv_shows_gold` has 1 row.
6. Confirm the analysis tables and views were published.
7. Change `s1` rating from `13+` to `16+`, keep `show_id` `s1`, and add one new movie `show_id`.
8. Run `amazon_pl` again.

The notebooks can also be run by hand after the copy activity. Set the notebook widgets first.

## Expected result
This project uses SCD Type 1. A changed title keeps one gold row, and the changed columns are updated. A new `show_id` is inserted. A reload of the same file does not add a second gold row for the same key.

Example with the sample file:
- First load: `movies_gold` has `s1` and `s3`. `tv_shows_gold` has `s2`. `quarantine_silver` has `s4`. The duplicate `s1` row is dropped in silver.
- `s1` starts with rating `13+`.
- After the rating changes to `16+`, `movies_gold` still has one row for `s1`, with rating `16+` and `updated_by = 'databricks'`.
- A new `show_id` is inserted with `created_by = 'databricks'`.

## Validation
Run SQL/check_gold_tables.sql in Databricks SQL after replacing `your_catalog`.

Expect:
- `movies_gold` count 2
- `tv_shows_gold` count 1
- `quarantine_silver` count 1
- zero rows from the duplicate-key, missing-hash, and missing-created-audit queries
- one `s1` row in `movies_gold`
- one `s2` row in `tv_shows_gold`
- rows in `gold_type_summary` and `vw_type_summary`

Actual result: Pending.

## File map
The copy activity, datasets, and linked services keep the published ADF names. Notebook activities were added to `amazon_pl` so one pipeline run completes bronze, silver, and gold. The original copy-only export is in Documentation/original-amazon_pl.json.

| Path | What it is |
| --- | --- |
| ADF/pipeline/amazon_pl.json | Copy to bronze, then silver notebook, then gold notebook |
| ADF/dataset/tvrawparquet.json | Source CSV dataset. The exported name says parquet; the dataset type is delimited text |
| ADF/dataset/tvsilverparquet.json | Bronze parquet sink. The exported name says silver; the folder path is `bronze` |
| ADF/linkedService/AzureDataLakeStorage1.json | ADLS connection placeholder |
| ADF/linkedService/AzureDatabricks1.json | Databricks connection placeholder |
| Notebooks/01_silver_amazon_prime.ipynb | Bronze read, type cleanup, quarantine, duplicate removal, movie and TV silver tables |
| Notebooks/02_gold_amazon_prime.ipynb | SCD Type 1 gold merge and analysis tables |
| SampleData/amazon_prime_titles.csv | Fictional titles, including one missing title and one duplicate `show_id` |
| SQL/check_gold_tables.sql | Sample counts, SCD Type 1 checks, quarantine check, and analysis-table check |
| Documentation/project-walkthrough.md | Step-by-step notes for the pipeline and notebooks |
| Documentation/original-amazon_pl.json | Published copy-only pipeline export |

This export has no trigger folder or factory file.

## Owner
Aman
