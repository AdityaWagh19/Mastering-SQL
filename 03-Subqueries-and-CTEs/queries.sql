-- ============================================================================
-- Module 03: Subqueries and CTEs
-- Dataset:   Airports, Airlines, Planes & Routes [Update 2024]
-- File:      queries.sql
-- Engine:    PostgreSQL 14+
-- ============================================================================

-- ============================================================================
-- SECTION 1: DATA PROFILING / EXPLORATORY DATA ANALYSIS (EDA)
-- ============================================================================

-- Q1.1: Summarize entity counts and check how many routes lack valid numeric
-- source/destination airport IDs.
SELECT
    (SELECT COUNT(*) FROM airports)                                            AS total_airports,
    (SELECT COUNT(*) FROM airlines)                                            AS total_airlines,
    (SELECT COUNT(*) FROM airplanes)                                           AS total_airplanes,
    (SELECT COUNT(*) FROM routes)                                              AS total_routes,
    (SELECT COUNT(*) FROM routes WHERE source_airport_id IS NULL)              AS routes_null_source_id,
    (SELECT COUNT(*) FROM routes WHERE destination_airport_id IS NULL)         AS routes_null_dest_id;

-- Q1.2: Compare active versus inactive airline counts and distinct countries.
SELECT
    COALESCE(active, 'unknown') AS active_flag,
    COUNT(*)                    AS airline_count,
    COUNT(DISTINCT country)     AS country_count
FROM airlines
GROUP BY COALESCE(active, 'unknown')
ORDER BY airline_count DESC;


-- ============================================================================
-- SECTION 2: NESTED & SCALAR SUBQUERIES
-- ============================================================================

-- Q2.1: Which airports operate strictly more outbound routes than the global
-- average outbound route count per airport?
SELECT
    a.airport_id,
    a.iata,
    a.airport_name,
    a.city,
    a.country,
    outbound.route_count
FROM airports AS a
INNER JOIN (
    SELECT
        source_airport_id,
        COUNT(*) AS route_count
    FROM routes
    WHERE source_airport_id IS NOT NULL
    GROUP BY source_airport_id
) AS outbound
    ON outbound.source_airport_id = a.airport_id
WHERE outbound.route_count > (
    SELECT AVG(per_airport.cnt)
    FROM (
        SELECT COUNT(*) AS cnt
        FROM routes
        WHERE source_airport_id IS NOT NULL
        GROUP BY source_airport_id
    ) AS per_airport
)
ORDER BY outbound.route_count DESC
LIMIT 25;

-- Q2.2: Which airports lie at a higher altitude than the average altitude of
-- all European airports (identified by tz_database prefix)?
SELECT
    airport_id,
    iata,
    airport_name,
    city,
    country,
    altitude_ft
FROM airports
WHERE altitude_ft > (
    SELECT AVG(altitude_ft)
    FROM airports
    WHERE tz_database LIKE 'Europe/%'
      AND altitude_ft IS NOT NULL
)
ORDER BY altitude_ft DESC
LIMIT 20;


-- ============================================================================
-- SECTION 3: CORRELATED SUBQUERIES
-- ============================================================================

-- Q3.1: Find airports whose outbound route count exceeds the average outbound
-- route count of airports IN THEIR OWN COUNTRY.
WITH airport_routes AS (
    SELECT
        a.airport_id,
        a.iata,
        a.airport_name,
        a.country,
        COUNT(r.route_id) AS outbound_routes
    FROM airports AS a
    INNER JOIN routes AS r
        ON r.source_airport_id = a.airport_id
    GROUP BY a.airport_id, a.iata, a.airport_name, a.country
)
SELECT
    ar1.country,
    ar1.iata,
    ar1.airport_name,
    ar1.outbound_routes,
    ROUND((
        SELECT AVG(ar2.outbound_routes)
        FROM airport_routes AS ar2
        WHERE ar2.country = ar1.country
    )::NUMERIC, 1) AS country_avg_routes
