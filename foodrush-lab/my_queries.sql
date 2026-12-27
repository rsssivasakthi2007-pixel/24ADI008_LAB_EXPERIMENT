-- 24ADI008 Lab 1 · Exercise 2: my answers
-- Name:SIVASAKTHI S            Roll number:24BAD112
-- Write each query under its heading, run it in psql or pgAdmin, and check it against the "Check" column of the manual.

-- Q1 Revenue per restaurant (delivered orders only), highest first
SELECT
    r.name AS restaurant,
    COUNT(o.order_id) AS orders,
    SUM(ot.order_amount) AS revenue
FROM restaurants r
JOIN orders o
    ON r.restaurant_id = o.restaurant_id
JOIN order_totals ot
    ON o.order_id = ot.order_id
WHERE ot.status = 'DELIVERED'
GROUP BY r.restaurant_id, r.name
ORDER BY revenue DESC;
-- Check:
-- Number of rows: 12
-- First row: Biryani Hub | 81 | 39180.00

-- Q2 Loyal customers: 20 or more delivered orders
SELECT
    c.customer_id,
    c.name,
    COUNT(o.order_id) AS delivered_orders
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_totals ot
    ON o.order_id = ot.order_id
WHERE ot.status = 'DELIVERED'
GROUP BY c.customer_id, c.name
HAVING COUNT(o.order_id) >= 20
ORDER BY delivered_orders DESC;
-- Check:
-- Number of rows: 6
-- First row: 62 | Arjun T | 42

-- Q3 Dishes that were never ordered

SELECT
    d.dish_id,
    d.dish_name
FROM dishes d
LEFT JOIN order_items oi
    ON d.dish_id = oi.dish_id
WHERE oi.dish_id IS NULL
ORDER BY d.dish_id;
-- Check:
-- Number of rows: 2
-- First row: 42 | Dragon Special Soup

-- Q4 Average order value by customer segment (use a CTE)
WITH customer_orders AS (
    SELECT
        c.segment,
        ot.order_amount
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_totals ot ON o.order_id = ot.order_id
    WHERE ot.status = 'DELIVERED'
)
SELECT
    segment,
    COUNT(*) AS total_orders,
    ROUND(AVG(order_amount), 2) AS avg_order_value
FROM customer_orders
GROUP BY segment
ORDER BY segment;
-- Check:
-- Number of rows: 3
-- First row: Family | 223 | 353.09

-- Q5 Top 2 dishes by quantity sold within each restaurant (RANK window)
WITH dish_qty AS (
    SELECT
        r.name AS restaurant,
        d.dish_name,
        SUM(oi.qty) AS qty_sold
    FROM restaurants r
    JOIN dishes d ON d.restaurant_id = r.restaurant_id
    JOIN order_items oi ON oi.dish_id = d.dish_id
    GROUP BY r.name, d.dish_name
),
ranked AS (
    SELECT
        restaurant,
        dish_name,
        qty_sold,
        RANK() OVER (
            PARTITION BY restaurant
            ORDER BY qty_sold DESC
        ) AS dish_rank
    FROM dish_qty
)
SELECT restaurant, dish_name, qty_sold
FROM ranked
WHERE dish_rank <= 2
ORDER BY restaurant, dish_rank;
-- Check:
-- Number of rows: 25
-- First row: Anna Mess | Idli | 80

-- Q6 Daily revenue with running total

SELECT
    order_ts::date AS day,
    SUM(order_amount) AS daily_revenue,
    SUM(SUM(order_amount)) OVER (
        ORDER BY order_ts::date
    ) AS running_revenue
FROM order_totals
WHERE status = 'DELIVERED'
GROUP BY order_ts::date
ORDER BY day;
-- Check:
-- Number of rows: 21
-- First row: 2026-12-01 | 12490.00 | 12490.00

-- Q7 Day-over-day change in order count (LAG)
WITH daily_orders AS (
    SELECT
        order_ts::date AS day,
        COUNT(*) AS total_orders
    FROM orders
    GROUP BY order_ts::date
)
SELECT
    day,
    total_orders,
    LAG(total_orders) OVER (ORDER BY day) AS previous_day_orders,
    total_orders - LAG(total_orders) OVER (ORDER BY day) AS order_change
