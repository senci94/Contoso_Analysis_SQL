# Contoso Business Analysis

## Overview
Analysis of sales performance across regions, channels, products and promotions for an e-commerce company to identify key revenue drivers, promotions effectiveness and potential overstock risks. 
Performed by combining SQL-based data exploration with Power BI visualizations.

## Business Questions
1. **Revenue Trends:** How does net revenue differ across regions and the online channel over time?
2. **Year-over-Year Growth:** Which stores are growing or declining year over year?
3. **Channel Comparison and Performance Analysis:** How do stores perform by region and sales channel?
4. **Subcategory Contributions:** Which subcategories generate high revenue relative to units sold, and which rely on volume?
5. **Promotional Response:**  Which products benefit from promotions and which do not?
6. **Overstock Risk:** Which products have the highest overstock risk based on their low subcategory contribution?

## Analysis Approach

### **1. Revenue Trends**
- Analyzed yearly net revenue trends across regions and online channel
- Calculated Year-over-Year growth percentage in revenue across all regions from 2020-2024
- 2024 (YTD through April)


🖥️ Queries: 
   - [2_net_revenue_region&online.sql](/sql_scripts/2_net_revenue_region&online.sql)
   - [2_yoy_growth_region.sql](/sql_scripts/2_yoy_growth_region.sql)


**📈 Visualization:**

<div align="center">
<img src="Images/regions_net_rev_yoy_growth.png" style="width: 50%">
</div>


📊 **Key Findings:**
- Net revenue from the global online channel began increasing gradually after 2018, with significant growth in 2022
- All regions and online channel experienced a sharp revenue decline in 2020 driven by COVID-19 pandemic
- A further revenue decline occurred in 2023 across most regions, with Italy showing a slight year-over-year increase.

💡 **Business Insights**
- The accelerated growth of online channel suggest prioritizing digital investment and further analysis of online category mix
- 2020 revenue decline highlights vulnerability to external shocks, therefore supporting the need for diversified channel and regional strategies
- Divergence in regional performance in 2023 indicates the need for regions-specific performance reviews

### **2. Year-over-Year Growth (2020 - 2024)**
- Calculated Year-over-Year growth percentage in revenue across all stores including online channel from 2020-2024 
- 2024 (YTD through April)


🖥️ Query: [2_yoy_growth_store.sql](/sql_scripts/2_yoy_growth_store.sql)

**📈 Visualization:**

<div align="center">
<img src="Images/stores_yoy_growth.gif" style="width: 50%; height: auto;">
</div>

*The map provides geographic context for store distribution; some locations may not render due to geocoding behavior of the Power BI map visual.*


📊 **Key Findings:**
- All stores experienced year-over-year growth following COVID-19 downturn, indicating a broad post-pandemic recovery.
- Several french stores recorded exceptionally high YoY growth in 2021-2022; La Reunion showed the strongest rebound driven by a low prior-year baseline.
- Slowest post-pandemic recovery exhibited Enna, the Italian store but followed with a growth in 2023, making it the only revenue-growing store that year.
- NOTE : *Extreme YoY values reflect recovery from unusually low pandemic-period baselines*

💡 **Business Insights**
- The strong post-pandemic rebound observed in several French stores suggests that local commercial or marketing strategies may have accelerated recovery. A focused review of post-pandemic initiatives in these markets could identify practices that are transferable to other regions.
- Conversely, the slower recovery observed in parts of the Italian market highlights the need to assess whether local strategies, operational constraints, or external factors limited performance, in order to mitigate similar future outcomes in those and other regions.



### **3. Channel Comparison and Performance Analysis**
- Analyzed total net revenue, average transaction value, and category-level revenue and quantity across the physical stores and online channel
- Calculated monthly gross profit and gross margin pct per store over the last 12 months of available sales data
- Evaluated stores underperformance by measuring the percentage of operational months in which monthly net revenue, including zero-sale months fell below regional average


🖥️ Queries: 
   - [1_store_vs_online.sql](/sql_scripts/1_store_vs_online.sql)
   - [1_online_cat_revenue.sql](/sql_scripts/1_online_cat_revenue.sql)
   - [1_physical_stores_cat_revenue.sql](/sql_scripts/1_physical_stores_cat_revenue.sql)
   - [2_store_profit_12months.sql](/sql_scripts/2_store_profit_12months.sql)
   - [2_stores_underperf_region_avg_rev.sql](/sql_scripts/2_stores_underperf_region_avg_rev.sql)



