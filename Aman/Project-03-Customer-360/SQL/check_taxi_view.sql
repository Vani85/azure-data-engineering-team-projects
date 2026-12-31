-- Taxi checks after Notebooks/03_trip_record.ipynb and the serverless view.
-- The notebook partitions Delta by pickup_year and pickup_month.

SELECT pickup_year, pickup_month, COUNT(*) AS trips
FROM dbo.vw_YellowTaxi
GROUP BY pickup_year, pickup_month
ORDER BY pickup_year, pickup_month;

SELECT COUNT(*) AS total_trips
FROM dbo.vw_YellowTaxi;

SELECT TOP 10
    tpep_pickup_datetime,
    trip_distance,
    fare_amount,
    total_amount,
    pickup_year,
    pickup_month
FROM dbo.vw_YellowTaxi
ORDER BY tpep_pickup_datetime;
