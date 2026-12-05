-- 1 How many users are there
select Count(Distinct user_id) 
from clique_bait.users;



-- 2 How many cookies does each user have on average
with cookies_counts as (
select user_id , count (cookie_id) as Counts
from clique_bait.users
group by user_id
)
select Avg(Counts)
from cookies_counts;



-- 3 What is the unique number of visits by all users per month
select Extract (month from event_time ) as month ,count(Distinct visit_id ) as Visits
from clique_bait.events
group by Extract (month from event_time )
order by Extract (month from event_time );



-- 4 What is the number of events for each event type
select ei.event_name , count(event_time)
from clique_bait.event_identifier ei left join  clique_bait.events ee
using(event_type)
group by ei.event_name ;



-- 5 What is the percentage of visits which have a purchase event  
 SELECT 
  ROUND(
    100.0  COUNT(DISTINCT CASE WHEN event_type = 3 THEN visit_id END) 
     NULLIF(COUNT(DISTINCT visit_id), 0), 
    2
  ) AS percentage_of_purchase
FROM clique_bait.events;



-- 6 What is the percentage of visits which view the checkout page but do not have a purchase event

 with visit_summary as 
(
select 
 visit_id , 
 max(case when page_id = 12 And event_type = 1 then 1 else 0 END) as viewed_checkout,
 max (case when event_type = 3 then 1 else 0 end ) as made_purchase 
from clique_bait.events
group by visit_id
)

select
ROUND(	
  100.0COUNT(CASE when viewed_checkout = 1 And made_purchase = 0 then 1 end )
     NULLIF(Count(visit_id),0)
             ,2) 

from visit_summary;



-- 7 What are the top 3 pages by number of views
select p.page_name , count(e.visit_id) as visits
from clique_bait.events  e join clique_bait.page_hierarchy p
using(page_id)
where e.event_type = 1
group by p.page_name 
order by visits desc
limit 3 ;


-- 8 What is the number of views and cart adds for each product category
select 
	ph.product_category ,
    SUM (  Case when event_type = 1 then 1 else 0 End) as PageViews,
    SUM (  Case when Event_type = 2 then 1 else 0 End ) as Add_to_Cart
from  clique_bait.events e  join clique_bait.page_hierarchy  ph 
using(page_id)
WHERE product_category is not NUll 
group by ph.product_category;

-- 9 What are the top 3 products by purchases
WITH cte AS (
  SELECT 
    visit_id,
    page_id,
    product_id,
    page_name
  FROM clique_bait.events 
  JOIN clique_bait.page_hierarchy 
    USING (page_id)
  WHERE event_type = 2 
    AND visit_id IN (
      SELECT visit_id 
      FROM clique_bait.events 
      WHERE event_type = 3
    )
)
SELECT 
  product_id,
  page_name,
  COUNT(visit_id) AS purchases
FROM cte
GROUP BY product_id, page_name
ORDER BY purchases DESC
LIMIT 3;




