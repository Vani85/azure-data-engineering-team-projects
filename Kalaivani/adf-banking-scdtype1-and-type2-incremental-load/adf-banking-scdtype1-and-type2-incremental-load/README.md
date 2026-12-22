The objective of this project is to design and implement a data pipeline for integrating and processing banking customer, account, loan, loan payment and transaction data.
The solution uses Azure Data Factory (ADF) to orchestrate data ingestion, transformation, data cleansing and loading into an Azure SQL Database.
The project implements two Slowly Changing Dimension (SCD) strategies:
•	SCD Type 2: Maintains historical changes to customer information.
•	SCD Type 1: Updates existing records with the latest information without retaining historical versions for Accounts, Loans, LoanPayments and Transactions.
The solution is designed to support data consistency, historical tracking, referential integrity and reliable data processing.
