/* Order Volume Analysis Queries
stakeholder (Operation manager)

" 1) We are trying to understand our order volume in detail. So we can measure store performance and benchmark growth."

i).What is the total number of unique orders placed so far? 
ii).How has this order volume changed month over month and year over year? 
iii).Can we identify peak and off-peak ordering days? 
iv).How do order volumes vary of the day of week (weekdays and weekends)? 
v).What is the average number of orders per customer? 
vi).Who are top repeat customers driving the order volume? 
vii).Can you also project the expected order growth trend based on historical data? 
*/

#i)Ans :-
select count(distinct order_id) from orders;

#ii)Ans:-
WITH MonthlyOrders AS (
SELECT
YEAR(order_date) AS year,
MONTH(order_date) AS month,
COUNT(order_id) AS order_count
FROM orders
GROUP BY year, month
),
GrowthAnalysis AS (
SELECT
year,
month,
order_count,
LAG(order_count) OVER (ORDER BY year, month) AS prev_month_count
FROM MonthlyOrders
)
SELECT
year,
month,
order_count,
prev_month_count,
ROUND(((order_count - prev_month_count) * 100.0 / NULLIF(prev_month_count, 0)), 2) AS mom_growth_percentage
FROM GrowthAnalysis;

#iii)Ans:-
SELECT DATE_FORMAT(order_date, '%W') AS weekday,
count(distinct order_id) as total_orders
from orders
group by 1 order by total_orders;

#iv)Ans:-
SELECT 
    date_format(order_date,"%W") AS day_name,
    CASE 
        WHEN DAYOFWEEK(order_date) IN (1, 7) THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,
    COUNT(*) AS total_orders
FROM orders
GROUP BY day_name, day_type
ORDER BY FIELD(day_name, 
'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday');

#v)Ans:-
SELECT AVG(order_count) AS avg_orders_per_customer
FROM (
    SELECT customer_id, COUNT(*) AS order_count
    FROM orders
    GROUP BY customer_id
) t;

#vi)Ans:-
select c.first_name,count(*) AS order_count from orders
left join customers c on orders.customer_id = c.customer_id
group by c.customer_id 
order by order_count desc limit 3;

#vii)
WITH monthly_data AS (
    SELECT 
        YEAR(order_date) AS year,
        MONTH(order_date) AS month,
        COUNT(*) AS order_count
    FROM orders
    GROUP BY year, month
),
growth AS (
    SELECT *,
        LAG(order_count) OVER (ORDER BY year, month) AS prev_orders
    FROM monthly_data
),
avg_growth AS (
    SELECT AVG((order_count - prev_orders) / prev_orders) AS avg_growth_rate
    FROM growth
    WHERE prev_orders IS NOT NULL
)
SELECT 
    (SELECT MAX(order_count) FROM monthly_data) * (1 + avg_growth_rate) 
    AS projected_next_month_orders
FROM avg_growth;

 