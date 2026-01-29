-- Requires: VIEW revenue_by_store (see sql_scripts/views/0_view_revenue_by_store.sql)

-- Total revenue and quantity sold ONLINE for each product category
WITH rev_cat_o AS (
	SELECT 
		p.categoryname,
		SUM(rs.quantity) AS quantity,
		SUM(rs.total_revenue) AS revenue_online
	FROM
		revenue_by_store rs			
	LEFT JOIN product p ON p.productkey = rs.productkey
	WHERE
		rs.state = 'Online'
	GROUP BY
		p.categoryname
	ORDER BY revenue_online DESC)
	
SELECT
	*,
	100 * revenue_online / SUM(revenue_online) OVER () AS revenue_pct
FROM rev_cat_o 
;