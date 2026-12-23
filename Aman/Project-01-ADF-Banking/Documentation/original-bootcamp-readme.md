# Data Pipeline for Customer Account Analysis

Bootcamp Project 1

Use the project README for the current GitHub submission. This file is the earlier project note. Connection values in the ADF export are placeholders.

## Overview

This project is an Azure data pipeline for customer account analysis. It copies customer, account, loan, loan payment, and transaction files from a backend team's storage account into Azure Data Lake Storage, cleans the data in Azure Data Factory, and loads SQL with insert and update logic. Azure Key Vault stores connection strings and credentials.

The customer workflow is implemented with two mapping data flows: `cust_silver_df` and `cust_gold_df`. The same silver and gold pattern was applied to accounts, loans, loan payments, and transactions.

## Objective

- Copy customer account data from the backend team's storage account.
- Clean and transform the data in Azure Data Factory.
- Insert new records and update changed records in SQL.
- Support downstream analytics and reporting.

## Architecture

```
Backend team storage
  accounts.csv
  customers.csv
  loan_payments.csv
  loans.csv
  transactions.csv
        |
        |  Azure Data Factory copy activity
        v
ADLS raw (bronze)
        |
        |  Silver mapping data flow
        |  customers: cust_silver_df
        v
ADLS silver parquet          ADLS reject parquet
  customers: custsilver        customers: custreject
        |
        |  Gold mapping data flow
        |  customers: cust_gold_df
        v
Azure SQL
  customers: dbo.Customers
```

## Technology

| Component | Role |
| --- | --- |
| Azure Data Factory | Copy activity and mapping data flows |
| Azure Data Lake Storage | Bronze, silver, and reject files |
| Azure Key Vault | Connection strings and credentials |
| Azure SQL | Target tables, including `dbo.Customers` |
| Parquet | Format used by the customer silver and gold flows |

## Source files

| File | Entity |
| --- | --- |
| `customers.csv` | Customers |
| `accounts.csv` | Accounts |
| `loans.csv` | Loans |
| `loan_payments.csv` | Loan payments |
| `transactions.csv` | Transactions |

The brief says the copy step is similar to this Kaggle dataset:

https://www.kaggle.com/datasets/varunkumari/ai-bank-dataset

The source named in the brief is the backend team's storage account.

### Customer columns

| Column | Type |
| --- | --- |
| `customer_id` | integer |
| `first_name` | string |
| `last_name` | string |
| `address` | string |
| `city` | string |
| `state` | string |
| `zip` | string |

Silver adds `hash`. `dbo.Customers` also stores `hash`, `created_at`, `created_by`, `updated_at`, and `updated_by`.

## Customer Data Factory objects

| Object | Name |
| --- | --- |
| Silver data flow | `cust_silver_df` |
| Silver source dataset | `cust_parquet` |
| Silver source stream | `custsrc` |
| Silver sink | `custsilver` |
| Reject sink | `custreject` |
| Gold data flow | `cust_gold_df` |
| Gold source dataset | `custsilverparquet` |
| Gold source stream | `custsource` |
| SQL source stream | `custTarget` |
| SQL linked service | `AzureSqlDatabase1` |
| Insert sink | `custinsert` |
| Update sink | `custupdate` |
| Rejected-data linked service | `AzureDataLakeStorage1` |
| SQL table | `dbo.Customers` |

## Setup

1. Create Azure Data Factory, ADLS, Azure SQL, and Azure Key Vault.
2. Store connection strings and credentials in Key Vault.
3. Create linked services, including `AzureSqlDatabase1` and `AzureDataLakeStorage1`.
4. Create datasets `cust_parquet`, `custsilver`, `custreject`, and `custsilverparquet`.
5. Create `dbo.Customers` with the customer columns, `hash`, and audit columns.
6. Create the copy activity, `cust_silver_df`, and `cust_gold_df`.
7. Repeat the silver and gold pattern for the other four entities.
8. Use pipeline parameters so paths and names can change without editing pipeline code.

## Step 1. Copy source files to bronze

