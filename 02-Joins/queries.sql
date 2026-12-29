-- ============================================================================
-- Module 02: Joins
-- Dataset:   Brazilian E-Commerce Public Dataset by Olist
-- File:      queries.sql
-- Engine:    PostgreSQL 14+
-- ============================================================================

-- ============================================================================
-- SECTION 1: DATA PROFILING / ROW COUNTS ACROSS RELATIONAL TABLES
-- ============================================================================

-- Q1.1: What are the row counts of all nine loaded tables?
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL SELECT 'product_category_translation', COUNT(*) FROM product_category_translation;


-- ============================================================================
-- SECTION 2: INNER JOINS (CORE FULFILLMENT & REVENUE PIPELINE)
-- ============================================================================

-- Q2.1: Which English product categories generate the highest delivered
-- gross merchandise value (GMV) and order volume?
SELECT
    pct.product_category_name_english       AS category_en,
    COUNT(DISTINCT oi.order_id)             AS delivered_orders,
    COUNT(*)                                AS units_sold,
    ROUND(SUM(oi.price)::NUMERIC, 2)        AS item_revenue,
    ROUND(SUM(oi.freight_value)::NUMERIC, 2) AS freight_revenue,
    ROUND(AVG(oi.price)::NUMERIC, 2)        AS avg_unit_price
FROM orders AS o
INNER JOIN order_items AS oi
    ON oi.order_id = o.order_id
INNER JOIN products AS p
    ON p.product_id = oi.product_id
INNER JOIN product_category_translation AS pct
    ON pct.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY pct.product_category_name_english
ORDER BY item_revenue DESC
LIMIT 20;

-- Q2.2: What are the top 15 customer-state to seller-state shipping corridors
-- by order count and average delivery duration in days?
SELECT
    c.customer_state,
    s.seller_state,
    COUNT(DISTINCT o.order_id)                                              AS order_count,
    ROUND(
        AVG(EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_purchase_timestamp)) / 86400.0)::NUMERIC,
        2
    )                                                                       AS avg_delivery_days
FROM orders AS o
INNER JOIN customers AS c
    ON c.customer_id = o.customer_id
INNER JOIN order_items AS oi
    ON oi.order_id = o.order_id
INNER JOIN sellers AS s
    ON s.seller_id = oi.seller_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state, s.seller_state
ORDER BY order_count DESC
LIMIT 15;


-- ============================================================================
-- SECTION 3: LEFT JOINS & ANTI-JOINS (FINDING MISSING RELATIONSHIPS)
-- ============================================================================

-- Q3.1: Which orders exist without any customer review, broken down by status?
SELECT
    o.order_status,
    COUNT(*)                                                AS total_orders,
    COUNT(r.review_id)                                      AS reviewed_orders,
    COUNT(*) FILTER (WHERE r.review_id IS NULL)             AS unreviewed_orders
FROM orders AS o
LEFT JOIN order_reviews AS r
    ON r.order_id = o.order_id
GROUP BY o.order_status
ORDER BY unreviewed_orders DESC;

-- Q3.2: Anti-join — which orders have NO payment record at all?
SELECT
    o.order_id,
    o.order_status,
    o.order_purchase_timestamp,
    c.customer_city,
    c.customer_state
FROM orders AS o
INNER JOIN customers AS c
    ON c.customer_id = o.customer_id
LEFT JOIN order_payments AS op
    ON op.order_id = o.order_id
WHERE op.order_id IS NULL
ORDER BY o.order_purchase_timestamp ASC;

-- Q3.3: Which products have a category name in Portuguese that is missing
-- from the English translation lookup table?
SELECT
    p.product_category_name,
    COUNT(*) AS product_count
FROM products AS p
LEFT JOIN product_category_translation AS pct
    ON pct.product_category_name = p.product_category_name
WHERE pct.product_category_name IS NULL
GROUP BY p.product_category_name
ORDER BY product_count DESC;


-- ============================================================================
-- SECTION 4: RIGHT JOIN (ENSURING FULL COVERAGE OF DIMENSION RECORDS)
-- ============================================================================

-- Q4.1: Using RIGHT JOIN, verify whether any sellers in the sellers master
-- table have zero recorded sales in order_items.
SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(oi.order_id) AS items_sold
FROM order_items AS oi
RIGHT JOIN sellers AS s
    ON s.seller_id = oi.seller_id
GROUP BY s.seller_id, s.seller_city, s.seller_state
HAVING COUNT(oi.order_id) = 0
ORDER BY s.seller_state ASC, s.seller_id ASC;

-- Q4.2: Using RIGHT JOIN, list all English translation entries and check
-- how many catalog products map to each entry (including unused entries).
SELECT
    pct.product_category_name,
    pct.product_category_name_english,
    COUNT(p.product_id) AS catalog_product_count
FROM products AS p
RIGHT JOIN product_category_translation AS pct
    ON pct.product_category_name = p.product_category_name
GROUP BY pct.product_category_name, pct.product_category_name_english
ORDER BY catalog_product_count ASC, pct.product_category_name_english ASC
LIMIT 20;


-- ============================================================================
-- SECTION 5: FULL OUTER JOIN (TWO-SIDED RECONCILIATION)
-- ============================================================================

