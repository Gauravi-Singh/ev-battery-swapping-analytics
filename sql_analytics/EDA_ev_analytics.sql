use indofast_analytics;

-- Now let's start EDA:

select sum(st.payment_amount) from swap_transactions st where st.status ='Completed';

select MAX(st.swap_time ) from swap_transactions st ;

select st.* from swap_transactions st where st.customer_id =42072 order by st.swap_time desc;

select * from customers where customer_id = 1  ;

-- 1. Which station generates the most revenue?
-- 2. Which stations are underutilized?
-- 3. Which city needs another station?
-- 4. Which stations experience frequent downtime?

with
SwappingRevenue AS (
    SELECT 
        station_id, 
        SUM(payment_amount) AS revenue_from_swapping
    FROM swap_transactions
    WHERE status = 'Completed'
    GROUP BY station_id
)
SELECT 
    s.station_id,
    s.station_name ,
    s.city ,
    COALESCE(sw.revenue_from_swapping, 0) AS revenue_from_swapping
FROM stations s
LEFT JOIN SwappingRevenue sw ON s.station_id = sw.station_id
ORDER BY revenue_from_swapping DESC
LIMIT 20;

-- 67	Tambaram Station,	chennai generates the most revenue;

-- Based on Network Average


WITH StationUsage AS (
    SELECT
        s.station_id,
        s.station_name,
        s.city,
        COUNT(st.swap_id) AS total_swaps,
        COUNT(st.swap_id) /
            COUNT(DISTINCT DATE(st.swap_time)) AS avg_daily_swaps
    FROM stations s
    LEFT JOIN swap_transactions st
        ON s.station_id = st.station_id
        AND st.status = 'Completed'
        AND st.swap_time >= (
            SELECT DATE_SUB(MAX(swap_time), INTERVAL 30 DAY)
            FROM swap_transactions
        )
    GROUP BY
        s.station_id,
        s.station_name,
        s.city
),
NetworkAverage AS (
    SELECT AVG(avg_daily_swaps) AS network_avg
    FROM StationUsage
)
SELECT
    su.station_id,
    su.station_name,
    su.city,
    ROUND(su.avg_daily_swaps,2) AS avg_daily_swaps,
    ROUND(na.network_avg,2) AS network_average,
    ROUND((su.avg_daily_swaps/na.network_avg)*100,2) AS utilization_percent,
    CASE
        WHEN su.avg_daily_swaps < na.network_avg*0.70
            THEN 'Underutilized'
        WHEN su.avg_daily_swaps > na.network_avg*1.30
            THEN 'Highly Utilized'
        ELSE 'Optimal'
    END AS utilization_status
FROM StationUsage su
CROSS JOIN NetworkAverage na
ORDER BY utilization_percent;


--  3. Which city needs another station?

WITH CityDemand AS (
    SELECT
        s.city,
        COUNT(DISTINCT s.station_id) AS total_stations,
        COUNT(st.swap_id) AS swaps_last_30_days,
        AVG(s.capacity) AS avg_capacity
    FROM stations s
    LEFT JOIN swap_transactions st
        ON s.station_id = st.station_id
        AND st.status='Completed'
        AND st.swap_time >= (
            SELECT DATE_SUB(MAX(swap_time), INTERVAL 30 DAY)
            FROM swap_transactions
        )
    GROUP BY s.city
)
SELECT
    city,
    total_stations,
    ROUND(swaps_last_30_days / total_stations,2) AS actual_swaps_per_station,
    ROUND(avg_capacity * 2*30,2) AS expected_swaps_per_station,
    ROUND(
        (swaps_last_30_days / total_stations) /
        (avg_capacity * 2*30) * 100,
        2
    ) AS utilization_percent
FROM CityDemand
ORDER BY utilization_percent DESC;



-- 4. Which stations experience frequent downtime?

SELECT
    s.station_id,
    s.station_name,
    COUNT(*) AS maintenance_events,
    ROUND(
        AVG(
            TIMESTAMPDIFF(
                HOUR,
                reported_time,
                resolved_time
            )
        ),
        2
    ) AS avg_repair_hours
FROM stations s
JOIN maintenance_records mr
ON mr.station_id = s.station_id
WHERE mr.status = 'Resolved'
GROUP BY
    s.station_id,
    s.station_name
ORDER BY avg_repair_hours DESC;



-- 5. Which battery model performs best?
-- 6. Which batteries should be replaced?
-- 7. What is the degradation rate?
-- 8. How many batteries are idle?

SELECT
    b.battery_model,
    COUNT(DISTINCT b.battery_id) AS total_batteries,
    ROUND(AVG(b.current_soh),2) AS avg_soh,
    ROUND(AVG(b.cycle_count),0) AS avg_cycles,
    COUNT(m.maintenance_id) AS maintenance_events,
    ROUND(
        COUNT(m.maintenance_id) /
        COUNT(DISTINCT b.battery_id),
        2
    ) AS maintenance_per_battery
