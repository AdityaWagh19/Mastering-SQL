-- ============================================================================
-- Module 01: Basics and Aggregations
-- Dataset:   New York City Airbnb Open Data (AB_NYC_2019.csv)
-- File:      queries.sql
-- Engine:    PostgreSQL 14+
-- ============================================================================

-- ============================================================================
-- SECTION 1: DATA PROFILING / EXPLORATORY DATA ANALYSIS (EDA)
-- ============================================================================

-- Q1.1: How many total listings, distinct hosts, boroughs, neighbourhoods,
-- and room types exist in the dataset?
SELECT
    COUNT(*)                            AS total_listings,
    COUNT(DISTINCT host_id)             AS distinct_hosts,
    COUNT(DISTINCT neighbourhood_group) AS borough_count,
    COUNT(DISTINCT neighbourhood)       AS neighbourhood_count,
    COUNT(DISTINCT room_type)           AS room_type_count,
    MIN(last_review)                    AS earliest_review_date,
    MAX(last_review)                    AS latest_review_date
FROM nyc_listings;

-- Q1.2: Which columns contain NULL values and how many rows are affected?
SELECT
    COUNT(*) FILTER (WHERE listing_name IS NULL)      AS null_listing_names,
    COUNT(*) FILTER (WHERE host_name IS NULL)         AS null_host_names,
    COUNT(*) FILTER (WHERE last_review IS NULL)       AS null_last_reviews,
    COUNT(*) FILTER (WHERE reviews_per_month IS NULL) AS null_reviews_per_month
FROM nyc_listings;

-- Q1.3: What is the overall price distribution (min, max, mean, median, p95)?
SELECT
    MIN(price)                                                              AS min_price,
    ROUND(AVG(price)::NUMERIC, 2)                                           AS avg_price,
    PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY price)                     AS median_price,
    PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY price)                     AS p95_price,
    MAX(price)                                                              AS max_price
FROM nyc_listings;


-- ============================================================================
-- SECTION 2: BASELINE SELECT, DISTINCT, ORDER BY, AND LIMIT
-- ============================================================================

-- Q2.1: What are the distinct combinations of borough and room type?
SELECT DISTINCT
    neighbourhood_group,
    room_type
FROM nyc_listings
ORDER BY neighbourhood_group ASC, room_type ASC;

-- Q2.2: Which 15 listings command the highest nightly price?
SELECT
    listing_id,
    listing_name,
    neighbourhood_group,
    neighbourhood,
    room_type,
    price,
    minimum_nights,
    number_of_reviews
FROM nyc_listings
ORDER BY price DESC, number_of_reviews DESC
LIMIT 15;


-- ============================================================================
-- SECTION 3: WHERE FILTERING (RANGES, LISTS, PATTERN MATCHING, NULLS)
-- ============================================================================

-- Q3.1: Which Manhattan entire-home listings are priced between $150 and $300
-- per night, require at most 3 minimum nights, and are available > 180 days?
SELECT
    listing_id,
    listing_name,
    neighbourhood,
    price,
    minimum_nights,
    availability_365,
    number_of_reviews
FROM nyc_listings
WHERE neighbourhood_group = 'Manhattan'
  AND room_type = 'Entire home/apt'
  AND price BETWEEN 150 AND 300
  AND minimum_nights <= 3
  AND availability_365 > 180
ORDER BY number_of_reviews DESC, price ASC
LIMIT 25;

-- Q3.2: Which Brooklyn or Queens listings mention 'loft' or 'studio'
-- (case-insensitive) and have at least 100 reviews?
SELECT
    listing_id,
    listing_name,
    neighbourhood_group,
    neighbourhood,
    room_type,
    price,
    number_of_reviews
FROM nyc_listings
WHERE neighbourhood_group IN ('Brooklyn', 'Queens')
  AND (listing_name ILIKE '%loft%' OR listing_name ILIKE '%studio%')
  AND number_of_reviews >= 100
ORDER BY number_of_reviews DESC;

-- Q3.3: How many listings have never received a review (NULL last_review)?
SELECT
    neighbourhood_group,
    COUNT(*) AS unreviewed_listings
FROM nyc_listings
WHERE last_review IS NULL
GROUP BY neighbourhood_group
ORDER BY unreviewed_listings DESC;


-- ============================================================================
-- SECTION 4: GROUP BY AGGREGATIONS (SINGLE & MULTI-COLUMN ROLLUPS)
-- ============================================================================

