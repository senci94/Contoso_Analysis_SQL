--Total revenue generated yearly by each store and their region
WITH sales_yearly AS(
	SELECT 
		s.storekey,
		st.countryname AS region,
		d.YEAR,
		SUM(s.quantity * s.netprice * s.exchangerate) AS revenue
	FROM sales s
		JOIN store st ON st.storekey = s.storekey
		JOIN date d ON d.date = s.orderdate
	GROUP BY 
		s.storekey, 
		region,
		d.YEAR
	ORDER BY s.storekey 
),
--Total revenue generated yearly by each region
	region_yearly AS(

		SELECT
			region,
			YEAR,
			SUM(revenue) AS region_rev
		FROM sales_yearly
		GROUP BY region, YEAR
		ORDER BY YEAR, region_rev DESC
),
-- Each region's total revenue and previous year revenue to use for calculating growth from 2020-2024
	yoy AS(
		SELECT 
			region, 
			YEAR,
			region_rev,
			LAG(region_rev) OVER (PARTITION BY region ORDER BY year) AS previous_year
		FROM region_yearly
		WHERE YEAR >= 2019
), 
-- YoY growth percentage for each region from 2020 to 2024

/* “Positive values indicate revenue increased relative to the prior year; negative values indicate contraction. 
 	Movement toward zero reflects slowing decline rather than absolute growth.”
 */
	yoy_pct_from_2020 AS(
		SELECT 
			region,
			region_rev,
			previous_year,
			YEAR,
			(100*(region_rev-previous_year) / NULLIF(previous_year, 0)) AS yoy_growth_pct
		FROM yoy
)

SELECT
	region, YEAR, yoy_growth_pct
FROM  yoy_pct_from_2020 
WHERE yoy_growth_pct IS NOT NULL;


