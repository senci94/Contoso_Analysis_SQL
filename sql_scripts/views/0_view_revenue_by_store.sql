
-- Creates reusable view used by analysis scripts

CREATE OR REPLACE VIEW public.revenue_by_store
AS WITH revenue_by_store AS (
         SELECT store.storekey,
            sales.productkey,
            sum(sales.quantity) AS quantity,
            store.state,
            store.countryname,
            sum(sales.netprice * sales.quantity::double precision * sales.exchangerate) AS total_revenue
           FROM store
             LEFT JOIN sales ON sales.storekey = store.storekey
          WHERE store.status IS NULL
          GROUP BY store.storekey, store.state, store.countryname, sales.productkey
        )
 SELECT storekey,
    productkey,
    quantity,
    state,
    countryname,
    total_revenue
   FROM revenue_by_store;