FROM airport_routes AS ar1
WHERE ar1.outbound_routes > (
    SELECT AVG(ar2.outbound_routes)
    FROM airport_routes AS ar2
    WHERE ar2.country = ar1.country
)
ORDER BY ar1.country ASC, ar1.outbound_routes DESC
LIMIT 30;


-- ============================================================================
-- SECTION 4: EXISTS & NOT EXISTS (SEMI-JOINS / ANTI-JOINS)
-- ============================================================================

-- Q4.1: Which active airlines have ZERO recorded routes in the routes table?
SELECT
    al.airline_id,
    al.airline_name,
    al.iata,
    al.country
FROM airlines AS al
WHERE al.active = 'Y'
  AND NOT EXISTS (
      SELECT 1
      FROM routes AS r
      WHERE r.airline_id = al.airline_id
  )
ORDER BY al.country ASC, al.airline_name ASC
LIMIT 30;

-- Q4.2: Which airlines operate ONLY domestic routes (i.e., have at least one
-- route, and NO route whose source and destination countries differ)?
SELECT
    al.airline_id,
    al.airline_name,
    al.iata,
    al.country
FROM airlines AS al
WHERE EXISTS (
    SELECT 1
    FROM routes AS r
    WHERE r.airline_id = al.airline_id
)
AND NOT EXISTS (
    SELECT 1
    FROM routes AS r
    INNER JOIN airports AS src
        ON src.airport_id = r.source_airport_id
    INNER JOIN airports AS dst
        ON dst.airport_id = r.destination_airport_id
    WHERE r.airline_id = al.airline_id
      AND src.country <> dst.country
)
ORDER BY al.country ASC, al.airline_name ASC
LIMIT 30;


-- ============================================================================
-- SECTION 5: MULTI-STAGE CTE PIPELINES
-- ============================================================================

-- Q5.1: Rank countries by connectivity profile — total airports, active hub
-- airports, total outbound routes, and share of international routes.
WITH route_endpoints AS (
    SELECT
        r.route_id,
        r.source_airport_id,
        r.destination_airport_id,
        src.country AS source_country,
        dst.country AS dest_country
    FROM routes AS r
    INNER JOIN airports AS src
        ON src.airport_id = r.source_airport_id
    INNER JOIN airports AS dst
        ON dst.airport_id = r.destination_airport_id
),
country_route_stats AS (
    SELECT
        source_country                                                              AS country,
        COUNT(*)                                                                    AS total_outbound_routes,
        COUNT(*) FILTER (WHERE source_country <> dest_country)                      AS international_routes,
        COUNT(DISTINCT source_airport_id)                                           AS active_airports
    FROM route_endpoints
    GROUP BY source_country
),
country_totals AS (
    SELECT
        country,
        COUNT(*) AS registered_airports
    FROM airports
    GROUP BY country
)
SELECT
    ct.country,
    ct.registered_airports,
    COALESCE(crs.active_airports, 0)                                                AS active_airports,
    COALESCE(crs.total_outbound_routes, 0)                                          AS total_outbound_routes,
    COALESCE(crs.international_routes, 0)                                           AS international_routes,
    ROUND(
        100.0 * COALESCE(crs.international_routes, 0)
            / NULLIF(crs.total_outbound_routes, 0),
        2
    )                                                                               AS international_route_pct
FROM country_totals AS ct
LEFT JOIN country_route_stats AS crs
    ON crs.country = ct.country
WHERE COALESCE(crs.total_outbound_routes, 0) > 0
ORDER BY crs.total_outbound_routes DESC
LIMIT 20;


-- ============================================================================
-- SECTION 6: RECURSIVE CTEs (MULTI-LEG ROUTE GRAPH & CYCLE PREVENTION)
-- ============================================================================