FROM batteries b
LEFT JOIN maintenance_records m
ON b.battery_id = m.battery_id
GROUP BY b.battery_model
ORDER BY
    avg_soh DESC,
    maintenance_per_battery ASC;


-- To be replaced
SELECT
    battery_id,
    battery_model,
    current_soh,
    cycle_count,
    status
FROM batteries
WHERE
    (current_soh < 71
    and cycle_count > 2100)
    OR status='Retired'
ORDER BY
    current_soh,
    cycle_count DESC;

-- Degradation

SELECT
    battery_model,
    ROUND(
        AVG(
            (100-current_soh)/
            NULLIF(cycle_count,0)
        ),
        4
    ) AS soh_loss_per_cycle
FROM batteries
GROUP BY battery_model
ORDER BY soh_loss_per_cycle;

-- Currently Idle at the time of data extraction
select count(*) as idle_batteries
from batteries b where b.status ="Available";


-- Idle and not swapped once in the latest 30 days

SELECT
    COUNT(*) AS idle_batteries
FROM batteries b
WHERE b.status='Available'
AND NOT EXISTS
(
    SELECT 1
    FROM swap_transactions st
    WHERE st.new_battery_id=b.battery_id
    AND st.swap_time>=(
        SELECT DATE_SUB(
            MAX(swap_time),
            INTERVAL 30 DAY
        )
        FROM swap_transactions
    )
);

-- Currently Idle batteries in each station

select
	s.station_id ,
    s.station_name,
    COUNT(*) AS idle_batteries
FROM batteries b
JOIN stations s
ON s.station_id=b.current_station_id
WHERE b.status='Available'
GROUP BY s.station_id , s.station_name
ORDER BY idle_batteries DESC;


-- 9. Which subscription generates the most revenue?
-- 10. Which fleet is most active?
-- 11. Customer retention
-- 12. Active vs inactive customers


WITH revenue_from_customer AS (
    SELECT
        customer_id, 
        SUM(payment_amount) AS revenue
    FROM swap_transactions
    WHERE status = 'Completed'
    GROUP BY customer_id
)
SELECT 
    c.subscription_plan , 
    COALESCE(SUM(r.revenue), 0) AS revenue_from_subscription
FROM customers c 
LEFT JOIN revenue_from_customer r ON c.customer_id = r.customer_id
GROUP BY c.subscription_plan 
ORDER BY revenue_from_subscription desc;


-- Revenue from each fleet
WITH revenue_from_customer AS (
    SELECT
        customer_id, 
        SUM(payment_amount) AS revenue
    FROM swap_transactions
    WHERE status = 'Completed'
    GROUP BY customer_id
)
SELECT 
    c.fleet_name, 
    COALESCE(SUM(r.revenue), 0) AS revenue_from_fleet
FROM customers c 
LEFT JOIN revenue_from_customer r ON c.customer_id = r.customer_id
WHERE c.fleet_name IS NOT NULL
GROUP BY c.fleet_name 
ORDER BY revenue_from_fleet DESC;

-- Most active fleets

WITH customer_activity AS (
    SELECT
        customer_id, 
        count(swap_id) AS total_activity
    FROM swap_transactions
    GROUP BY customer_id
)
SELECT 
    c.fleet_name, 
    COALESCE(SUM(ca.total_activity), 0) AS fleet_activity
FROM customers c 
LEFT JOIN customer_activity ca ON c.customer_id = ca.customer_id
WHERE c.fleet_name IS NOT NULL
GROUP BY c.fleet_name 
ORDER BY fleet_activity DESC;


-- Which customers swapped recurringly provided they swapped atleast once?

WITH customers_swaps AS (
    SELECT
        customer_id,
        COUNT(swap_id) AS total_swaps
    FROM swap_transactions 
    GROUP BY customer_id
)
SELECT 
    AVG(CASE WHEN total_swaps > 1 THEN 1 ELSE 0 END) * 100 AS customer_retention_pct
FROM customers_swaps;

-- Active v/s inactive customers

WITH active_customers AS (
    SELECT DISTINCT customer_id
    FROM swap_transactions
)
SELECT 
    COUNT(ac.customer_id) AS active_users,
    SUM(CASE WHEN ac.customer_id IS NULL THEN 1 ELSE 0 END) AS inactive_users
FROM customers c
LEFT JOIN active_customers ac 
    ON c.customer_id = ac.customer_id;


-- 13. Revenue trend
-- 14. Average swap time
-- 15. Revenue by city
-- 16. Revenue by customer type
-- 17. Revenue by battery model
-- 18. Peak hours

-- Yearly revenue trend
select
YEAR(st.swap_time ) as `Year`,
SUM(st.payment_amount) as revenue
from swap_transactions st 
where st.status ='Completed'
group by `Year`  
order by `Year`;

-- Monthly revenue trend

SELECT 
    MONTHNAME(st.swap_time) AS `Month`,
    SUM(st.payment_amount) AS revenue
