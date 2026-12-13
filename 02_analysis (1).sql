-- PART 2: analysis. Run ONE block at a time: highlight it, then press F5.

-- STEP 0 (run first): one row per delivered order.
-- A VIEW is a saved query that you can use like a table.
CREATE OR REPLACE VIEW order_facts AS
WITH item_summary AS (          -- squeeze items into one row per order
    SELECT i.order_id,
           SUM(i.price) AS revenue,
           COUNT(*) AS n_items,
           (ARRAY_AGG(COALESCE(t.product_category_name_english, 'unknown')
                      ORDER BY i.price DESC))[1] AS category
    FROM order_items i
    LEFT JOIN products p ON p.product_id = i.product_id
    LEFT JOIN translation t ON t.product_category_name = p.product_category_name
    GROUP BY i.order_id
),
one_review AS (                 -- keep only the latest review of each order
    SELECT DISTINCT ON (order_id) order_id, review_score
    FROM reviews
    ORDER BY order_id, review_answer_timestamp DESC
)
SELECT o.order_id,
       c.customer_unique_id,
       c.customer_state,
       o.order_purchase_timestamp AS purchased_at,
       DATE_TRUNC('month', o.order_purchase_timestamp)::date AS order_month,
       s.revenue, s.n_items, s.category,
       o.order_delivered_customer_date::date - o.order_estimated_delivery_date::date AS days_late,
       r.review_score
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
LEFT JOIN item_summary s ON s.order_id = o.order_id
LEFT JOIN one_review r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01';

-- Q1: How are sales changing, and is it more orders or bigger orders?
SELECT order_month,
       COUNT(*) AS orders,
       ROUND(SUM(revenue)) AS sales,
       ROUND(AVG(revenue), 1) AS avg_order_value,
       ROUND(100 * (SUM(revenue) / LAG(SUM(revenue)) OVER (ORDER BY order_month) - 1), 1) AS sales_change_pct
FROM order_facts
GROUP BY order_month
ORDER BY order_month;

-- Q2: Which product categories sell the most?
SELECT category, ROUND(SUM(revenue)) AS sales
FROM order_facts
GROUP BY category
ORDER BY sales DESC
LIMIT 10;

-- Q3: Do late orders get more bad reviews (1 or 2 stars)?
SELECT CASE WHEN days_late <= 0 THEN '1. On time'
            WHEN days_late <= 3 THEN '2. 1-3 days late'
            WHEN days_late <= 7 THEN '3. 4-7 days late'
            ELSE '4. 8+ days late' END AS delivery,
       COUNT(*) AS orders,
       ROUND(AVG(review_score), 2) AS avg_score,
       ROUND(100.0 * AVG((review_score <= 2)::int), 1) AS bad_review_pct
FROM order_facts
WHERE review_score IS NOT NULL
GROUP BY 1
ORDER BY 1;

-- Q4: Which states have the most late deliveries?
SELECT customer_state,
       COUNT(*) AS orders,
       ROUND(100.0 * AVG((days_late > 0)::int), 1) AS late_pct,
       ROUND(100.0 * AVG((review_score <= 2)::int), 1) AS bad_review_pct
FROM order_facts
WHERE review_score IS NOT NULL
GROUP BY customer_state
HAVING COUNT(*) >= 500
ORDER BY late_pct DESC;

-- Q5: How many customers come back?
WITH per_customer AS (
    SELECT customer_unique_id, COUNT(*) AS orders
    FROM order_facts
    GROUP BY customer_unique_id
)
SELECT COUNT(*) AS customers,
       COUNT(*) FILTER (WHERE orders > 1) AS repeat_customers,
       ROUND(100.0 * COUNT(*) FILTER (WHERE orders > 1) / COUNT(*), 2) AS repeat_pct
FROM per_customer;

-- Q6: Customer segments (recency, frequency, money)
WITH per_customer AS (
    SELECT customer_unique_id,
           COUNT(*) AS frequency,
           SUM(revenue) AS monetary,
           MAX(purchased_at) AS last_order
    FROM order_facts
    GROUP BY customer_unique_id
),
limits AS (
    SELECT PERCENTILE_CONT(0.8) WITHIN GROUP (ORDER BY monetary) AS big_spend,
           MAX(last_order) + INTERVAL '1 day' AS today
    FROM per_customer
),
labelled AS (
    SELECT p.*,
           CASE WHEN frequency > 1 THEN 'Repeat buyers'
                WHEN today - last_order < INTERVAL '181 days' AND monetary >= big_spend THEN 'Recent big spenders'
                WHEN today - last_order < INTERVAL '181 days' THEN 'Recent one-time'
                WHEN monetary >= big_spend THEN 'Lapsed big spenders'
                ELSE 'Lapsed one-time' END AS segment
    FROM per_customer p CROSS JOIN limits
)
SELECT segment,
       COUNT(*) AS customers,
       ROUND(SUM(monetary)) AS sales,
       ROUND(100 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS sales_share_pct
FROM labelled
GROUP BY segment
ORDER BY sales DESC;

-- Q7: Cohorts. Of customers who started in a month, how many ordered again later?
WITH first_order AS (
    SELECT customer_unique_id, MIN(order_month) AS cohort
    FROM order_facts
    GROUP BY customer_unique_id
),
activity AS (
    SELECT DISTINCT f.cohort, o.customer_unique_id,
           (EXTRACT(YEAR FROM o.order_month) - EXTRACT(YEAR FROM f.cohort)) * 12
           + EXTRACT(MONTH FROM o.order_month) - EXTRACT(MONTH FROM f.cohort) AS months_after
    FROM order_facts o
    JOIN first_order f USING (customer_unique_id)
)
SELECT cohort,
       COUNT(*) FILTER (WHERE months_after = 0) AS new_customers,
       COUNT(*) FILTER (WHERE months_after = 1) AS back_month_1,
       COUNT(*) FILTER (WHERE months_after = 2) AS back_month_2,
       COUNT(*) FILTER (WHERE months_after = 3) AS back_month_3
FROM activity
GROUP BY cohort
ORDER BY cohort;