-- Q6.1: Starting from London Heathrow ('LHR'), find all airports reachable
-- within 2 hops (0 stops = 1 leg, 1 stop = 2 legs), tracking full path
-- arrays to prevent cycles.
WITH RECURSIVE direct_edges AS (
    SELECT DISTINCT
        src.iata AS from_iata,
        dst.iata AS to_iata
    FROM routes AS r
    INNER JOIN airports AS src
        ON src.airport_id = r.source_airport_id
    INNER JOIN airports AS dst
        ON dst.airport_id = r.destination_airport_id
    WHERE src.iata IS NOT NULL
      AND dst.iata IS NOT NULL
      AND src.iata <> dst.iata
),
reachability AS (
    SELECT
        from_iata,
        to_iata,
        1                                   AS legs,
        ARRAY[from_iata, to_iata]::TEXT[]   AS path
    FROM direct_edges
    WHERE from_iata = 'LHR'

    UNION ALL

    SELECT
        rc.from_iata,
        de.to_iata,
        rc.legs + 1                         AS legs,
        rc.path || de.to_iata               AS path
    FROM reachability AS rc
    INNER JOIN direct_edges AS de
        ON de.from_iata = rc.to_iata
    WHERE rc.legs < 2
      AND NOT (de.to_iata = ANY(rc.path))
)
SELECT
    to_iata                 AS destination_iata,
    MIN(legs)               AS min_legs,
    COUNT(*)                AS itinerary_count
FROM reachability
GROUP BY to_iata
ORDER BY min_legs ASC, itinerary_count DESC
LIMIT 30;

-- Q6.2: Find up to 3-leg flight paths from Mumbai ('BOM') to New York ('JFK')
-- with cycle prevention and ordered by fewest legs.
WITH RECURSIVE direct_edges AS (
    SELECT DISTINCT
        src.iata AS from_iata,
        dst.iata AS to_iata
    FROM routes AS r
    INNER JOIN airports AS src
        ON src.airport_id = r.source_airport_id
    INNER JOIN airports AS dst
        ON dst.airport_id = r.destination_airport_id
    WHERE src.iata IS NOT NULL
      AND dst.iata IS NOT NULL
      AND src.iata <> dst.iata
),
flight_paths AS (
    SELECT
        from_iata,
        to_iata,
        1                                   AS legs,
        ARRAY[from_iata, to_iata]::TEXT[]   AS route_path
    FROM direct_edges
    WHERE from_iata = 'BOM'

    UNION ALL

    SELECT
        fp.from_iata,
        de.to_iata,
        fp.legs + 1                         AS legs,
        fp.route_path || de.to_iata         AS route_path
    FROM flight_paths AS fp
    INNER JOIN direct_edges AS de
        ON de.from_iata = fp.to_iata
    WHERE fp.legs < 3
      AND fp.to_iata <> 'JFK'
      AND NOT (de.to_iata = ANY(fp.route_path))
)
SELECT
    legs,
    ARRAY_TO_STRING(route_path, ' -> ') AS itinerary
FROM flight_paths
WHERE to_iata = 'JFK'
ORDER BY legs ASC, itinerary ASC
LIMIT 25;


-- ============================================================================
-- SECTION 7: QUERY PLAN COMPARISON & EDGE-CASE AUDIT CHECKS
-- ============================================================================

-- Q7.1: Compare execution plan of a correlated EXISTS anti-join against a
-- LEFT JOIN anti-join.
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    al.airline_id,
    al.airline_name
FROM airlines AS al
WHERE NOT EXISTS (
    SELECT 1
    FROM routes AS r
    WHERE r.airline_id = al.airline_id
);

-- Q7.2: Audit self-loop routes (same source and destination airport) and
-- orphan airport codes that do not resolve to the airports master table.
SELECT
    COUNT(*) FILTER (WHERE source_airport_code = destination_airport_code) AS self_loop_routes,
    COUNT(*) FILTER (
        WHERE NOT EXISTS (
            SELECT 1 FROM airports AS a WHERE a.airport_id = r.source_airport_id
        )
    )                                                                      AS orphan_source_routes,
    COUNT(*) FILTER (
        WHERE NOT EXISTS (
            SELECT 1 FROM airports AS a WHERE a.airport_id = r.destination_airport_id
        )
    )                                                                      AS orphan_dest_routes
FROM routes AS r;
