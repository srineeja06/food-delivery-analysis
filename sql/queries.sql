-- ---------- 0. OVERVIEW ----------
-- Total orders, revenue, average order value
SELECT COUNT(*) AS total_orders,
       ROUND(SUM(order_value), 0) AS total_revenue,
       ROUND(AVG(order_value), 2) AS avg_order_value
FROM orders;

-- ---------- 1. ORDER TRENDS ----------
-- Orders and revenue by month
SELECT order_month, COUNT(*) AS orders, ROUND(SUM(order_value), 0) AS revenue
FROM orders
GROUP BY order_month ORDER BY order_month;

-- Orders by hour of day
SELECT order_hour, COUNT(*) AS orders
FROM orders
GROUP BY order_hour ORDER BY order_hour;

-- Orders and average order value by day code
SELECT order_day_of_week, COUNT(*) AS orders,
       ROUND(AVG(order_value), 2) AS avg_order_value
FROM orders
GROUP BY order_day_of_week ORDER BY order_day_of_week;

-- Orders by city tier
SELECT city_tier, COUNT(*) AS orders
FROM orders
GROUP BY city_tier ORDER BY city_tier;

-- ---------- 2. DELIVERY TIMES ----------
-- Average delivery time and delay rate by city tier
SELECT city_tier,
       ROUND(AVG(delivery_time_minutes), 1) AS avg_delivery_min,
       ROUND(AVG(delayed_delivery_flag) * 100, 1) AS delayed_pct
FROM orders
WHERE cancellation_flag = 0
GROUP BY city_tier ORDER BY city_tier;

-- Delivery time by distance bucket
SELECT CASE WHEN delivery_distance_km < 10 THEN '1. 0-10 km'
            WHEN delivery_distance_km < 20 THEN '2. 10-20 km'
            WHEN delivery_distance_km < 30 THEN '3. 20-30 km'
            ELSE '4. 30-40 km' END AS distance_bucket,
       COUNT(*) AS orders,
       ROUND(AVG(delivery_time_minutes), 1) AS avg_delivery_min,
       ROUND(AVG(delayed_delivery_flag) * 100, 1) AS delayed_pct
FROM orders
WHERE cancellation_flag = 0
GROUP BY distance_bucket ORDER BY distance_bucket;

-- Actual vs estimated delivery time by hour
SELECT order_hour,
       ROUND(AVG(delivery_time_minutes), 1) AS actual_min,
       ROUND(AVG(estimated_delivery_time), 1) AS estimated_min,
       ROUND(AVG(delivery_time_minutes - estimated_delivery_time), 1) AS avg_gap_min
FROM orders
WHERE cancellation_flag = 0
GROUP BY order_hour ORDER BY order_hour;

-- ---------- 3. CANCELLATIONS ----------
-- Overall cancellation rate
SELECT ROUND(AVG(cancellation_flag) * 100, 2) AS cancel_rate_pct
FROM orders;

-- By city tier
SELECT city_tier, COUNT(*) AS orders,
       ROUND(AVG(cancellation_flag) * 100, 2) AS cancel_rate_pct
FROM orders
GROUP BY city_tier ORDER BY city_tier;

-- By hour
SELECT order_hour, ROUND(AVG(cancellation_flag) * 100, 2) AS cancel_rate_pct
FROM orders
GROUP BY order_hour ORDER BY order_hour;

-- By distance bucket
SELECT CASE WHEN delivery_distance_km < 10 THEN '1. 0-10 km'
            WHEN delivery_distance_km < 20 THEN '2. 10-20 km'
            WHEN delivery_distance_km < 30 THEN '3. 20-30 km'
            ELSE '4. 30-40 km' END AS distance_bucket,
       ROUND(AVG(cancellation_flag) * 100, 2) AS cancel_rate_pct
FROM orders
GROUP BY distance_bucket ORDER BY distance_bucket;

-- By traffic level (4 equal-sized groups)
SELECT quartile,
       ROUND(MIN(traffic_level_score), 1) AS from_value,
       ROUND(MAX(traffic_level_score), 1) AS to_value,
       ROUND(AVG(cancellation_flag) * 100, 2) AS cancel_pct,
       ROUND(AVG(delayed_delivery_flag) * 100, 2) AS delayed_pct
FROM (SELECT *, NTILE(4) OVER (ORDER BY traffic_level_score) AS quartile FROM orders)
GROUP BY quartile ORDER BY quartile;

-- By weather severity (4 equal-sized groups)
SELECT quartile,
       ROUND(MIN(weather_severity_score), 1) AS from_value,
       ROUND(MAX(weather_severity_score), 1) AS to_value,
       ROUND(AVG(cancellation_flag) * 100, 2) AS cancel_pct,
       ROUND(AVG(delayed_delivery_flag) * 100, 2) AS delayed_pct
FROM (SELECT *, NTILE(4) OVER (ORDER BY weather_severity_score) AS quartile FROM orders)
GROUP BY quartile ORDER BY quartile;

-- By promo code, premium customer and weekend/festival
SELECT promo_code_used, premium_customer_flag, festival_or_weekend_flag,
       COUNT(*) AS orders,
       ROUND(AVG(cancellation_flag) * 100, 2) AS cancel_pct
FROM orders
GROUP BY promo_code_used, premium_customer_flag, festival_or_weekend_flag
ORDER BY cancel_pct DESC;

-- ---------- 4. CUSTOMER RATINGS AND REFUNDS ----------
-- Rating: on-time vs delayed deliveries
SELECT delayed_delivery_flag, COUNT(*) AS orders,
       ROUND(AVG(customer_rating), 2) AS avg_customer_rating
FROM orders
WHERE cancellation_flag = 0
GROUP BY delayed_delivery_flag;

-- Rating by delivery time bucket
SELECT CASE WHEN delivery_time_minutes <= 30 THEN '1. 0-30 min'
            WHEN delivery_time_minutes <= 60 THEN '2. 31-60 min'
            WHEN delivery_time_minutes <= 90 THEN '3. 61-90 min'
            ELSE '4. 90+ min' END AS time_bucket,
       COUNT(*) AS orders,
       ROUND(AVG(customer_rating), 2) AS avg_customer_rating
FROM orders
WHERE cancellation_flag = 0
GROUP BY time_bucket ORDER BY time_bucket;

-- Refund rate: delayed vs on-time
SELECT delayed_delivery_flag,
       ROUND(AVG(refund_flag) * 100, 2) AS refund_rate_pct
FROM orders
GROUP BY delayed_delivery_flag;