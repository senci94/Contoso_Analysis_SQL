
--Extracting monthly periods from the date dimension up to the most recent sales period
WITH months AS (
		SELECT DISTINCT
			DATE_TRUNC('month', d.date)::date AS month
		FROM date d
		WHERE d.date <= (SELECT MAX(orderdate)::DATE FROM sales)
),

--Extracting all the physical stores that are still operational and their opening date
	stores AS (
		SELECT 
			storekey,
			countryname,
			DATE_TRUNC('month', opendate)::date AS open_month
		FROM store s
		WHERE s.state <> 'Online' AND s.status IS NULL
),

  --Physical store's total monthly revenue up to the latest available sales data; includes the months where store made no sales 
	monthly_store AS (
		SELECT 
			st.storekey,
			st.countryname AS region,
			m.MONTH,
			COALESCE(SUM(s.quantity * s.netprice * s.exchangerate), 0) AS store_rev
		FROM stores st
		CROSS JOIN months m
		LEFT JOIN sales s ON s.storekey = st.storekey AND DATE_TRUNC('month', s.orderdate)::Date = m.MONTH
		WHERE m.MONTH >= st.open_month
		GROUP BY st.storekey, m.MONTH, st.countryname 
),


--Regions monthly average revenue 
	monthly_region AS(
		SELECT 
			month,
			region, 
			AVG(store_rev) AS region_avg
		FROM monthly_store
		GROUP BY month, region
		ORDER BY region_avg desc
),
-- Comparing each store's monthly revenue against their regional average revenue and marking months below regional average
	compare AS(
		SELECT
			m.storekey,
			m.region,
			m.month,
			m.store_rev,
			r.region_avg,
			CASE WHEN m.store_rev < region_avg THEN 1 ELSE 0 END AS below
		FROM monthly_store m
			JOIN monthly_region r ON m.region = r.region AND m.month = r.MONTH
), 
/*Summarizing total months for each store that are below regional average 
 and dividing it with total number of months that the store was operational to get percentage of months below regional average.
 		-higher percentage: store is underperforming compared to other stores in the same region
 		-lower percentage: store is performing well compared to other stores in the same region
 */
	store_perf AS(
		SELECT
			storekey,
			region,
			COUNT(*) AS months,
			SUM(below) AS months_below,
			(100*SUM(below)/COUNT(*)) AS pct_below
		FROM compare
		GROUP BY region, storekey
		ORDER BY region
)

SELECT 
	*
FROM store_perf   