**📈 Visualization:**

<div align="center">
<img src="Images/stores_vs_online.png" style="width: 45%; height: auto;"> ....
<img src="Images/stores_performance.png" style="width: 45%; height: auto">
</div>

 
📊 **Key Findings:**
- Physical stores generate higher revenue than the online channel across all major categories, with *Computers* emerging as the primary revenue driver in both channels
- Several physical stores rank among the highest in 12-month average gross margin while simultaneously contributing relatively low gross profit, highlighting a disconnect between margin efficiency and overall profit impact.
- Australia, Germany, and the United States exhibit high variability in store performance, with some stores consistently underperforming relative to their regional average while others significantly outperform it.


💡 **Business Insights:**  
- The online channel shows room for growth compared to physical stores. This suggest focusing on digital marketing, looking into improving delivery cost and delivery time, and testing online-specific promotions to increase online sales.
- Some stores have high gross margin and low gross profit which suggests that they sell efficiently but at low volume. This call for review to understand whether pricing, promotions or product mix is limiting sales and whether volume can be increased without reducing margins.
- Australia, Germany and the United States show large differences in store performance within the same region. This indicates that local factor matters and further review could focus on store location (traffic and population), customer experience, local marketing activity and how well the product mix fits local demand.


### **4. Subcategory Contributions**
- Analyzed average monthly revenue and units sold per subcategory over the last 12 months of sales data
- Calculated each subcategory's share of total revenue and total units sold based on these averages
- Compared revenue share and unit share to identify subcategories driven primarily by value (higher price) versus volume (higher units sold)


🖥️ Query: [3_subcat_cat_demand_baseline&25value_mix.sql](/sql_scripts/3_subcat_cat_demand_baseline&25value_mix.sql)

**📈 Visualization:**

<div align="center">
<img src="Images/subcat_contribution_low-high_value_products.png"  style="width: 50%">
</div>


📊 **Key Findings:**
- High-value subcategories are driven primarily pricing and mix rather than sales volume.
- **Computers** and related subcategories contribute higher share of revenue than units sold which confirms their role as *core value category* for the business.
- Several subcategories rely heavily on unit volume to generate revenue, contributing relatively little value per unit with **Movie DVD** standing out as a strong negative outlier suggesting a possible structural demand decline (long-term reasons cause demand shrinkage, not short-term issues).
- Subcategories near the midpoint show a balanced relationship between revenue and units, indicating stable pricing and demand.


💡 **Business Insights**
- High-value subcategories should prioritize pricing discipline and availability as small pricing changes can have a large revenue impact (avoid aggressive discounting).
- Core computer-related subcategories represent key value drivers and should be prioritized in assortment planning. Consider bundling strategies (e.g. accessories, warranties) to further increase value per transactions.
- Volume driven subcategories are better suited for traffic generation and focus should be on prioritizing availability, assortment depth and service quality.
- Subcategories showing structural decline may require reduced assortment or inventory reallocation toward higher-value products.
- Balanced subcategories present opportunities for targeted pricing and promotion tests to improve either volume or value contribution (optimization rather than aggressive change).



### **5. Promotional Response**
- Identified promotional months where more than 50% of units were sold at a discount with sensitivity testing at 30%, ~50% and 70%  to confirm results are robust to the threshold choice.
- Calculated *average units* sold during promotional and non-promotional periods over the last three years of available sales data along with the total *discount cost* per product and total generated *revenue from discounted units* during promotional periods.
- Measured the percentage change in demand during promotional periods compared to regular periods.



🖥️ Query: [3_product_level_performance%20(promotions).sql](/sql_scripts/3_product_level_performance%20(promotions).sql)

**📈 Visualization:**

<div align="center">
  <img src="Images/promo_increase_top_products_total.png" width="40%">
  <img src="Images/promo_largest_absolute_increase.png" width="40%">
</div>

<div align="center">
  <img src="Images/promo_decrease_top_products_total.png" width="40%">
</div>

 **Selection Criteria:**
- *Products with the largest absolute demand impact were identified based on promo lift (absolute change in units sold), calculated as the difference between average units sold in promotion-dominant months and regular-priced months.*
- *To focus on promotions with meaningful business impact, only products with a promo lift of at least 8 units were included, representing a substantial share of the observed demand increase range.*


