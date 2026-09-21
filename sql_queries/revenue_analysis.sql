/* Total revenue from pizza sales
Stakeholder (Finance Team)
We need to report monthly revenue to management.
can you calculate total revenue genrated from all pizza sales
considering price * quantity from each orer?
*/



select sum(od.quantity * p.price) as total_revenue from order_details as od
left join pizzas as p on  p.pizza_id = od.pizza_id;

/* Highest prize pizza  
Stakeholder (Menu manager)

Our premium pizza must be correctly prizedd.Can you find out which pizza
has highest prize on our menu and confirm its category an size.
*/

select pt.name,pt.category,p.size,p.price from pizzas
as p join pizza_types as pt on p.pizza_type_id = pt.pizza_type_id
order by p.price desc;

/* most common pizza size order 
Stakeholder (Logistic manager)
To optmize packaging and raw material supplay, i need to know
which size (S.M,L,XL,XXL)ordered the most?
*/

Select p.size,
    COUNT(*) AS pizza_count from pizzas as p 
join order_details as od on p.pizza_id = od.pizza_id
group by p.size 
order by pizza_count desc;
# Large size pizza order the most
 

     
/* Top 5 most order pizza types
Stakeholder (Product head)
We want to promote our top selling pizza. can you 
provide top 5 pizza types order by quantity along with the 
exact number of unit sold */

SELECT 
    pt.name AS pizza_type,
    SUM(od.quantity) AS total_units_sold
FROM order_details od
JOIN pizzas p 
    ON od.pizza_id = p.pizza_id
JOIN pizza_types pt 
    ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY total_units_sold DESC
LIMIT 5;  

select * from pizza_types;
select * from pizzas;
select * from order_details;

/* 6 Total quantity by pizza category
Stakeholder (MArketing Manager)
We run prmotions based on categories (classic,veggie,supreme,chiken)
can you calculate total number of pizzas sold in each category,
so we can planned targeted campaingns? */

SELECT 
    pt.category,
    SUM(od.quantity) AS total_pizzas_sold
FROM pizza_types pt
JOIN pizzas p 
    ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od 
    ON p.pizza_id = od.pizza_id
GROUP BY pt.category
ORDER BY total_pizzas_sold DESC;

/* Orders by Hour of the day
Stakeholder (Operations head)
When are customers ordering the most? Do they Prefer lunch (12-2 pm)
Evening (6-pm), or late night? Please give me distribution
of orders by hours of the day so we can ajust staffing.
*/

SELECT 
    HOUR(order_time) AS order_hour,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_hour
ORDER BY order_hour;

/* categorywise pizza distribution
Stakeholder (product strategy team)
which categories like (Veggie,supreme,chiken) dominate
our menu sales? can you prepare breakdown of order per cayegory with precentage share? */
SELECT 
    pt.category,
    SUM(od.quantity) AS total_pizzas,
    ROUND(
        SUM(od.quantity) * 100.0 / SUM(SUM(od.quantity)) OVER (), 
        2
    ) AS percentage_share
FROM pizza_types pt
JOIN pizzas p 
    ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od 
    ON p.pizza_id = od.pizza_id
GROUP BY pt.category
ORDER BY total_pizzas DESC;
			
/* Avrage pizza orer per day
Stakeholder (ceo)
i want to see that our daily demand is consistent	
Can you group order by date and tell me avrage number of orders per day?
*/

SELECT 
    order_date,
    COUNT(*) AS daily_orders,
    AVG(COUNT(*)) OVER () AS avg_orders_per_day
FROM orders
GROUP BY order_date
ORDER BY order_date;

/* Top 3 pizzas by revenue
Stakeholder (finance team)
We need to know which pizzas are our biggest revenue drivers
Please provie top 3 pizzas by revenue generated */
SELECT 
    p.pizza_id,
    SUM(p.price * od.quantity) AS total_revenue
FROM pizzas p
JOIN order_details od 
    ON p.pizza_id = od.pizza_id
GROUP BY p.pizza_id
ORDER BY total_revenue DESC
LIMIT 3;
 
# Avanced analysis

/* Revenue Contribution per pizza
Stakeholder (CFO)
"For our revenue mix analysis. i need to know what percentage
of total revenue each pizza contributes.
this will show which item carry bussiness."
*/
SELECT 
    pt.name AS pizza_name,
    SUM(p.price * od.quantity) AS total_revenue,
    ROUND(
        SUM(p.price * od.quantity) * 100.0 
        / SUM(SUM(p.price * od.quantity)) OVER (), 
        2
    ) AS revenue_percentage
FROM order_details od
JOIN pizzas p 
    ON od.pizza_id = p.pizza_id
JOIN pizza_types pt 
    ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY total_revenue DESC;

/* Cumulative revenue over time
Stakeholder (Board of director)
"We want to see how our cumulative revenue has grown month by month
since launch.can you prepare cumulative revenue trend line?"
*/

WITH monthly_revenue AS (
    SELECT 
        DATE_FORMAT(o.order_date, '%Y-%m') AS month,
        SUM(p.price * od.quantity) AS revenue
    FROM orders o
    JOIN order_details od 
        ON o.order_id = od.order_id
    JOIN pizzas p 
        ON od.pizza_id = p.pizza_id
    GROUP BY month
)
SELECT 
    month,
    revenue,
    SUM(revenue) OVER (ORDER BY month) AS cumulative_revenue
FROM monthly_revenue;

/* Top 3 pizzas by category (Revenue based)
Stakeholer (product head)
within each pizza category which  3 pizzas bring the most revenue?
this will help us to which pizzas to promote or expand." */
WITH pizza_revenue AS (
    SELECT 
        pt.category,
        pt.name AS pizza_name,
        SUM(p.price * od.quantity) AS total_revenue
    FROM order_details od
    JOIN pizzas p 
        ON od.pizza_id = p.pizza_id
    JOIN pizza_types pt 
        ON p.pizza_type_id = pt.pizza_type_id
    GROUP BY pt.category, pt.name
),
ranked_pizzas AS (
    SELECT *,
        RANK() OVER (
            PARTITION BY category 
            ORDER BY total_revenue DESC
        ) AS rank_in_category
    FROM pizza_revenue
)
SELECT 
    category,
    pizza_name,
    total_revenue
FROM ranked_pizzas
WHERE rank_in_category <= 3;
