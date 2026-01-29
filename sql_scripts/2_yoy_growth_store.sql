--Total revenue generated yearly by each store
WITH store_sales_yearly AS(
	SELECT 
		s.storekey,
		st.countryname,
		d.YEAR,
		SUM(s.quantity * s.netprice * s.exchangerate) AS revenue
	FROM sales s
		JOIN store st ON st.storekey = s.storekey
		JOIN date d ON d.date = s.orderdate
	WHERE st.status IS NULL
	GROUP BY 
		s.storekey, 
		st.countryname,
		d.YEAR
),
-- Each store's total revenue and previous year revenue to use for calculating growth from 2020-2024
	yoy AS(
		SELECT 
			storekey, 
			YEAR,
			revenue,
			LAG(revenue) OVER (PARTITION BY storekey ORDER BY year) AS previous_year
		FROM store_sales_yearly
		WHERE YEAR >= 2019

),
-- YoY growth percentage for each store from 2020 to 2024
	yoy_pct_from_2020 AS (
		SELECT 
			storekey,
			revenue,
			previous_year,
			YEAR,
			(100*(revenue-previous_year) / NULLIF(previous_year, 0)) AS yoy_growth_pct
		FROM yoy
	
)

SELECT 
	yoy.storekey,
	s.state,
	s.countryname,
	yoy.revenue,
	yoy.YEAR,
	yoy.yoy_growth_pct 
FROM yoy_pct_from_2020 yoy
LEFT JOIN store s ON s.storekey = yoy.storekey

