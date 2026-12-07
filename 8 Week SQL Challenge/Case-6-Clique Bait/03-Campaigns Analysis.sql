DROP TABLE IF EXISTS campaign_analysis;
CREATE TEMP TABLE campaign_analysis AS 

with visit_events as 
(
  select 
  	u.user_id,
  	e.visit_id,
  	MIN(e.event_time) as visit_start_time,
  	SUM(case when event_type = 1  then 1 Else 0 END) as page_views,
  	SUM(case when event_type = 2  then 1 Else 0 END) as cart_adds,
  	MAX(case when event_type = 3  then 1 Else 0 END) as purchase,
  	SUM(case when event_type = 4  then 1 Else 0 END) as impression,
  	SUM(case when event_type = 5  then 1 Else 0 END) as click,
  	STRING_AGG(CASE WHEN e.event_type = 2 THEN ph.page_name END, ', ' ORDER BY 		e.sequence_number) AS cart_products
  	
  from clique_bait.events e join clique_bait.users u 
  using(cookie_id) left join clique_bait.page_hierarchy ph using(page_id)
  GROUP BY u.user_id, e.visit_id
)

SELECT 
	ve.user_id,
    ve.visit_id,
    ve.visit_start_time,
    ve.page_views,
    ve.cart_adds,
    ve.purchase,
    ci.campaign_name,
    ve.impression,
    ve.click,
    ve.cart_products
from visit_events ve left join clique_bait.campaign_identifier ci
ON ve.visit_start_time BETWEEN ci.start_date AND ci.end_date;

SELECT * FROM campaign_analysis ;

SELECT 
  COUNT(*) AS total_visits, 
  COUNT(DISTINCT user_id) AS total_users 
FROM campaign_analysis;





select 
	 (CASE
          	WHEN impression > 0 AND CLICK > 0 THEN  'Clicked Ad'
     		WHEN impression > 0 AND CLICK = 0 THEN 'Impression Only'
            WHEN impression = 0 AND CLICK = 0 THEN 'No Impression'
            END ) AS Segmentation ,
      Count( DISTINCT user_id) AS UNIQUE_USERS,
      COUNT(visit_id) AS total_visits,
      ROUND(AVG(page_views),2)  AS AVG_PAGE_VIEWS,
      ROUND(AVG(cart_adds),2) AS AVG_Cart_Adds,
      ROUND(100.0*sum(purchase) / count(visit_id) , 2) AS Purchase_Rate
from campaign_analysis
WHERE campaign_name IS NOT NULL
GROUP BY Segmentation;
      
       
   
-- 1. Ad Clicks Drive the Highest Conversion Uplift:

-- Visits where users clicked an ad (Clicked Ad) achieved an 89.65% purchase rate—representing a +51.73 percentage point uplift (2.36x higher) compared to unexposed visits (No Impression at 37.92%), and a +23.43 percentage point uplift over users who only viewed the ad (Impression Only at 66.22%).



-- 2. Ad Impressions Alone Boost Engagement and Purchase Intent:

-- Users in the Impression Only segment recorded a 66.22% purchase rate (+28.30 percentage points above No Impression), alongside higher average page views (6.46 vs. 4.98) and cart additions (2.34 vs. 1.49). Ad visibility alone increases on-site browsing depth and buying intent even without an immediate click.



-- 3. High Ad Engagement Contrasts with Limited Campaign Reach:

-- Across all 3,052 visits during active campaign periods, 75.5% (2,305 visits) occurred without any ad impression. However, whenever an ad was displayed (747 visits), 80.2% (599 visits) resulted in a click—indicating strong creative appeal that warrants expanding ad reach and impression frequency.   



SELECT 

	COALESCE(campaign_name,'NO campaign') as campaign_name ,
    Count( DISTINCT user_id) AS UNIQUE_USERS,
    COUNT(visit_id) AS total_visits,
    SUM(impression) AS impressions,
    ROUND( 100.0 * SUM(CLICK)/ NULLIF(SUM(impression),0) ,2) AS CTR_rate ,
    SUM(purchase) AS purchases , 
    ROUND( 100.0 * SUM(purchase) / COUNT(DISTINCT visit_id) , 2) AS purchase_Rate

from campaign_analysis
Group by campaign_name




-- 4. Campaign Volume vs. Efficiency Trade-Off: 

-- Half Off - Treat Your Shellf(ish) drove the vast majority of campaign traffic and conversions—generating 2,388 visits and 1,180 purchases (78.2% of total campaign purchases) due to its longer active window. In terms of efficiency, BOGOF - Fishing For Compliments achieved the highest ad CTR (84.62%) but the lowest visit-to-purchase conversion rate (48.85%), whereas 25% Off - Living The Lux Life had the lowest CTR (77.88%) yet led active campaigns in overall purchase rate (50.00%).





-- 5. Aggregate Campaign Conversion vs. Baseline (Simpson's Paradox):
                                               
-- Despite ad-clickers converting at 89.65%, overall campaign purchase rates (48.85%–50.00%) sat slightly below the NO campaign baseline (52.34%). Because 75.5% of visits during campaign periods never received an ad impression (converting at only 37.92%), the unexposed majority diluted the aggregate campaign conversion rate—reinforcing that expanding impression reach is the primary lever for overall lift.
    
    
    
    
    
-- 6. Attribution & Tracking Gap Outside Campaign Windows (Data Quality Note):
                                               
-- Visits categorized under NO campaign still logged 129 ad impressions and a 79.84% CTR, indicating that ad placements likely remained active outside the official start_date and end_date boundaries defined in campaign_identifier.   