-- Q5.1: Reconcile total seller footprint versus customer footprint by state
-- (surfaces states with only buyers, only sellers, or both).
WITH customer_by_state AS (
    SELECT
        customer_state AS state_code,
        COUNT(*)       AS customer_count
    FROM customers
    GROUP BY customer_state
),
seller_by_state AS (
    SELECT
        seller_state AS state_code,
        COUNT(*)     AS seller_count
    FROM sellers
    GROUP BY seller_state
)
SELECT
    COALESCE(cbs.state_code, sbs.state_code)    AS state_code,
    COALESCE(cbs.customer_count, 0)             AS customer_count,
    COALESCE(sbs.seller_count, 0)               AS seller_count,
    CASE
        WHEN cbs.state_code IS NULL THEN 'seller_only'
        WHEN sbs.state_code IS NULL THEN 'customer_only'
        ELSE 'both'
    END                                         AS market_coverage
FROM customer_by_state AS cbs
FULL OUTER JOIN seller_by_state AS sbs
    ON sbs.state_code = cbs.state_code
ORDER BY COALESCE(cbs.customer_count, 0) DESC;


-- ============================================================================
-- SECTION 6: SELF JOINS (MARKET BASKET, REPEAT BUYERS, SAME-CITY NETWORKS)
-- ============================================================================

-- Q6.1: Market basket analysis — which distinct product pairs are most
-- frequently co-purchased inside the exact same order?
SELECT
    oi1.product_id              AS product_a_id,
    oi2.product_id              AS product_b_id,
    COUNT(DISTINCT oi1.order_id) AS shared_order_count
FROM order_items AS oi1
INNER JOIN order_items AS oi2
    ON oi1.order_id = oi2.order_id
   AND oi1.product_id < oi2.product_id
GROUP BY oi1.product_id, oi2.product_id
HAVING COUNT(DISTINCT oi1.order_id) >= 3
ORDER BY shared_order_count DESC
LIMIT 20;

-- Q6.2: Repeat buyers — find pairs of distinct orders placed by the same
-- customer_unique_id where the second purchase occurred within 30 days.
SELECT
    c1.customer_unique_id,
    o1.order_id                                                              AS first_order_id,
    o2.order_id                                                              AS second_order_id,
    o1.order_purchase_timestamp                                              AS first_order_at,
    o2.order_purchase_timestamp                                              AS second_order_at,
    ROUND(
        (EXTRACT(EPOCH FROM (o2.order_purchase_timestamp - o1.order_purchase_timestamp)) / 86400.0)::NUMERIC,
        1
    )                                                                        AS days_between_orders
FROM customers AS c1
INNER JOIN orders AS o1
    ON o1.customer_id = c1.customer_id
INNER JOIN customers AS c2
    ON c2.customer_unique_id = c1.customer_unique_id
   AND c2.customer_id <> c1.customer_id
INNER JOIN orders AS o2
    ON o2.customer_id = c2.customer_id
   AND o2.order_purchase_timestamp > o1.order_purchase_timestamp
   AND o2.order_purchase_timestamp <= o1.order_purchase_timestamp + INTERVAL '30 days'
ORDER BY days_between_orders ASC
LIMIT 25;


-- ============================================================================
-- SECTION 7: AVOIDING JOIN FANOUT (PRE-AGGREGATION BEFORE JOINING)
-- ============================================================================

-- Q7.1: Compare total item value against total payment value per order
-- WITHOUT multiplying rows between 1:N order_items and 1:N order_payments.
WITH item_totals AS (
    SELECT
        order_id,
        SUM(price + freight_value) AS expected_total
    FROM order_items
    GROUP BY order_id
),
payment_totals AS (
    SELECT
        order_id,
        SUM(payment_value) AS paid_total
    FROM order_payments
    GROUP BY order_id
)
SELECT
    o.order_id,
    o.order_status,
    ROUND(COALESCE(it.expected_total, 0)::NUMERIC, 2)                       AS expected_total,
    ROUND(COALESCE(pt.paid_total, 0)::NUMERIC, 2)                           AS paid_total,
    ROUND((COALESCE(pt.paid_total, 0) - COALESCE(it.expected_total, 0))::NUMERIC, 2) AS variance
FROM orders AS o
LEFT JOIN item_totals AS it
    ON it.order_id = o.order_id
LEFT JOIN payment_totals AS pt
    ON pt.order_id = o.order_id
WHERE ABS(COALESCE(pt.paid_total, 0) - COALESCE(it.expected_total, 0)) > 0.05
ORDER BY ABS(COALESCE(pt.paid_total, 0) - COALESCE(it.expected_total, 0)) DESC
LIMIT 25;


-- ============================================================================
-- SECTION 8: REFERENTIAL & EDGE-CASE AUDIT CHECKS
-- ============================================================================

-- Q8.1: Check for orders with NULL product categories, items missing from
-- orders (should be 0 due to FK), and multi-review orders.
SELECT
    COUNT(*) FILTER (WHERE p.product_category_name IS NULL) AS order_items_with_null_category,
    (SELECT COUNT(*) FROM (
        SELECT order_id FROM order_reviews GROUP BY order_id HAVING COUNT(*) > 1
    ) AS multi_rev)                                         AS orders_with_multiple_reviews
FROM order_items AS oi
INNER JOIN products AS p
    ON p.product_id = oi.product_id;