📊 **Key Findings:**
- Products with high positive and high negative promotional responses often belong to the same subcategories indicating that promotional effectiveness varies *at the product level*, rather than the category level.
- Highly promotion-sensitive products show very large relative demand increases, primarily driven by low regular-price baseline sales.
- Negative-response products sell substantially better at regular price with promotions significantly reducing demand.
- Products with the largest absolute increase in units sold show moderate percentage lift but strong baseline demand and are generating the highest discounted-unit revenue.


💡 **Business Insights**
- Since products with both strong positive and negative promotional responses often belong to the same subcategories, a one-size-fits-all promotion strategy risks discounting products that do not benefit from it.
- Products that show high promotional sensitivity primarily react due to low regular-price sales and are suitable for targeted, tactical promotions to unlock demand.
- Products with negative promotional response perform better without discounts, indicating that promotions may reduce perceived value or disrupt normal purchasing behavior.
- Products with the largest absolute increase in units sold during promotions represent the *highest business impact opportunities*. Promotions for these products amplify existing demand and generate the highest discounted-unit revenue.





### **6. Overstock Risk**
- Identified subcategories with consecutive three-month decline in demand within the last 12 months of available sales data
- Calculated relative metrics to assess product-level overstock risk, including sales velocity (average monthly units sold), share of the subcategory demand (product contribution) and relative demand rank against peer products in the same subcategory (demand position)
- Flagged products as high overstock risk when they show low sales velocity, low contribution to subcategory demand, and rank in the bottom 25% of products within declining subcategories.


🖥️ Query: [3_product_&_subcat_level_performance_(stock).sql](/sql_scripts/3_product_&_subcat_level_performance_(stock).sql)

**📈 Visualization:**

<div align="center">
<img src="Images/overstock_risk_lv_products.png" width="50%">
</div>


📊 **Key Findings:**
- Although the analyzed subcategories show sustained three-month decline in demand, the majority of products do not represent a high overstock risk.
- High-risk products account for approximately 22% of product within these subcategories and are characterized by low sales velocity (less then one unit sold per month on average), low contribution to subcategory demand (below 1%) and bottom-quartile demand ranking.
- Products with the lowest contribution to subcategory demand are primarily found in higher-priced subcategories such as Refrigerators, Home Theatre Systems and Camcorders.



💡 **Business Insights**
- Since most products within declining subcategories are not high overstock risks, inventory actions should be selective rather than applied broadly across entire subcategories.
- High-risk products tend to be slow-moving, low-impact items, suggesting that excess inventory risk is driven by product-level performance.
- Products with higher price points appear more frequently among low-contribution items, indicating potential price sensitivity. They might be suitable candidates for targeted price testing, selective promotions or inventory reduction strategies.
- Medium risk products should be closely monitored, as further demand decline  could shift them into high-risk status.



## Strategic Recommendations

1. **Adopt a product-level promotion strategy**
   - Target promotions only to products with proven positive demand response; avoid category wide discounting.

2. **Prioritize promotions with real volume impact**
   - Focus promotional spend on products that deliver the largest absolute increase in units sold.

3. **Exclude negative-response products from promotions**
   - Remove products where discounts reduce demand from promotional calendars.

4. **Use promotions selectively for low-volume, high-sensitivity products**
   - Apply short, targeted promotions rather than large-scale campaigns.

5. **Apply targeted inventory actions in declining subcategories**
   - Reduce replenishment only for slow-moving, low-contribution products.

6. **Review pricing and assortment for high-risk, low-contribution products**
   - Test pricing adjustments or consider assortment rationalization for persistent low-demand  items.


## Technical Details
- **Database:** PostgreSQL
- **Analysis Tools:** PostgreSQL, DBeaver
- **Visualizations:** Power BI: file available [here](/contoso_100k_visualisations.pbix) 
- **Dataset SQL-Dump File:** [contoso_100k](/contoso_100k.sql)

## Running Queries:
1. Install PostgreSQL and open pgAdmin.
2. Create a new database named `contoso_100k`.
3. Open the **PSQL Tool** for the database.
4. Restore the dataset by executing the SQL dump file:
   - \i '/path/to/contoso_100k.sql'
5. Create 'revenue_by_store' view used to support analysis from: [0_view_revenue_by_store](/sql_scripts/views/0_view_revenue_by_store.sql)
