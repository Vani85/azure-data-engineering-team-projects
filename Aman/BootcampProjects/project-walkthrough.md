# Project walkthrough: Data Pipeline for Customer Account Analysis

Bootcamp Project 1

This walkthrough explains the project steps and how the pieces fit together.

## What this project is

This is a data engineering pipeline for customer account analysis. It takes five banking files from a backend team's storage account, lands them in Azure Data Lake Storage, cleans each entity in Azure Data Factory, and loads SQL with insert and update logic.

The customer path uses `cust_silver_df` and `cust_gold_df`. Accounts, loans, loan payments, and transactions use the same silver and gold pattern.

## Requirements

- Copy `accounts.csv`, `customers.csv`, `loan_payments.csv`, `loans.csv`, and `transactions.csv` into bronze storage.
- Clean the data with mapping data flows.
- Reject invalid and duplicate rows.
- Hash surviving rows and write silver parquet.
- Insert new SQL records and update changed records.
- Store secrets in Azure Key Vault.
- Use dynamic pipeline parameters.

## Architecture

1. **Source.** Backend storage holds the five CSV files.
2. **Bronze.** A copy activity lands those files in ADLS.
3. **Silver.** A mapping data flow validates rows, rejects bad rows, hashes good rows, and writes silver parquet plus reject parquet.
4. **SQL.** A gold mapping data flow inserts new keys and updates rows whose hash changed.

Key Vault stores connection strings and credentials. Pipeline parameters keep configuration out of hardcoded paths.

```
Backend CSV files
      |
      v
Bronze copy
      |
      v
Silver data flow ---- reject parquet
      |
      v
Silver parquet
      |
      v
Gold data flow
      |
      v
Azure SQL
```

## How the pieces fit together

- The copy activity only lands files. Cleaning happens later.
- The silver flow decides which rows are valid and unique.
- The reject sink keeps failed rows and the reason they failed.
- The silver hash lets gold detect a changed record without comparing every column by hand.
- The gold flow writes the current SQL row. A new key is inserted. A changed hash updates the existing key.
- Audit columns show whether a row was first loaded or later changed.

If silver is missing, gold has nothing to load. If the hash does not change, gold does not update the SQL row.

## Data flow

1. Copy the five CSV files into bronze.
2. Read one entity in a silver data flow. For customers, `cust_silver_df` reads `cust_parquet`.
3. Send invalid and duplicate rows to reject storage. For customers, that sink is `custreject`.
4. Hash unique rows and write silver parquet. For customers, that sink is `custsilver`.
5. Read silver and the SQL table in a gold data flow. For customers, `cust_gold_df` reads `custsilverparquet` and `dbo.Customers`.
6. Insert new keys and update changed hashes.

## Setup

1. Create Azure Data Factory, ADLS, Azure SQL, and Key Vault.
2. Store secrets in Key Vault.
3. Create linked services, including `AzureSqlDatabase1` and `AzureDataLakeStorage1`.
4. Create customer datasets `cust_parquet`, `custsilver`, `custreject`, and `custsilverparquet`.
5. Create `dbo.Customers` with:
   - `customer_id`
   - `first_name`
   - `last_name`
   - `address`
   - `city`
   - `state`
   - `zip`
   - `hash`
   - `created_at`
   - `created_by`
   - `updated_at`
   - `updated_by`
6. Create `cust_silver_df` and `cust_gold_df`.
7. Repeat the same pattern for the other four entities.
8. Add pipeline parameters for paths and names.

## How to run

### 1. Copy to bronze

Run the copy activity. Confirm these files are in bronze:

- `accounts.csv`
- `customers.csv`
- `loan_payments.csv`
- `loans.csv`
- `transactions.csv`

The brief says this copy is similar to:

https://www.kaggle.com/datasets/varunkumari/ai-bank-dataset

### 2. Run customer silver

Run `cust_silver_df`.

Source `custsrc` reads parquet from `cust_parquet` with:

| Column | Type |
| --- | --- |
| `customer_id` | integer |
| `first_name` | string |
| `last_name` | string |
| `address` | string |
| `city` | string |
| `state` | string |
| `zip` | string |

