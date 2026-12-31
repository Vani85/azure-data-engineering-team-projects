-- Taxi checks after the delta notebook and serverless view.
-- Expect January, February, March, and April rows for the chosen trip year.

SELECT trip_year, trip_month, COUNT(*) AS trips
FROM dbo.vw_YellowTaxi
GROUP BY trip_year, trip_month
ORDER BY trip_year, trip_month;

SELECT COUNT(*) AS total_trips
FROM dbo.vw_YellowTaxi;

SELECT TOP 10
    tpep_pickup_datetime,
    trip_distance,
    fare_amount,
    total_amount,
    trip_year,
    trip_month
FROM dbo.vw_YellowTaxi
ORDER BY tpep_pickup_datetime;
