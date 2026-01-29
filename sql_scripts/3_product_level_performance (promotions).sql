--Gross profit and margin percentage of each product
WITH product_profit AS(
		SELECT 
			p.productkey,
			p.productname,
			SUM(s.quantity * s.netprice * s.exchangerate) AS revenue,
			SUM(s.quantity * s.unitcost * s.exchangerate) AS cost,
			SUM(s.quantity * (s.netprice - s.unitcost) * s.exchangerate) AS profit,
			(SUM(s.quantity * (s.netprice - s.unitcost) * s.exchangerate) / 
				SUM(s.quantity * s.netprice * s.exchangerate) * 100) AS margin_pct
		FROM product p
		JOIN sales s ON s.productkey = p.productkey
		GROUP BY
			p.productkey,
			p.productname
		ORDER BY margin_pct DESC
),	
	
	/* PROMOTIONAL RESPONSE:
	- Total units sold each month on product level and determining if month was promo-month 
	based on whether over 50% of units sold were promotional products 
	- 'discount_revenue': Revenue generated from units sold at a discounted price
	- 'dicount_cost': Revenue foregone due to discounting
	*/
	product_monthly AS(
		SELECT 
			p.productkey,
			DATE_TRUNC('month', s.orderdate)::date AS MONTH,
			SUM(s.quantity) AS units,
			SUM(s.quantity * s.netprice * s.exchangerate) AS net_revenue,
			SUM(CASE WHEN s.netprice < s.unitprice THEN (s.quantity * s.netprice * s.exchangerate) ELSE 0 END) AS discount_revenue,
			SUM(CASE WHEN s.netprice < s.unitprice THEN (s.quantity * (s.unitprice - s.netprice) * s.exchangerate) ELSE 0 END) AS discount_cost,
-- is the quantity of total discounted items greater then half of total items sold?
-- if yes, then we consider that month as promo month
			(SUM(CASE WHEN s.netprice < s.unitprice THEN s.quantity ELSE 0 END) > SUM(s.quantity) * 0.5) AS had_promo
		FROM sales s
		JOIN product p ON p.productkey = s.productkey
		GROUP BY 
			p.productkey,
			MONTH
),

	/* Average promo and regular product sales and promo lift - how many more units are sold when discounted 
	   compared to when it is regulary priced? 
	   **Based on data from last 3 years**
	   **Promo lift is an absolute change in units, not percentage**
	*/

	promo_lifts AS(
		SELECT
			productkey, 
			SUM(net_revenue) AS net_revenue, 
			SUM(discount_revenue) AS discount_revenue,
			SUM(discount_cost) AS discount_cost,
			AVG(CASE WHEN had_promo THEN units END) AS avg_units_promo,
			AVG(CASE WHEN NOT had_promo THEN units END) AS avg_units_regular,
			(AVG(CASE WHEN had_promo THEN units END) - AVG(CASE WHEN NOT had_promo THEN units END)) AS promo_lift,
			CASE
			  WHEN AVG(CASE WHEN had_promo THEN units END) IS NULL THEN 'No promo history'
			  WHEN AVG(CASE WHEN NOT had_promo THEN units END) IS NULL THEN 'Always on promo'
		 	ELSE 'Comparable'
			END AS promo
		FROM product_monthly 
		WHERE MONTH >= (SELECT MAX(month) FROM product_monthly) - INTERVAL '36 months'
		GROUP BY productkey
		ORDER BY promo_lift DESC 
),

	/*What was the increase percentage in demand during promotional periods relative to regular demand?
	
		0%		Promotion had no effect
		10%		Sold 10% more units - no meaningful effect
		30-50%	Promotion had meaninful response
		50%		Strong promo response
		>100%	Very promo-sensitive
		<0%		Promotion hurt demand
	 */
	promo_lifts_pct AS (
		SELECT
			pl.productkey,
			productname,
			net_revenue,
			discount_revenue,
			discount_cost,
			--By how much did demand increase during promo periods relative to regular demand?
			(100* (avg_units_promo - avg_units_regular ) / NULLIF(avg_units_regular, 0)) AS  promo_lift_pct ,
			pl.avg_units_promo,
			pl.avg_units_regular,
			pl.promo_lift 
		FROM promo_lifts pl
		JOIN product_profit pp ON pp.productkey = pl.productkey  
		WHERE promo = 'Comparable'
		ORDER BY promo_lift_pct DESC
)

SELECT 
	plp.productkey, 
	plp.productname, 
	plp.promo_lift_pct, 
	plp.avg_units_promo,
	plp.avg_units_regular, 
	plp.promo_lift, 
	plp.net_revenue, 
	plp.discount_revenue,
	plp.discount_cost,
	p.subcategoryname
FROM promo_lifts_pct plp
LEFT JOIN product p ON p.productkey = plp.productkey 
;