`split1` keeps a row when:

```
!isNull(customer_id) && !isNull(first_name) && trim(first_name) != ''
```

Invalid rows get:

```
rejection_reason = 'Missing customer Id or first name'
```

Valid rows go to `customerwindow`:

```
over(customer_id)
asc(first_name, true)
row_num = rowNumber()
```

`split2` keeps `row_num==1` and rejects `row_num>1`. Duplicate rows get:

```
rejection_reason = 'Duplicate Customer id'
```

Reject rows are written to `custreject`. Unique rows get:

```
hash = crc32(customer_id,first_name,last_name,address,city,state,zip)
```

Those rows are written to `custsilver`.

Then run the silver flows for the other four entities.

### 3. Run customer gold

Run `cust_gold_df`.

- `custsource` reads `custsilverparquet`.
- `custTarget` reads `dbo.Customers` from `AzureSqlDatabase1`.
- `select1` prefixes silver columns with `src_`.
- `join1` left-joins on `src_customer_id == customer_id`.

`split1` then does this:

- Insert when `isNull(customer_id)`
- Update when `!isNull(customer_id) && src_hash != hash`

Insert rows get:

```
created_by = 'ADF pipeline'
created_at = currentTimestamp()
```

Update rows get:

```
updated_at = currentTimestamp()
updated_by = 'ADF Pipeline'
```

`custinsert` inserts new rows. `custupdate` updates existing rows on `customer_id`. A matched row with the same hash is left unchanged.

Then run the gold flows for the other four entities.

### 4. Prove insert and update

1. Change one existing customer so a hashed column changes.
2. Keep the same `customer_id`.
3. Add one new `customer_id`.
4. Rerun `cust_silver_df` and `cust_gold_df`.
5. Confirm the existing SQL row was updated and has `updated_by = 'ADF Pipeline'`.
6. Confirm the new SQL row was inserted and has `created_by = 'ADF pipeline'`.

## How each part works

### Copy activity

Moves the five CSV files from backend storage into bronze.

### `cust_silver_df`

Defines the customer schema, rejects missing `customer_id` or missing `first_name`, keeps one row per `customer_id`, writes rejects, and hashes surviving rows.

### Reject output

Keeps failed rows out of silver and SQL. Each reject row has `rejection_reason`.

### Hash

`crc32` turns the customer columns into one value. Gold compares `src_hash` with the SQL `hash`.

### `cust_gold_df`

Left-joins silver to `dbo.Customers`, inserts unmatched keys, and updates matched keys whose hash changed.

### Audit columns

Inserts set `created_at` and `created_by`. Updates set `updated_at` and `updated_by`. Updates do not overwrite the created columns.

### Key Vault

Holds connection strings and credentials for the linked services.

### Dynamic parameters

Let a pipeline run with different paths or names without editing the pipeline definition.

## Other four entities

The same pattern was applied to `accounts.csv`, `loans.csv`, `loan_payments.csv`, and `transactions.csv`:

1. Read the entity with a defined schema.
2. Reject invalid rows.
3. Reject duplicate keys.
4. Hash surviving rows.
5. Write silver and reject parquet.
6. Insert new SQL keys and update rows whose hash changed.
7. Set created audit columns on insert and updated audit columns on update.

## Expected outputs

| Stage | Output |
| --- | --- |
| Bronze | The five CSV files |
| Customer silver | Parquet with customer columns and `hash` |
| Customer reject | Parquet with `rejection_reason` |
| Other entities | Silver and reject output from the same pattern |
| `dbo.Customers` | Current customer rows with hash and audit columns |
| Other SQL tables | Current rows for the other four entities |

## Short explanation

This project builds a customer account analysis pipeline on Azure. Azure Data Factory copies five banking CSV files into ADLS. For customers, `cust_silver_df` rejects rows with a missing customer id or first name, rejects duplicate customer ids, hashes the remaining rows, and writes silver and reject parquet. `cust_gold_df` loads `dbo.Customers`, inserting new customer ids and updating customers whose hash changed. The same pattern was applied to accounts, loans, loan payments, and transactions. Key Vault stores secrets.
