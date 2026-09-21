# Extended bussiness case studies
/*Top 10 customers by spending
Stakeholder (Customer retention manager)
/* Who are our top 10 customer based on total spend?
we want to reward them as loyalty offers. */
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    SUM(p.price * od.quantity) AS total_spent
FROM customers c
JOIN orders o 
    ON c.customer_id = o.customer_id
JOIN order_details od 
    ON o.order_id = od.order_id
JOIN pizzas p 
    ON od.pizza_id = p.pizza_id
GROUP BY c.customer_id, customer_name
ORDER BY total_spent DESC
LIMIT 10;

/* Orders by weekday
stakeholder (marketing team)
Which days of the week is busiest for orders
Do customer orders on weekend?
*/

# i) Day-wise Order Distribution
SELECT 
    DAYNAME(order_date) AS day_name,
    COUNT(*) AS total_orders
FROM orders
GROUP BY day_name
ORDER BY FIELD(day_name, 
'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday');

#ii)Weekday vs Weekend Analysis
SELECT 
    CASE 
        WHEN DAYOFWEEK(order_date) IN (1, 7) THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,
    COUNT(*) AS total_orders
FROM orders

GROUP BY day_type;

/* Avrage order size
Stakeholder (supply chanin manager)
" What's the avrage number of pizzas per order?
this helps us in planning inventoery an staffing."
*/

SELECT 
    ROUND(SUM(quantity) * 1.0 / COUNT(DISTINCT order_id), 2) AS avg_pizzas_per_order
FROM order_details;

/* Seasonal trends
stakeholer  (operations manager):

"Do we see peak sales in certain month or holidays?
this will help us in manage seasonal demand."
*/

SELECT 
    DATE_FORMAT(o.order_date, '%Y-%m') AS month,
    SUM(od.quantity) AS total_pizzas
FROM orders o
JOIN order_details od 
    ON o.order_id = od.order_id
GROUP BY month
ORDER BY month;

/* Revenue by pizza size
Stakeholder (finance head)
"what is revenue contribution of each pizza
size (S,M,L,XL,XXL)?" */

SELECT 
    p.size,
    SUM(od.quantity * p.price) AS revenue,
    ROUND(
        SUM(od.quantity * p.price) * 100.0 / 
        SUM(SUM(od.quantity * p.price)) OVER (), 
    2) AS revenue_pct
FROM pizzas p
JOIN order_details od 
    ON p.pizza_id = od.pizza_id
GROUP BY p.size
ORDER BY revenue DESC;

/* customer segmentation
stakeholer (customer insights team)
"Do our high-level customers prefer premium pizzas
or regular pizzas? we want to personalize marketing."
*/
WITH customer_spending AS (
    SELECT 
        c.customer_id,
        SUM(p.price * od.quantity) AS total_spent
    FROM customers c
    JOIN orders o 
        ON c.customer_id = o.customer_id
    JOIN order_details od 
        ON o.order_id = od.order_id
    JOIN pizzas p 
        ON od.pizza_id = p.pizza_id
    GROUP BY c.customer_id
),
segmented_customers AS (
    SELECT *,
        CASE 
            WHEN total_spent >= (
                SELECT AVG(total_spent) FROM customer_spending
            ) THEN 'High Value'
            ELSE 'Regular Customer'
        END AS customer_segment
    FROM customer_spending
),
pizza_type_classification AS (
    SELECT 
        pizza_id,
        CASE 
            WHEN price >= 20 THEN 'Premium'
            ELSE 'Regular'
        END AS pizza_category
    FROM pizzas
)
SELECT 
    sc.customer_segment,
    ptc.pizza_category,
    SUM(od.quantity) AS total_orders
FROM segmented_customers sc
JOIN orders o 
    ON sc.customer_id = o.customer_id
JOIN order_details od 
    ON o.order_id = od.order_id
JOIN pizza_type_classification ptc 
    ON od.pizza_id = ptc.pizza_id
GROUP BY sc.customer_segment, ptc.pizza_category
ORDER BY sc.customer_segment, total_orders DESC;

/* Repeat customer rate
 Stakeholer(Crm head - customer relationship manager
 "We want to measure customer loyalty. Can you calculate the percentage
 of repeat customers (customers who placed more then one order)
 versus one time buyer? this will help us design relationship campaign."	
 */
 WITH customer_orders AS (
    SELECT 
        customer_id,
        COUNT(order_id) AS total_orders
    FROM orders
    GROUP BY customer_id
)
SELECT 
    CASE 
        WHEN total_orders > 1 THEN 'Repeat Customer'
        ELSE 'One-Time Customer'
    END AS customer_type,
    COUNT(*) AS customer_count,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 
        2
    ) AS percentage
FROM customer_orders
GROUP BY customer_type;