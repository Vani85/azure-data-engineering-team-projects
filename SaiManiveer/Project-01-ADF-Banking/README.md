# Banking customer accounts (ADF, SCD Type 1)

## Goal
Load five banking CSV files into Azure, clean them, join accounts with customers and keep one Azure SQL table up to date with SCD Type 1 upserts. Only new or changed rows are written.

![Architecture](Documentation/architecture.png)

## Status
Complete and tested on 28 Dec 2026. Power BI was optional and is not included.

## Tools and inputs
Azure Data Factory (`adf-bank-sm`), Blob storage, ADLS Gen2, Azure SQL Database (`sqldb-bank`), Azure Key Vault.

Input files: `SampleData/accounts.csv`, `customers.csv`, `loans.csv`, `loan_payments.csv`, `transactions.csv` (public sample data, fictional records).
Change-test file: `SampleData/accounts_change_test.csv` (account 1 balance changed, account 101 added).

## Setup
1. Upload the 5 CSVs to the Blob container `backend`.
2. Store the storage and SQL secrets in Key Vault. The linked services read them through the factory's managed identity.
3. Create the target table with `SQL/create_customer_accounts.sql`.

## How to run
1. Run `Pl0_Master`. It runs three pipelines in order:
   - `Pl1_Ingest_Bronze`: ForEach over the `fileList` parameter, copies the CSVs to ADLS `bronze`.
   - `Pl2_Bronze_To_Silver`: five data flows (`DF_Silver_*`), one per file. Each casts columns explicitly (no inferSchema), removes null keys, removes duplicates, and drops rows whose parent is missing (Exists). Output is Delta in `silver`.
   - `Pl3_Silver_To_Sql`: `DF_Sql_Upsert_CustomerAccounts` joins accounts with customers, adds a SHA-256 `row_hash`, keeps only new or changed rows, and upserts on `account_id`.
2. Run `Pl0_Master` again without changing anything.
3. Replace `accounts.csv` in `backend` with `accounts_change_test.csv` (same name), then run `Pl0_Master` again.

## Expected result
| Run | Rows written | SQL rows | Total balance |
| --- | --- | --- | --- |
| 1. First load | 88 | 88 | 291,231.00 |
| 2. Rerun, no change | 0 | 88 | 291,231.00 |
| 3. Change test | 2 (1 update, 1 insert) | 89 | 395,230.49 |

## Validation
Run `SQL/check_customer_accounts.sql`.

Actual result (28 Dec 2026): passed, all three runs matched the table above.
- Run 1: 88 rows, total 291,231.00, no missing customer names.
- Run 2: `recordsWritten: 0`, and the latest `last_updated` stayed at 01:14:10.
- Run 3: `rowsWritten: 2`. Account 1 is now 99,999.99, account 101 (Evelyn Barnes) was inserted, and only those 2 rows have a new timestamp.

Screenshots: [first load](Screenshots/07_first_load_sql_88_rows_291231.png), [rerun](Screenshots/11_rerun_records_written_0.png), [change test](Screenshots/16_test_accounts_1_and_101.png). The full set is in `Screenshots/`, numbered in run order.

## File map
| Path | What it is |
| --- | --- |
| `ADF/` | Exported factory JSON: `pipeline/`, `dataflow/`, `dataset/`, `linkedService/`, `factory/` |
| `Documentation/` | Architecture diagram and the upsert data flow diagram |
| `SampleData/` | Input CSVs and the change-test file |
| `SQL/` | Table script and validation queries |
| `Screenshots/` | Run evidence (01 to 17) |

## Owner
Sai Maniveer