Copy `accounts.csv`, `customers.csv`, `loan_payments.csv`, `loans.csv`, and `transactions.csv` from the backend team's storage account into the raw bronze container.

## Step 2. Customer silver flow: `cust_silver_df`

`cust_silver_df` reads parquet from `cust_parquet` with this schema:

```
customer_id as integer
first_name as string
last_name as string
address as string
city as string
state as string
zip as string
```

### Validation

`split1` keeps a row when:

```
!isNull(customer_id) && !isNull(first_name) && trim(first_name) != ''
```

Invalid rows receive:

```
rejection_reason = 'Missing customer Id or first name'
```

### Duplicate rejection

Valid rows go to `customerwindow`:

```
over(customer_id)
asc(first_name, true)
row_num = rowNumber()
```

`split2` keeps `row_num==1` as unique and `row_num>1` as duplicate. Duplicate rows receive:

```
rejection_reason = 'Duplicate Customer id'
```

Invalid and duplicate rows are combined and written to `custreject`.

### Hash and silver sink

Unique rows receive:

```
hash = crc32(customer_id,first_name,last_name,address,city,state,zip)
```

`custsilver` writes parquet with the customer columns and `hash`.

## Step 3. Customer gold flow: `cust_gold_df`

`cust_gold_df` reads silver parquet from `custsilverparquet` and reads `dbo.Customers` from `AzureSqlDatabase1`.

Silver columns are renamed with a `src_` prefix. The flow left-joins SQL on:

```
src_customer_id == customer_id
```

Then it splits the result:

- Insert when `isNull(customer_id)`
- Update when `!isNull(customer_id) && src_hash != hash`

A matched row with the same hash is left unchanged.

### Insert

Insert rows receive:

```
created_by = 'ADF pipeline'
created_at = currentTimestamp()
```

Sink `custinsert` writes to `dbo.Customers` with insert only. Mapped columns are `customer_id`, `first_name`, `last_name`, `address`, `city`, `state`, `zip`, `hash`, `created_at`, and `created_by`.

### Update

Update rows receive:

```
updated_at = currentTimestamp()
updated_by = 'ADF Pipeline'
```

`alterRow1` marks those rows with `updateIf(1==1)`. Sink `custupdate` updates `dbo.Customers` on key `customer_id`. Mapped columns are `customer_id`, `first_name`, `last_name`, `address`, `city`, `state`, `zip`, `hash`, `updated_at`, and `updated_by`.

Both sinks use `stopOnFirstError`. Rejected rows go to `AzureDataLakeStorage1`.

## Other four entities

The same silver and gold pattern was applied to:

- `accounts.csv`
- `loans.csv`
- `loan_payments.csv`
- `transactions.csv`

That pattern is: validate rows, reject duplicates, hash surviving rows, write silver and reject parquet, then insert new SQL keys and update rows whose hash changed.

## How to run

1. Run the copy activity and confirm the five CSV files are in bronze.
2. Run `cust_silver_df` and confirm `custsilver` and `custreject`.
3. Run the silver flows for the other four entities.
4. Run `cust_gold_df` and confirm `dbo.Customers`.
5. Run the gold flows for the other four entities.
6. Change one existing customer, add one new `customer_id`, rerun silver and gold, and confirm one update and one insert.

## SCD Type 1 check

| Action | Result |
| --- | --- |
| First gold run | New `customer_id` values are inserted with `created_at` and `created_by = 'ADF pipeline'` |
| Existing customer with a changed hash | The row is updated, and `updated_at` plus `updated_by = 'ADF Pipeline'` are set |
| New `customer_id` | A new row is inserted |
| Same hash on rerun | The row is left unchanged |

## Security

Store connection strings and credentials in Azure Key Vault. Do not put secret values in pipeline code or in this README.

## Expected outputs

- Five source CSV files in bronze
- Customer silver parquet with `hash`
- Customer reject parquet with `rejection_reason`
- Silver and reject output for the other four entities
- `dbo.Customers` rows with hash and audit columns
- SQL tables for the other four entities

