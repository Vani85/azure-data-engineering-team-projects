-- Original serverless SQL script from the Aman root Synapse export.
-- The storage account name is replaced with a placeholder.

CREATE EXTERNAL DATA SOURCE taxi_datalake
WITH
    (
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

SELECT TOP 10 * FROM dbo.vw_YellowTaxi;

SELECT pickup_year, pickup_month, COUNT(*) AS trips
FROM dbo.vw_YellowTaxi
GROUP BY pickup_year, pickup_month
ORDER BY pickup_year, pickup_month;
