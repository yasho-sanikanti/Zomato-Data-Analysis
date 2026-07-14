# CREATE DATABASE FOR ZOMATO RESTAURANT ANLYSIS

create database Zomato_Restaurant;
use Zomato_Restaurant;
show tables;
desc calendar;
desc country;
desc currency;
desc main;



# QUESTION 1 RELATION BETWEEN TABLES

alter table country
add primary key(CountryID);

alter table main
add primary key(RestaurantID);

alter table main
add constraint FK_country
foreign key(CountryID)
references country(CountryID);



# QUESTION 2 CREATE CALENDAR

create table calendar(
 Datekey_Opening date primary key,
 Year_ int,
 Month_No int,
 Month_Full_Name varchar(50),
 Quarter_ varchar(50),
 YearMonth varchar(50),
 Weekday_No int,
 Weekday_Name varchar(50),
 Financial_Month varchar(50),
 Financial_Quarter varchar(50));
 
 
 set session cte_max_recursion_depth = 10000;

  insert into Calendar
 with recursive datelist as (
 select min(Datekey_Opening) as dt from main
 
 union all
 
 select date_add(dt,interval 1 day)
 from datelist
 where dt < (select max(Datekey_Opening) from main))
 

 select dt as Datekey,
 year(dt),
 month(dt),
 monthname(dt),
 concat('Q',quarter(dt)),
 date_format(dt,"%Y-%b"),
 dayofweek(dt),
 dayname(dt),
 concat('FM',
 case 
 when month(dt) >=4 then month(dt) -3
 else month(dt)+9
 end),
 
 concat("FQ-",
 case
 when month(dt) between 3 and 6 then 1
 when month(dt) between 7 and 9 then 2
 when month(dt) between 10 and 12 then 3
 else 4
 end )
from datelist ;
 
 select * from calendar;
 
 
 
 # QUESTION  3 CONVERT THE RATE IN USD
 
 select m.RestaurantID,
 m.Currency,
 m.Average_Cost_for_two,
 c.USD_Rate,
 round((m.Average_Cost_for_two*c.USD_Rate),1) as Cost_in_USD
 from main m 
 inner join currency c
 on m.Currency = c.Currency ;



# QUESTION 4 RESTAURANT COUNT ON THE BASIS OF CITY AND COUNTRY
 
 select c.Countryname,
 m.City,
 count(m.RestaurantID) as No_of_Restaurant
 from main m
 inner join Country c 
  using(CountryID)
  group by c.Countryname,m.City
  order by No_of_Restaurant desc ;
 


# QUESTION 5 NUMBER OF RESTAURANT OPENING BASED ON YEAR, QUARTER AND MONTH

select c.Year_,
c.Quarter_,
c.Month_No,
count(m.RestaurantID) as Number_of_Restaurant
from main m
inner join Calendar c 
Using(Datekey_Opening)
group by c.Year_,
c.Quarter_,
c.Month_No
order by Number_of_Restaurant desc ;



# QUESTION 6 NUMBER OF RESTAURANT BASED ON AVERAGE RATING

select 
round(avg(Rating),1)as Average_Rating,
count(RestaurantID) as Number_of_Restaurant
from main
group by round(Rating-1)
order by Average_Rating ;


select * from main;
# QUESTION 7 AVERAGE PRICE BUCKET FOR EVERY RESTAURANT FALL IN 

select 
case 
when (Average_Cost_for_two*USD_Rate) <10 then '0-10'
when (Average_Cost_for_two*USD_Rate) between 10 and 50 then '10-50'
when (Average_Cost_for_two*USD_Rate) between 50 and 100 then '50-100'
when (Average_Cost_for_two*USD_Rate) between 100 and 150 then '100-150'
when (Average_Cost_for_two*USD_Rate) between 150 and 200 then '150-200'
when (Average_Cost_for_two*USD_Rate) between 200 and 250 then '200-250'
when (Average_Cost_for_two*USD_Rate) between 250 and 300 then '250-300'
when (Average_Cost_for_two*USD_Rate) between 300 and 350 then '300-350'
when (Average_Cost_for_two*USD_Rate) between 350 and 400 then '350-400'
else '400+'
end as Price_Bucket,
count(m.RestaurantID) as Number_of_Restaurant
from main m 
inner join currency c
using(Currency)
group by Price_Bucket
order by Price_Bucket ;


select * from main;
# QUESTION 8 % OF TABLE BOOKING AVAILABILITY

select Has_Table_booking,
count(RestaurantID) as Number_of_Restaurant,
round(count(RestaurantID)*100/sum(count(RestaurantID)) over(),2) as Percentage
from main
group by Has_Table_booking;



# QUESTION 9 % OF ONLINE DELIVERY AVAILABILITY

select Has_Online_delivery,
count(RestaurantID) as Number_of_Restaurant,
round(count(RestaurantID)*100/sum(count(RestaurantID)) over(),2) as Percentage
from main
group by Has_Online_delivery;



# QUESTION 10 MULTIPLE KPIs 

# NUMBER OF RESATAURANT BY CITY

select City,
count(RestaurantID) as Number_of_restaurant
from main
group by City
order by Number_of_restaurant desc
limit 10;

# NUMBER OF RESTAURANT BY CUISINES

select Cuisines,
count(RestaurantID) as Number_of_restaurant
from main
group by Cuisines
order by Number_of_restaurant desc
limit 10;

# AVERAGE RATING BY CITY TOP 5 AND LEAST 5 

select City,
round(avg(Rating),2) as Average_Rating
from main
group by city
order by Average_Rating desc
limit 5;

select City,
round(avg(Rating),2) as Average_Rating
from main 
group by City
order by Average_Rating
limit 5;

# AVERAGE RATING
select avg(Rating) as Avg_Rating 
from main;

# TOTAL RESTAURANT 
select count(RestaurantID) as Total_Restaurant
from main;

# TOTAL CITIES
select count(distinct City) as Total_Cities
from main;

# TOTAL CUISINES
select Count(distinct Cuisines) as Total_Cuisines
from main;

# TOTAL COUNTRY
select count(distinct CountryID) as Total_Country
from main;


