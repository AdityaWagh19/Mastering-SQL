-- ============================================================================
-- Module 07: Optimization
-- Dataset:   2015 Flight Delays and Cancellations (5.82M rows)
-- File:      queries.sql
-- Engine:    PostgreSQL 14+
-- ============================================================================

-- ============================================================================
-- SECTION 1: TABLE SIZE & ROW-COUNT PROFILING
-- ============================================================================

-- Q1.1: Inspect table row counts and raw heap sizes on disk BEFORE creating
-- any secondary indexes.
SELECT
    relname                                             AS table_name,
    reltuples::BIGINT                                   AS estimated_rows,
    PG_SIZE_PRETTY(PG_TABLE_SIZE(relid))                AS table_size_heap,
    PG_SIZE_PRETTY(PG_INDEXES_SIZE(relid))              AS indexes_size,
    PG_SIZE_PRETTY(PG_TOTAL_RELATION_SIZE(relid))       AS total_size
FROM pg_stat_user_tables
WHERE schemaname = 'public'
ORDER BY PG_TOTAL_RELATION_SIZE(relid) DESC;


-- ============================================================================
-- SECTION 2: UNINDEXED BASELINE PLANS (EXPECT SEQUENTIAL / PARALLEL SCANS)
-- ============================================================================

-- B1 (Baseline): Point lookup by carrier + origin airport + month.
-- Business question: How did Delta ('DL') flights departing Atlanta ('ATL')
-- perform in July 2015?
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    flight_number,
    tail_number,
    destination_airport,
    departure_delay,
    arrival_delay
FROM flights
WHERE airline = 'DL'
  AND origin_airport = 'ATL'
  AND month = 7;

-- B2 (Baseline): Covering aggregation candidate (route avg delay & count).
-- Business question: What is the average arrival delay for flights from
-- Chicago O'Hare ('ORD') to Los Angeles ('LAX')?
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    airline,
    COUNT(*)                        AS flight_count,
    ROUND(AVG(arrival_delay), 2)    AS avg_arrival_delay
FROM flights
WHERE origin_airport = 'ORD'
  AND destination_airport = 'LAX'
GROUP BY airline
ORDER BY avg_arrival_delay DESC;

-- B3 (Baseline): Highly selective partial-index candidate (cancelled flights).
-- Business question: Summarize cancelled flights by cancellation reason in Q1.
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    cancellation_reason,
    COUNT(*) AS cancelled_count
FROM flights
WHERE cancelled = 1
  AND month BETWEEN 1 AND 3
GROUP BY cancellation_reason
ORDER BY cancelled_count DESC;

-- B4 (Baseline): Range scan over naturally ordered calendar columns (BRIN).
-- Business question: How many flights departed during the peak December
-- holiday travel window (month = 12, day BETWEEN 20 AND 31)?
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    month,
    day,
    COUNT(*)                        AS total_flights,
    ROUND(AVG(departure_delay), 2)  AS avg_dep_delay
FROM flights
WHERE month = 12
  AND day BETWEEN 20 AND 31
GROUP BY month, day
ORDER BY day ASC;


-- ============================================================================
-- SECTION 3: CREATE TARGETED INDEXES
-- ============================================================================

-- I1: Composite B-Tree index tailored to equality filters on (airline,
-- origin_airport, month).
CREATE INDEX idx_flights_airline_origin_month
    ON flights (airline, origin_airport, month);

-- I2: Covering B-Tree index (INCLUDE) to enable Index-Only Scans for
-- origin/destination route delay aggregations.
CREATE INDEX idx_flights_route_covering
    ON flights (origin_airport, destination_airport)
    INCLUDE (airline, arrival_delay);

-- I3: Partial B-Tree index storing only the ~1.5% of rows that are cancelled.
CREATE INDEX idx_flights_cancelled_month
    ON flights (month, cancellation_reason)
    WHERE cancelled = 1;

-- I4: Lightweight BRIN index on physically ordered (month, day) columns.
CREATE INDEX idx_flights_month_day_brin
    ON flights USING BRIN (month, day)
    WITH (pages_per_range = 128);

-- Vacuum/analyze so visibility map is current for Index-Only Scans and the
-- planner has fresh statistics on the new indexes.
VACUUM ANALYZE flights;


-- ============================================================================
-- SECTION 4: POST-INDEX RE-RUNS (COMPARE EXECUTION TIME & SHARED HIT/READ)
-- ============================================================================

-- P1 (Post-Index B1): Expect Bitmap/Index Scan on idx_flights_airline_origin_month.
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    flight_number,
    tail_number,
    destination_airport,
    departure_delay,
    arrival_delay
FROM flights
WHERE airline = 'DL'
  AND origin_airport = 'ATL'
  AND month = 7;

-- P2 (Post-Index B2): Expect Index-Only Scan on idx_flights_route_covering.
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    airline,
    COUNT(*)                        AS flight_count,
    ROUND(AVG(arrival_delay), 2)    AS avg_arrival_delay
FROM flights
WHERE origin_airport = 'ORD'
  AND destination_airport = 'LAX'
GROUP BY airline
ORDER BY avg_arrival_delay DESC;

-- P3 (Post-Index B3): Expect Index-Only Scan on partial idx_flights_cancelled_month.
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    cancellation_reason,
    COUNT(*) AS cancelled_count
FROM flights
WHERE cancelled = 1
  AND month BETWEEN 1 AND 3
GROUP BY cancellation_reason
ORDER BY cancelled_count DESC;

-- P4 (Post-Index B4): Expect Bitmap Index Scan using compact BRIN index.
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    month,
    day,
    COUNT(*)                        AS total_flights,
    ROUND(AVG(departure_delay), 2)  AS avg_dep_delay
FROM flights
WHERE month = 12
  AND day BETWEEN 20 AND 31
GROUP BY month, day
ORDER BY day ASC;


-- ============================================================================
-- SECTION 5: INDEX FOOTPRINT & USAGE AUDIT
-- ============================================================================

-- Q5.1: Compare storage footprint (size) and usage counters across all newly
-- created indexes on `flights`. Note how tiny BRIN and partial indexes are
-- relative to full B-Tree indexes.
SELECT
    indexrelname                                    AS index_name,
    PG_SIZE_PRETTY(PG_RELATION_SIZE(indexrelid))    AS index_size,
    idx_scan                                        AS times_scanned,
    idx_tup_read                                    AS tuples_read,
    idx_tup_fetch                                   AS tuples_fetched
FROM pg_stat_user_indexes
WHERE relname = 'flights'
ORDER BY PG_RELATION_SIZE(indexrelid) DESC;

-- Q5.2: Cleanup helper (commented out so indexes stay available for inspection).
-- DROP INDEX IF EXISTS idx_flights_airline_origin_month;
-- DROP INDEX IF EXISTS idx_flights_route_covering;
-- DROP INDEX IF EXISTS idx_flights_cancelled_month;
-- DROP INDEX IF EXISTS idx_flights_month_day_brin;