-- Q4.1: How do listing volume, average/median price, and total reviews
-- compare across the five NYC boroughs?
SELECT
    neighbourhood_group,
    COUNT(*)                                                AS total_listings,
    ROUND(AVG(price)::NUMERIC, 2)                           AS avg_price,
    PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY price)     AS median_price,
    MIN(price)                                              AS min_price,
    MAX(price)                                              AS max_price,
    SUM(number_of_reviews)                                  AS total_reviews,
    ROUND(AVG(availability_365)::NUMERIC, 1)                AS avg_availability_days
FROM nyc_listings
GROUP BY neighbourhood_group
ORDER BY total_listings DESC;

-- Q4.2: What is the supply and pricing breakdown by borough and room type?
SELECT
    neighbourhood_group,
    room_type,
    COUNT(*)                                                AS listing_count,
    ROUND(AVG(price)::NUMERIC, 2)                           AS avg_price,
    ROUND(AVG(minimum_nights)::NUMERIC, 1)                  AS avg_min_nights,
    ROUND(AVG(reviews_per_month)::NUMERIC, 2)               AS avg_reviews_per_month
FROM nyc_listings
GROUP BY neighbourhood_group, room_type
ORDER BY neighbourhood_group ASC, listing_count DESC;


-- ============================================================================
-- SECTION 5: HAVING (POST-AGGREGATION FILTERING)
-- ============================================================================

-- Q5.1: Which neighbourhoods have at least 200 listings and an average nightly
-- price above $150?
SELECT
    neighbourhood_group,
    neighbourhood,
    COUNT(*)                                                AS listing_count,
    ROUND(AVG(price)::NUMERIC, 2)                           AS avg_price,
    PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY price)     AS median_price
FROM nyc_listings
GROUP BY neighbourhood_group, neighbourhood
HAVING COUNT(*) >= 200
   AND AVG(price) > 150
ORDER BY avg_price DESC;

-- Q5.2: Which multi-property hosts manage at least 10 listings in the dataset
-- and generate an average of more than 1 review per month?
SELECT
    host_id,
    host_name,
    COUNT(*)                                    AS listing_count,
    ROUND(AVG(price)::NUMERIC, 2)               AS avg_price,
    SUM(number_of_reviews)                      AS total_reviews,
    ROUND(AVG(reviews_per_month)::NUMERIC, 2)   AS avg_reviews_per_month
FROM nyc_listings
WHERE host_name IS NOT NULL
GROUP BY host_id, host_name
HAVING COUNT(*) >= 10
   AND AVG(reviews_per_month) > 1.0
ORDER BY listing_count DESC, total_reviews DESC;


-- ============================================================================
-- SECTION 6: CONDITIONAL AGGREGATION (FILTER CLAUSE)
-- ============================================================================

-- Q6.1: For each borough, what share of listings are budget (<$100),
-- mid-range ($100-$249), or luxury (>=$250)?
SELECT
    neighbourhood_group,
    COUNT(*)                                                        AS total_listings,
    COUNT(*) FILTER (WHERE price < 100)                             AS budget_count,
    COUNT(*) FILTER (WHERE price BETWEEN 100 AND 249)               AS midrange_count,
    COUNT(*) FILTER (WHERE price >= 250)                            AS luxury_count,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE price >= 250) / NULLIF(COUNT(*), 0),
        2
    )                                                               AS luxury_pct
FROM nyc_listings
GROUP BY neighbourhood_group
ORDER BY luxury_pct DESC;


-- ============================================================================
-- SECTION 7: EDGE-CASE & DATA QUALITY AUDIT CHECKS
-- ============================================================================

-- Q7.1: Identify anomalous listings with $0 price, extreme minimum stays
-- (> 365 nights), or zero availability despite having recent reviews.
SELECT
    COUNT(*) FILTER (WHERE price = 0)                                         AS zero_price_listings,
    COUNT(*) FILTER (WHERE price >= 1000)                                     AS extreme_price_listings,
    COUNT(*) FILTER (WHERE minimum_nights > 365)                              AS over_year_min_stay,
    COUNT(*) FILTER (WHERE availability_365 = 0 AND number_of_reviews > 0)    AS unavailable_but_reviewed,
    COUNT(*) FILTER (WHERE number_of_reviews = 0 AND last_review IS NOT NULL) AS zero_reviews_with_date
FROM nyc_listings;

-- Q7.2: Inspect the specific $0-price listings for manual review.
SELECT
    listing_id,
    listing_name,
    host_id,
    neighbourhood_group,
    neighbourhood,
    room_type,
    price,
    number_of_reviews
FROM nyc_listings
WHERE price = 0
ORDER BY neighbourhood_group ASC, listing_id ASC;