FROM swap_transactions st 
WHERE st.status = 'Completed'
GROUP BY MONTH(st.swap_time), MONTHNAME(st.swap_time)
ORDER BY MONTH(st.swap_time);

-- Daily Revenue Trend

SELECT 
     DAYNAME(swap_time) as `Day`,
    COUNT(swap_id) AS total_swaps
FROM swap_transactions
WHERE status = 'Completed'
GROUP BY 
     DAYOFWEEK(swap_time), `Day` 
ORDER BY  
    DAYOFWEEK(swap_time);

-- Revenue from city

WITH revenue_from_station AS (
    SELECT
        station_id , 
        SUM(payment_amount) AS revenue
    FROM swap_transactions
    WHERE status = 'Completed'
    GROUP BY station_id
)
SELECT 
    s.city, 
    COALESCE(SUM(r.revenue),0) AS revenue_from_city
FROM stations s  
LEFT JOIN revenue_from_station r ON s.station_id = r.station_id 
GROUP BY s.city 
ORDER BY revenue_from_city DESC;


-- Revenue from each customer type

WITH revenue_from_customer AS (
    SELECT
        customer_id, 
        SUM(payment_amount) AS revenue
    FROM swap_transactions
    WHERE status = 'Completed'
    GROUP BY customer_id
)
SELECT 
    c.customer_type, 
    COALESCE(SUM(r.revenue), 0) AS revenue_from_customer_type
FROM customers c 
LEFT JOIN revenue_from_customer r ON c.customer_id = r.customer_id
GROUP BY c.customer_type 
ORDER BY revenue_from_customer_type desc;

-- Revenue for each battery model


with revenue_by_battery_model as (
	select 
		st.new_battery_id as battery_id,
		SUM(payment_amount) as revenue
	from 
		swap_transactions st 
	where st.status ='Completed'
	group by battery_id 
)
select 
b.battery_model ,
SUM(rb.revenue ) as revenue_by_model
from 
batteries b 
left join 
revenue_by_battery_model rb
on b.battery_id =rb.battery_id 
group by b.battery_model
order by revenue_by_model desc;


-- Peak Hours

SELECT 
    HOUR(swap_time) AS hour_of_day,
    COUNT(swap_id) AS total_swaps
FROM swap_transactions
-- Optional: If you only want to count successful swaps, uncomment the line below
-- WHERE status = 'Completed'
GROUP BY HOUR(swap_time)
ORDER BY total_swaps DESC;


-- 19. Average charging time
-- 20. Charging cost
-- 21. Yearly Energy consumption trend

SELECT 
    AVG(TIMESTAMPDIFF(MINUTE, start_time, end_time)/60) AS avg_charging_hours
FROM 
    charging_sessions;


select
YEAR(cs.end_time ) as `YEAR`,
SUM(cs.energy_added )
from
charging_sessions cs
where end_time is not null
group by `YEAR` 
order by `YEAR`;


select
YEAR(cs.end_time ) as `YEAR`,
SUM(cs.charging_cost )
from
charging_sessions cs
where end_time is not null
group by `YEAR` 
order by `YEAR`;



-- 22. Total maintenance cost

WITH maintenance_cost AS (
    SELECT 
        mr.station_id,
        SUM(mr.repair_cost) AS maintenance_cost 
    FROM maintenance_records mr 
    GROUP BY mr.station_id
),
charging_cost AS (
    SELECT 
        cs.station_id,
        SUM(cs.charging_cost) AS charging_cost 
    FROM charging_sessions cs 
    GROUP BY cs.station_id
), 
revenue AS (
    SELECT 
        st.station_id,
        SUM(st.payment_amount) AS revenue 
    FROM swap_transactions st 
    WHERE st.status = 'Completed' 
    GROUP BY st.station_id
) 
SELECT 
    r.station_id, 
    r.revenue, 
    COALESCE(cc.charging_cost, 0) AS charging_cost,
    COALESCE(m.maintenance_cost, 0) AS maintenance_cost, 
    (r.revenue - COALESCE(m.maintenance_cost, 0) - COALESCE(cc.charging_cost, 0)) AS profit 
FROM revenue r 
LEFT JOIN maintenance_cost m ON m.station_id = r.station_id 
LEFT JOIN charging_cost cc ON cc.station_id = r.station_id 
ORDER BY profit DESC;


-- Net Profit

with  charging as (
select sum(cs.charging_cost ) as total_charging_cost 
from charging_sessions cs 
where cs.charging_status = "Completed"),
maintenance as (
	select sum(mr.repair_cost) as total_repair_cost
	from maintenance_records mr
	where status = "Resolved"
),
revenue as (
	    SELECT 
        SUM(st.payment_amount) AS revenue 
	    FROM swap_transactions st 
	    WHERE st.status = 'Completed' 
)
select
	r.revenue - (m.total_repair_cost + c.total_charging_cost) as net_profit
from
charging c
join 
revenue r
join 
maintenance m;





































