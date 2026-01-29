--Total net revenue generated yearly by each region + online channel (2015-2024)

WITH sales_yearly AS(
	SELECT 
		st.countryname AS region,
		d.YEAR,
		SUM(s.quantity * s.netprice * s.exchangerate) AS revenue
	FROM sales s
		JOIN store st ON st.storekey = s.storekey
		JOIN date d ON d.date = s.orderdate
	WHERE st.status IS NULL
	GROUP BY 
		region,
		d.YEAR
)

SELECT 
	* 
FROM sales_yearly;