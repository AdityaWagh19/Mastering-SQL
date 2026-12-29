-- ============================================================================
-- Module 04: Window Functions
-- Dataset:   Formula 1 World Championship (1950 - 2024)
-- File:      queries.sql
-- Engine:    PostgreSQL 14+
-- ============================================================================

-- ============================================================================
-- SECTION 1: DATA PROFILING / EXPLORATORY DATA ANALYSIS (EDA)
-- ============================================================================

-- Q1.1: Summarize the span of seasons, total races, drivers, constructors,
-- race results, and lap-time records.
SELECT
    (SELECT MIN(year) FROM seasons)      AS first_season,
    (SELECT MAX(year) FROM seasons)      AS latest_season,
    (SELECT COUNT(*) FROM races)         AS total_races,
    (SELECT COUNT(*) FROM drivers)       AS total_drivers,
    (SELECT COUNT(*) FROM constructors)  AS total_constructors,
    (SELECT COUNT(*) FROM results)       AS total_results,
    (SELECT COUNT(*) FROM lap_times)     AS total_lap_times;


-- ============================================================================
-- SECTION 2: RANKING FUNCTIONS (ROW_NUMBER, RANK, DENSE_RANK, PERCENT_RANK)
-- ============================================================================

-- Q2.1: For each season since 2010, rank the top 3 drivers by total race
-- points (excluding sprint tables) and show ROW_NUMBER vs RANK vs DENSE_RANK.
WITH season_points AS (
    SELECT
        ra.year,
        d.driver_id,
        d.forename || ' ' || d.surname AS driver_name,
        SUM(res.points)                AS total_points,
        COUNT(*) FILTER (WHERE res.position = 1) AS wins
    FROM results AS res
    INNER JOIN races AS ra
        ON ra.race_id = res.race_id
    INNER JOIN drivers AS d
        ON d.driver_id = res.driver_id
    WHERE ra.year >= 2010
    GROUP BY ra.year, d.driver_id, d.forename, d.surname
),
ranked_seasons AS (
    SELECT
        year,
        driver_name,
        total_points,
        wins,
        ROW_NUMBER() OVER w AS row_num,
        RANK() OVER w       AS rank_num,
        DENSE_RANK() OVER w AS dense_rank_num
    FROM season_points
    WINDOW w AS (PARTITION BY year ORDER BY total_points DESC, wins DESC)
)
SELECT
    year,
    row_num,
    rank_num,
    dense_rank_num,
    driver_name,
    total_points,
    wins
FROM ranked_seasons
WHERE rank_num <= 3
ORDER BY year DESC, rank_num ASC, driver_name ASC;

-- Q2.2: Compute career win percentile tiers (NTILE(4) and PERCENT_RANK)
-- among drivers who have started at least 50 races.
WITH driver_careers AS (
    SELECT
        d.driver_id,
        d.forename || ' ' || d.surname           AS driver_name,
        COUNT(*)                                 AS starts,
        COUNT(*) FILTER (WHERE res.position = 1) AS wins,
        SUM(res.points)                          AS career_points
    FROM results AS res
    INNER JOIN drivers AS d
        ON d.driver_id = res.driver_id
    GROUP BY d.driver_id, d.forename, d.surname
    HAVING COUNT(*) >= 50
)
SELECT
    driver_name,
    starts,
    wins,
    career_points,
    NTILE(4) OVER (ORDER BY career_points DESC)                         AS points_quartile,
    ROUND((PERCENT_RANK() OVER (ORDER BY career_points ASC))::NUMERIC, 4) AS pct_rank
FROM driver_careers
ORDER BY career_points DESC
LIMIT 30;


-- ============================================================================
-- SECTION 3: RUNNING TOTALS & ROLLING AVERAGES (WINDOW FRAMES)
-- ============================================================================

