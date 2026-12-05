





-- Product-Level Summary Table :

Drop table if exists product_summary;

CREATE TEMP TABLE product_summary AS
with helper_cte as 
(
  select visit_id 
  from clique_bait.events  
  where event_type = 3 
)
select 
	product_category,
    page_name,
    product_id,
    sum(case when event_type = 1 then 1 else 0 end) as views,
    sum(case when event_type = 2 then 1 else 0 end) as Add_to_cart,
    sum(Case when event_type = 2 AND visit_id   IN (SELECT visit_id FROM helper_cte ) THEN 1 ELSE 0  END ) as purchases,
    SUM(Case when event_type = 2 AND visit_id not in (select visit_id from helper_cte) then 1 ELSE 0 END ) as abandoned
    
from clique_bait.page_hierarchy ph join clique_bait.events e
using(page_id)
where product_category is not null
group by product_category,page_name,product_id;


SELECT * FROM product_summary;



-- Category-Level Summary Table:

Drop table if exists Category_summary;

Create Temp TABLE Category_summary AS
select 
	product_category,sum(views) as views ,sum(Add_to_cart) as Add_to_Carts,
    sum(purchases) as purchases,
    sum(abandoned) as abandoned
from product_summary 
group by product_category ; 


select * from Category_summary;
    


-- Which product had the most views, cart adds and purchases?
with ranked_metrics as 
(
select 
  page_name,
  views,
  Add_to_cart,
  purchases,
  MAX(views) OVER() as MAX_Views,
  MAX(Add_to_cart) OVER() as MAX_Adds,
  MAX(purchases) OVER() as MAX_purchases
  
FROM product_summary  
)

select * 
from ranked_metrics
where views = MAX_Views OR Add_to_cart = MAX_Adds OR purchases = MAX_purchases ;


-- Which product was most likely to be abandoned?
Select
	page_name ,
    ROUND(100.0 *abandoned / Add_to_cart ,2) AS percentage_to_be_abandoned
from product_summary
order by percentage_to_be_abandoned desc;



-- Which product had the highest view to purchase percentage?
Select
	page_name ,
    ROUND(100.0 *purchases / views ,2) AS percentage_views_to_purchases
from product_summary
order by percentage_views_to_purchases desc
limit 1 ;


-- What is the average conversion rate from view to cart add?
select ROUND(AVG(100.0 * Add_to_cart / views),2) AS AVG_CONV_RATE_VIEWS_TO_AddCarts
from product_summary; 





-- What is the average conversion rate from cart add to purchase?

select ROUND(AVG(100.0 * purchases  / Add_to_cart),2) AS AVG_CONV_RATE_AddCarts_TO_Purchases
from product_summary ;



