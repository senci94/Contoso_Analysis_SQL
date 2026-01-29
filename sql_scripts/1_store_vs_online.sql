
-- Total revenue and average transaction value (ATV) by channel

	SELECT 
		CASE 
			WHEN st.state = 'Online' THEN 'Online'
			ELSE 'Physical Stores'
		END AS channel,
		COUNT(*) AS transactions,
		SUM(s.quantity * s.netprice * s.exchangerate) AS total_revenue,
		SUM(s.quantity * s.netprice * s.exchangerate) / COUNT(*) AS avg_transaction_revenue
	FROM sales s
	LEFT JOIN store st ON s.storekey = st.storekey
	WHERE st.status IS NULL
	GROUP BY channel

	