-- Q3.1: Track cumulative championship points race-by-race for the top 3
-- constructors during the 2021 season.
WITH ctor_race_pts AS (
    SELECT
        ra.round,
        ra.name       AS grand_prix,
        c.name        AS constructor_name,
        SUM(res.points) AS race_points
    FROM results AS res
    INNER JOIN races AS ra
        ON ra.race_id = res.race_id
    INNER JOIN constructors AS c
        ON c.constructor_id = res.constructor_id
    WHERE ra.year = 2021
    GROUP BY ra.round, ra.name, c.name
),
top_ctors AS (
    SELECT constructor_name
    FROM ctor_race_pts
    GROUP BY constructor_name
    ORDER BY SUM(race_points) DESC
    LIMIT 3
)
SELECT
    crp.round,
    crp.grand_prix,
    crp.constructor_name,
    crp.race_points,
    SUM(crp.race_points) OVER (
        PARTITION BY crp.constructor_name
        ORDER BY crp.round ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_points
FROM ctor_race_pts AS crp
INNER JOIN top_ctors AS tc
    ON tc.constructor_name = crp.constructor_name
ORDER BY crp.round ASC, cumulative_points DESC;

-- Q3.2: Compute a 5-lap rolling average lap time (in seconds) for each
-- driver in the 2023 Monaco Grand Prix to visualize stint degradation.
SELECT
    d.code                                          AS driver_code,
    lt.lap,
    ROUND((lt.milliseconds / 1000.0)::NUMERIC, 3)   AS lap_seconds,
    ROUND(
        (AVG(lt.milliseconds) OVER (
            PARTITION BY lt.driver_id
            ORDER BY lt.lap ASC
            ROWS BETWEEN 4 PRECEDING AND CURRENT ROW
        ) / 1000.0)::NUMERIC,
        3
    )                                               AS rolling_5_lap_avg_sec
FROM lap_times AS lt
INNER JOIN races AS ra
    ON ra.race_id = lt.race_id
INNER JOIN drivers AS d
    ON d.driver_id = lt.driver_id
WHERE ra.year = 2023
  AND ra.name = 'Monaco Grand Prix'
ORDER BY d.code ASC, lt.lap ASC
LIMIT 100;


-- ============================================================================
-- SECTION 4: LAG & LEAD (LAP-OVER-LAP & RACE-OVER-RACE DELTAS)
-- ============================================================================

-- Q4.1: For Lewis Hamilton's 2020 season, compute race-over-race points
-- scored, previous race points, next race points, and delta.
WITH hamilton_2020 AS (
    SELECT
        ra.round,
        ra.name       AS grand_prix,
        res.position  AS finish_pos,
        res.points    AS race_points
    FROM results AS res
    INNER JOIN races AS ra
        ON ra.race_id = res.race_id
    INNER JOIN drivers AS d
        ON d.driver_id = res.driver_id
    WHERE ra.year = 2020
      AND d.driver_ref = 'hamilton'
)
SELECT
    round,
    grand_prix,
    finish_pos,
    race_points,
    LAG(race_points) OVER (ORDER BY round ASC)                AS prev_race_points,
    race_points - LAG(race_points, 1, 0) OVER (ORDER BY round ASC) AS points_delta_from_prev,
    LEAD(race_points) OVER (ORDER BY round ASC)               AS next_race_points
FROM hamilton_2020
ORDER BY round ASC;

-- Q4.2: Identify drivers who lost or gained the most positions on a single
-- lap (compared with the immediately preceding lap) in any 2023 race.
WITH lap_deltas AS (
    SELECT
        ra.name                                             AS grand_prix,
        d.forename || ' ' || d.surname                      AS driver_name,
        lt.lap,
        LAG(lt.position) OVER (
            PARTITION BY lt.race_id, lt.driver_id
            ORDER BY lt.lap ASC
        )                                                   AS prev_pos,
        lt.position                                         AS curr_pos
    FROM lap_times AS lt
    INNER JOIN races AS ra
        ON ra.race_id = lt.race_id
    INNER JOIN drivers AS d
        ON d.driver_id = lt.driver_id
    WHERE ra.year = 2023
)
SELECT
    grand_prix,
    driver_name,
    lap,
    prev_pos,
    curr_pos,
    prev_pos - curr_pos AS positions_gained
FROM lap_deltas
WHERE prev_pos IS NOT NULL
ORDER BY positions_gained DESC
LIMIT 20;


-- ============================================================================
-- SECTION 5: FIRST_VALUE & LAST_VALUE (EXPLICIT FRAME BOUNDS)
-- ============================================================================

-- Q5.1: Compare every driver's finishing position against the pole-sitter's
-- winning time and the slowest classified finisher in the 2023 British GP.
SELECT
    ra.name                                 AS grand_prix,
    d.forename || ' ' || d.surname          AS driver_name,
    res.position,
    res.milliseconds                        AS finish_ms,
    FIRST_VALUE(d.surname) OVER w           AS race_winner,
    LAST_VALUE(d.surname) OVER w            AS last_classified_driver,
    res.milliseconds - FIRST_VALUE(res.milliseconds) OVER w AS gap_to_winner_ms
FROM results AS res
INNER JOIN races AS ra
    ON ra.race_id = res.race_id
INNER JOIN drivers AS d
    ON d.driver_id = res.driver_id
WHERE ra.year = 2023
  AND ra.name = 'British Grand Prix'
  AND res.milliseconds IS NOT NULL
WINDOW w AS (
    PARTITION BY res.race_id
    ORDER BY res.position ASC
    ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
)
ORDER BY res.position ASC;


-- ============================================================================
-- SECTION 6: GAPS-AND-ISLANDS (CONSECUTIVE WIN STREAKS)
-- ============================================================================

-- Q6.1: Compute the longest consecutive race win streaks in F1 history by
-- subtracting a per-winner row number from each race's chronological order.
WITH ordered_races AS (
    SELECT
        ra.race_id,
        ra.year,
        ra.round,
        ra.race_date,
        ra.name AS grand_prix,
        ROW_NUMBER() OVER (ORDER BY ra.race_date ASC, ra.race_id ASC) AS global_race_seq
    FROM races AS ra
),
winner_sequences AS (
    SELECT
        orr.global_race_seq,
        orr.year,
        orr.race_date,
        orr.grand_prix,
        d.driver_id,
        d.forename || ' ' || d.surname AS driver_name,
        orr.global_race_seq
            - ROW_NUMBER() OVER (
                PARTITION BY d.driver_id
                ORDER BY orr.global_race_seq ASC
            ) AS streak_island_id
    FROM ordered_races AS orr
    INNER JOIN results AS res
        ON res.race_id = orr.race_id
       AND res.position = 1
    INNER JOIN drivers AS d
        ON d.driver_id = res.driver_id
)
SELECT
    driver_name,
    COUNT(*)        AS consecutive_wins,
    MIN(race_date)  AS streak_start_date,
    MAX(race_date)  AS streak_end_date
FROM winner_sequences
GROUP BY driver_id, driver_name, streak_island_id
HAVING COUNT(*) >= 5
ORDER BY consecutive_wins DESC, streak_start_date ASC;


-- ============================================================================
-- SECTION 7: EDGE-CASE & DATA QUALITY AUDIT CHECKS
-- ============================================================================

-- Q7.1: Check for races with multiple drivers flagged position = 1 (dead heat
-- or data anomaly) and results with NULL grid values.
SELECT
    COUNT(*) FILTER (WHERE grid IS NULL OR grid = 0) AS pit_lane_or_missing_grid,
    COUNT(*) FILTER (WHERE position IS NULL)         AS dnf_or_unclassified_rows,
    (SELECT COUNT(*) FROM (
        SELECT race_id
        FROM results
        WHERE position = 1
        GROUP BY race_id
        HAVING COUNT(*) > 1
    ) AS dup_winners)                                AS races_with_multiple_winners
FROM results;
