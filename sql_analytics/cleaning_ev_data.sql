use indofast_analytics;


-- Let's first inspect all the tables

select * from stations s  limit 20;
select * from batteries b  limit 50;
select * from customers c limit 100;
select * from maintenance_records mr  limit 100;
select * from charging_sessions cs  limit 200;
select * from swap_transactions st  limit 200;
-- 1. In stations table, the city and state looks inconsistent. May need to be cleaned;
-- 2. On first look batteries table looks clean have to inspect further;
-- 3. In customer table, city looks inconsistent;
-- 4. Maintenance table looks clean but need to identify if there are any records 
-- are marked resolved but the resolved time is not mentioned: Such cases may 
-- be filled with mean during dashboarding, also if repair cost is null then the
-- record is of not much use to us
-- 5.In the charging table, there are some null in charging cost this may be replaced 
-- with mean or removed
-- 6. Swap table looks clean.




-- A. Let's try cleaning stations table:
SELECT DISTINCT BINARY city 
FROM stations 
ORDER BY BINARY city;

update stations 
set city = CONCAT(
        UPPER(SUBSTRING(city, 1, 1)),
        LOWER(SUBSTRING(city, 2, LENGTH(city))));

select distinct s.state  from stations s order by s.state ;

-- Fixing Bengaluru for city consistency
update stations s 
set city = "Bengaluru"
where city="banglore" or city="Bangalore";

-- B. Let's check the batteries table:

select distinct b.manufacturer  from batteries b order by b.manufacturer ;
-- Empty string as maufacturer
select b.battery_id , b.battery_serial ,b.battery_model  from batteries b where b.manufacturer ="";
-- It's not impacting our goal, may be (Fun of EDA)


select distinct b.battery_model   from batteries b order by b.battery_model;
-- white spaces before some models
update batteries 
set battery_model= TRIM(battery_model)

ALTER TABLE maintenance_records  DROP CONSTRAINT maintenance_records_ibfk_1;

ALTER table maintenance_records
add CONSTRAINT `maintenance_records_ibfk_1` FOREIGN KEY (`battery_id`) REFERENCES `batteries` (`battery_id`)
on delete cascade;

ALTER TABLE swap_transactions  DROP CONSTRAINT swap_transactions_ibfk_3, drop constraint swap_transactions_ibfk_4;

ALTER table swap_transactions
 add CONSTRAINT `swap_transactions_ibfk_3` FOREIGN KEY (`old_battery_id`) REFERENCES `batteries` (`battery_id`) 
 on delete cascade,
 add CONSTRAINT `swap_transactions_ibfk_4` FOREIGN KEY (`new_battery_id`) REFERENCES `batteries` (`battery_id`)
  on delete cascade;

ALTER TABLE charging_sessions   DROP CONSTRAINT charging_sessions_ibfk_1;

ALTER table charging_sessions
add  CONSTRAINT `charging_sessions_ibfk_1` FOREIGN KEY (`battery_id`) REFERENCES `batteries` (`battery_id`) 
on delete cascade;

delete from batteries b where b.current_soh <0 or b.current_soc <0 or b.cycle_count <0;

update batteries b 
set battery_model = 'Fleet-Max'
where b.battery_model = 'FleetMax';


-- C. Let's check customers table:
select distinct city from customers c ;

update customers c 
set city = trim(city)

-- Fixing Bengaluru for city consistency
update customers c
set city = "Bengaluru"
where city="banglore" or city="Bangalore";

-- lets capitalize the first letter and rest small case
update customers c 
set city=CONCAT(
        UPPER(SUBSTRING(city, 1, 1)),
        LOWER(SUBSTRING(city, 2, LENGTH(city))))
        
update customers c
set city = "Hyderabad"
where city="Hyd";

select  c.fleet_name , COUNT(*)  from customers c group by c.fleet_name ;
select * from customers c where c.fleet_name = "";

update customers 
set fleet_name=null
where fleet_name = "";

update customers 
set subscription_plan = null
where subscription_plan = "";

-- Now city column looks consistent and clean
-- Let's check subscription
select distinct c.subscription_plan from customers c ;

-- Looks clean but there are some customers without any kind of subscription. May be useful later.

select distinct issue_type from maintenance_records mr order by issue_type;

select mr.maintenance_id  from maintenance_records mr where mr.battery_id is null or mr.station_id is null;

select distinct mr.root_cause  from maintenance_records mr order by root_cause;

-- Looks clean





-- 1. Disable foreign key checks
SET FOREIGN_KEY_CHECKS = 0;

-- 2. Truncate the table
TRUNCATE TABLE batteries;

-- 3. Re-enable foreign key checks (IMPORTANT)
SET FOREIGN_KEY_CHECKS = 1;









