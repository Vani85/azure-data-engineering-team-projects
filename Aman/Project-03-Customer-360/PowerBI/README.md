# Power BI report for yellow taxi trips

Connect Power BI Desktop to the Synapse serverless SQL view created by `SQL/serverless_taxi_view.sql`.

## Connect
1. Open Power BI Desktop.
2. Get data, then Azure, then Azure Synapse Analytics SQL.
3. Enter the serverless SQL endpoint for the training workspace.
4. Select the database that contains `dbo.vw_YellowTaxi`.
5. Load `dbo.vw_YellowTaxi`.

## Suggested visuals
- Card: trip count
- Card: average `total_amount`
- Clustered column chart: trip count by `pickup_month`
- Line chart: average `fare_amount` by `pickup_month`
- Donut chart: trip count by `payment_type`
- Table: `pickup_year`, `pickup_month`, trips, average `trip_distance`, average `total_amount`

## Filter
Keep `pickup_month` in 1, 2, 3, and 4 for the January through April load. The notebook writes those columns when it partitions the Delta table.

This folder does not include a `.pbix` file. Build the report in the training Power BI Desktop after the view returns rows.
