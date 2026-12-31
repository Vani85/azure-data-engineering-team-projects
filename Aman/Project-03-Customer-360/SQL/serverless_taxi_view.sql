-- Run in the Synapse serverless SQL pool database, for example trip.
-- Replace yourstorageaccount with the training storage account.
-- Notebooks/03_trip_record.ipynb writes partitioned Delta files to triprecord/delta_table.

CREATE EXTERNAL DATA SOURCE taxi_datalake
WITH (
    LOCATION = 'https://yourstorageaccount.dfs.core.windows.net/triprecord'
);
GO

CREATE OR ALTER VIEW dbo.vw_YellowTaxi
AS
SELECT *
FROM OPENROWSET(
    BULK 'delta_table/',
    DATA_SOURCE = 'taxi_datalake',
    FORMAT = 'DELTA'
) AS rows;
GO

SELECT TOP 10 *
FROM dbo.vw_YellowTaxi;

SELECT pickup_year, pickup_month, COUNT(*) AS trips, AVG(total_amount) AS avg_total
FROM dbo.vw_YellowTaxi
GROUP BY pickup_year, pickup_month
ORDER BY pickup_year, pickup_month;
