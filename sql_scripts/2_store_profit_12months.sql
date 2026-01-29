--Store's total net revenue and COGS (Cost Of Goods Sale) monthly
WITH sales_prof AS( 
	SELECT 
		s.storekey,
		DATE_TRUNC('month',d.date)::date AS month,
		SUM(s.quantity * s.netprice *s.exchangerate) AS revenue,
		SUM(s.quantity *s.unitcost * s.exchangerate) AS cogs
	FROM sales s
	JOIN date d ON d.date = s.orderdate 
	GROUP BY storekey, DATE_TRUNC('month', d.date)
),
/*Store's monthly gross profit (revenue-cogs) and gross profit margin percentage:
	- How much money is left from each sale as net profit and to cover other expenses?
	- Only includes data from the last 12 months
*/
	gross_profit_monthly AS(
		SELECT
			month,
			sp.storekey,
			s.description,
			s.countryname,
			revenue,
			cogs,
			(revenue-cogs) AS gross_profit,
			(100*(revenue-cogs) / NULLIF(revenue, 0)) AS gross_profit_margin_pct
		FROM sales_prof sp
		JOIN store s ON s.storekey = sp.storekey
		WHERE month >= (SELECT MAX(month) FROM sales_prof) - INTERVAL '12 months'
		ORDER BY MONTH, gross_profit_margin_pct DESC
)
SELECT 
	*
FROM gross_profit_monthly gp;