FROM daily_orders
ORDER BY day;
-- Check:
-- Number of rows: 21
-- First row: 2026-12-01 | 38 | NULL | NULL

-- Q8 Delivery speed bands per vehicle type

SELECT
    r.vehicle,
    COUNT(*) FILTER (WHERE o.delivery_minutes <= 25) AS fast_deliveries,
    COUNT(*) FILTER (WHERE o.delivery_minutes BETWEEN 26 AND 40) AS normal_deliveries,
    COUNT(*) FILTER (WHERE o.delivery_minutes > 40) AS late_deliveries,
    ROUND(AVG(o.delivery_minutes), 1) AS avg_delivery_minutes
FROM orders o
JOIN riders r
    ON o.rider_id = r.rider_id
WHERE o.status = 'DELIVERED'
GROUP BY r.vehicle
ORDER BY r.vehicle;
-- Check:
-- Number of rows: 3
-- First row: Bicycle | 13 | 129 | 188 | 41.1

-- Q9 Big orders: more than twice the customer's own average order value

SELECT
    ot.order_id,
    o.customer_id,
    ot.order_amount
FROM order_totals ot
JOIN orders o
    ON ot.order_id = o.order_id
WHERE ot.status = 'DELIVERED'
AND ot.order_amount > (
    SELECT AVG(ot2.order_amount)
    FROM order_totals ot2
    JOIN orders o2
        ON ot2.order_id = o2.order_id
    WHERE o2.customer_id = o.customer_id
      AND ot2.status = 'DELIVERED'
)
ORDER BY ot.order_id;
-- Check:
-- Number of rows: 331
-- First row: 1004 | 44 | 330.00

-- Q10 Revenue by city and cuisine with subtotals (ROLLUP)

SELECT
    r.city,
    r.cuisine,
    SUM(ot.order_amount) AS revenue
FROM restaurants r
JOIN orders o
    ON r.restaurant_id = o.restaurant_id
JOIN order_totals ot
    ON o.order_id = ot.order_id
WHERE ot.status = 'DELIVERED'
GROUP BY ROLLUP (r.city, r.cuisine)
ORDER BY r.city NULLS LAST, r.cuisine NULLS LAST;
-- Check:
-- Number of rows: 13
-- First row: Coimbatore | Biryani | 39180.00

-- C1 (challenge) Busiest hour on weekdays and on weekends
WITH hourly_orders AS (
    SELECT
        CASE
            WHEN EXTRACT(ISODOW FROM order_ts) IN (6, 7)
            THEN 'Weekend'
            ELSE 'Weekday'
        END AS day_type,
        EXTRACT(HOUR FROM order_ts) AS order_hour,
        COUNT(*) AS total_orders
    FROM orders
    GROUP BY day_type, order_hour
),
ranked AS (
    SELECT
        day_type,
        order_hour,
        total_orders,
        RANK() OVER (
            PARTITION BY day_type
            ORDER BY total_orders DESC
        ) AS rnk
    FROM hourly_orders
)
SELECT day_type, order_hour, total_orders
FROM ranked
WHERE rnk = 1
ORDER BY day_type;
-- Check:
-- Number of rows: 2
-- First row: Weekday | 20 | 78

-- C2 (challenge) Each rider's share of all delivered orders

SELECT
    r.rider_id,
    r.name,
    COUNT(o.order_id) AS delivered_orders,
    ROUND(
        COUNT(o.order_id) * 100.0 /
        SUM(COUNT(o.order_id)) OVER (),
        1
    ) AS percentage_share
FROM riders r
JOIN orders o
    ON r.rider_id = o.rider_id
WHERE o.status = 'DELIVERED'
GROUP BY r.rider_id, r.name
ORDER BY r.rider_id;
-- Check:
-- Number of rows: 15
-- First row: 1 | Kavya P | 58 | 7.0