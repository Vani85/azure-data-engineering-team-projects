# Banking customer account load

## Goal
Copy fictional banking files into Azure Data Lake Storage, clean each entity, and keep one current SQL row per business key using SCD Type 1.

## Status
ADF objects are exported. End-to-end execution and SQL validation are pending in this repository.

## Tools and inputs
Azure Data Factory, Azure Data Lake Storage, Azure SQL, and fictional banking records.

Input files:
- SampleData/customers.csv
- SampleData/accounts.csv
- SampleData/loans.csv
- SampleData/loan_payments.csv
- SampleData/transactions.csv

Architecture: Documentation/architecture.png

## Setup
1. Create a training Azure Data Factory, ADLS Gen2 account, and Azure SQL database.
2. Run SQL/create_tables.sql in the training database. That script drops and recreates dbo.Customers, dbo.Accounts, dbo.Loans, dbo.LoanPayments, dbo.Transactions, and the matching Rejected tables.
3. Upload the SampleData CSV files to the source container used by dataset `rawdata`.
4. Open the linked services and replace the placeholder server, database, user, and storage URL with training values. Store secrets in the training environment. Do not commit passwords or keys.
5. Import or publish the files under ADF/. Keep the exported folder names.

## How to run
1. Run pipeline `cust_pl`.
2. Confirm bronze parquet files exist for the five entities.
3. Confirm silver and reject folders were written.
4. Confirm dbo.Customers, dbo.Accounts, dbo.Loans, dbo.LoanPayments, and dbo.Transactions have rows.
5. Change one existing customer city, keep the same `customer_id`, and add one new `customer_id`.
6. Run the pipeline again.

## Expected result
This project uses SCD Type 1. A changed customer keeps one row, and the city is updated. A new `customer_id` is inserted. A reload of the same file does not add a second row for the same key.

Example:
- Customer 1 starts in Toronto.
- After the city changes to Ottawa, dbo.Customers still has one row for customer 1, with city Ottawa.

## Validation
Run SQL/check_current_customer.sql. Expect zero rows from the duplicate-key, missing-hash, and missing-created-audit queries. Customer 1 should exist once.

Run SQL/check_all_tables.sql for the other four entities. Expect zero duplicate keys and zero missing hashes.

Actual result: Pending.

## File map
Exported ADF names were kept as published.

| Path | What it is |
| --- | --- |
| ADF/pipeline/cust_pl.json | Pipeline that copies source files and runs the silver and gold data flows |
| ADF/dataflow/cust_silver_df.json | Customer clean, reject, and hash flow |
| ADF/dataflow/cust_gold_df.json | Customer insert and update flow for dbo.Customers |
| ADF/dataflow/acc_silver_df.json, acc_gold_df.json | Accounts silver and gold flows |
| ADF/dataflow/loan_silver_df.json, loans_gold_df.json | Loans silver and gold flows |
| ADF/dataflow/loanpayment_silver_df.json, loanspayment_gold_df.json | Loan payment silver and gold flows |
| ADF/dataflow/trans_silver_df.json, trans_gold_df.json | Transactions silver and gold flows |
| ADF/linkedService/AzureDataLakeStorage1.json | ADLS connection placeholder |
| ADF/linkedService/AzureSqlDatabase1.json | Azure SQL connection placeholder |
| ADF/factory/rayadfv2.json | Data factory export |
| ADF/dataset/ | Source, bronze, silver, reject, and SQL datasets |
| Documentation/project-walkthrough.md | Step-by-step notes for the customer path |
| SQL/create_tables.sql | Drop and create the current and rejected SQL tables |
| SQL/check_current_customer.sql | Customer SCD Type 1 check |

This export has no trigger folder.

## Owner
Aman
