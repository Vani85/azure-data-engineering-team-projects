# Customer 360 Data Integration

Bootcamp Project 3

Use the project README for the current GitHub submission. This file keeps the project brief.

## Project Objective

Build a scalable, metadata-driven data ingestion framework that can dynamically extract data from multiple REST API endpoints and load it into Azure Data Lake Storage Gen2 using a single reusable pipeline.

The framework uses configuration changes to onboard a new data source.

## Architecture

The brief asks for a Draw.io architecture diagram. This submission uses Documentation/architecture.png.

## Business Problem

Organizations consume data from multiple REST APIs such as CRM systems, SaaS applications, third-party data providers, internal microservices, and public APIs such as JSONPlaceholder.

A separate pipeline for each endpoint increases maintenance, duplicate work, deployment complexity, and onboarding time. A metadata-driven framework uses one generic ingestion pattern.

## Role

Data engineer implementing an end-to-end Azure pipeline.

## Tools and Technologies

- Azure Synapse Analytics
- Azure Data Lake Storage (ADLS)
- Serverless SQL pool
- Power BI

## Step-by-Step Process

### Step 1: Ingest Data

Use Azure Synapse Analytics pipelines to ingest data from multiple sources into the raw container in ADLS. Fetch the data from the API source.

Link: https://jsonplaceholder.typicode.com/

Requirement: Dynamic REST API ingestion framework.

Source 1: REST API (JSONPlaceholder or similar REST endpoints)

Design and implement a metadata-driven ingestion framework to dynamically extract data from multiple REST API endpoints using a single reusable pipeline and load the data into ADLS Gen2.

Load the data from ADLS Gen2 to Azure SQL Database.

Destination: Azure SQL Database

Load data from ADLS Gen2 into Azure SQL Database using a scalable and metadata-driven ingestion framework, enabling dynamic loading of files from the data lake into target database tables through a reusable pipeline.

## Project 2nd part

https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page

### Step 1
Download all parquet files which are relative to yellow taxi for January, February, March, and April and upload into ADLS Gen2.

### Step 2
Convert the parquet files into a Delta table by partitioning the data based on year and month.

### Step 3
Create an external data source and create a view on top of it.

### Step 4
Feed this Delta table into Power BI reports.
