--qty of products sold by subcategory each month
WITH monthly_subcat AS(
		SELECT
			p.subcategoryname,
			DATE_TRUNC('month', s.orderdate)::DATE AS MONTH,
			SUM(s.quantity) AS units_sold
		FROM
			sales s
		JOIN product p ON p.productkey = s.productkey 
		GROUP BY 
			p.subcategoryname,
			MONTH
),
	-- subcategory products demand in 3 consecutive months
	diff AS(
		SELECT 	
			subcategoryname,
			MONTH,
			units_sold,
			LAG(units_sold, 1) OVER (PARTITION BY subcategoryname ORDER BY month) AS prev1,
			LAG(units_sold, 2) OVER (PARTITION BY subcategoryname ORDER BY month) AS prev2,
			LAG(units_sold, 3) OVER (PARTITION BY subcategoryname ORDER BY month) AS prev3
		FROM monthly_subcat 
		WHERE MONTH >= (SELECT MAX(month) FROM monthly_subcat) - INTERVAL '12 months'
),
 -- Which subcategories experienced continueous decline in demand for 3 months in the last 12 months?
	demand_decline_subcat_12 AS (
		SELECT
			*
		FROM diff 
		WHERE units_sold < prev1 AND prev1 < prev2 AND prev2 < prev3
),


-- Separating the declining subcategories from previous query to identify exact products at risk from overstocking
	 flagged_subcat AS (
		SELECT DISTINCT 
			subcategoryname
		FROM demand_decline_subcat_12 
				
),

	-- Flagging individual products in declining-demand-subcategories that might be overstocked
	product_level_flagged AS(
		SELECT 
			p.productkey,
			p.productname,
			p.subcategoryname,
			SUM(s.quantity) AS units_sold_12m
		FROM sales s
		JOIN product p ON p.productkey = s.productkey
		JOIN flagged_subcat f ON f.subcategoryname = p.subcategoryname
		WHERE s.orderdate >= (
			        SELECT MAX(orderdate) FROM sales
			    ) - INTERVAL '12 months'
		GROUP BY
			p.productkey,
			p.productname,
			p.subcategoryname

		ORDER BY subcategoryname
),
/*
 Calculating relative metrics that help determine whether the product is at risk of overstocking:
 	1.product_contribution - what % does a product contribute (quantity sold) to a subcategory 
 							 compared to others in the same subcategory?
 	2.demand_position - relative product demand within the subcategory (is it in the top, middle or bottom x% of subcategory?)
 	3.avg_montly_units - velocity to see how fast is the product selling
 */
	position_contribution_velocity AS(
		SELECT 
			*,
			SUM(units_sold_12m) OVER (PARTITION BY subcategoryname) AS total_subcat_qty,
			(100.0 * units_sold_12m / SUM(units_sold_12m) OVER (PARTITION BY subcategoryname)) AS product_contribution,
			PERCENT_RANK() OVER (PARTITION BY subcategoryname ORDER BY units_sold_12m) AS demand_position,
			(units_sold_12m / 12.0) AS avg_monthly_units
		FROM product_level_flagged
		ORDER BY subcategoryname, units_sold_12m
),
/*
 Through combination of relative metrics, result is showing High, Medium and Low risk products for overstocking
 */
	overstock_risk AS(
		SELECT 
			productkey,
			productname,
			subcategoryname,
			units_sold_12m, total_subcat_qty, product_contribution, demand_position, avg_monthly_units,
				CASE 
				WHEN demand_position < 0.25 AND avg_monthly_units < 1  AND product_contribution < 1 THEN 'High'
				WHEN demand_position < 0.5  AND product_contribution < 3 THEN 'Medium'
				ELSE 'Low'
			END AS overstock_risk_lv
			
		FROM position_contribution_velocity
)

SELECT * FROM overstock_risk;