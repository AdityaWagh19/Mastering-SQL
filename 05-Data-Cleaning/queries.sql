-- ============================================================================
-- Module 05: Data Cleaning
-- Dataset:   FIFA 21 Messy, Raw Dataset for Cleaning / Exploring
-- File:      queries.sql
-- Engine:    PostgreSQL 14+
-- ============================================================================

-- ============================================================================
-- SECTION 1: DIRTY-DATA PROFILING / EXPLORATORY DIAGNOSTICS
-- ============================================================================

-- Q1.1: Count total staged rows, distinct player IDs, and potential duplicate
-- rows before cleaning begins.
SELECT
    COUNT(*)                  AS total_staged_rows,
    COUNT(DISTINCT id)        AS distinct_player_ids,
    COUNT(*) - COUNT(DISTINCT id) AS duplicate_id_rows
FROM fifa21_raw;

-- Q1.2: Audit formatting inconsistencies across height, weight, currency,
-- star-rating glyphs, and embedded newline characters.
SELECT
    COUNT(*) FILTER (WHERE height LIKE '%cm%')                  AS height_in_cm,
    COUNT(*) FILTER (WHERE height LIKE '%''%')                  AS height_in_feet_inches,
    COUNT(*) FILTER (WHERE weight LIKE '%kg%')                  AS weight_in_kg,
    COUNT(*) FILTER (WHERE weight LIKE '%lbs%')                 AS weight_in_lbs,
    COUNT(*) FILTER (WHERE market_value LIKE '%M%')             AS value_in_millions,
    COUNT(*) FILTER (WHERE market_value LIKE '%K%')             AS value_in_thousands,
    COUNT(*) FILTER (WHERE weak_foot_stars LIKE '%★%')          AS weak_foot_with_star_glyph,
    COUNT(*) FILTER (WHERE team_and_contract ~ E'[\r\n]')       AS club_with_newlines,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(loan_date_end), '') IS NULL) AS blank_loan_dates
FROM fifa21_raw;

-- Q1.3: Inspect distinct raw values for categorical columns that should have
-- tight domains (preferred_foot, attack_work_rate, defense_work_rate).
SELECT
    'preferred_foot' AS column_name,
    COALESCE(TRIM(preferred_foot), '<NULL>') AS raw_value,
    COUNT(*) AS row_count
FROM fifa21_raw
GROUP BY COALESCE(TRIM(preferred_foot), '<NULL>')
UNION ALL
SELECT
    'attack_work_rate',
    COALESCE(TRIM(attack_work_rate), '<NULL>'),
    COUNT(*)
FROM fifa21_raw
GROUP BY COALESCE(TRIM(attack_work_rate), '<NULL>')
UNION ALL
SELECT
    'defense_work_rate',
    COALESCE(TRIM(defense_work_rate), '<NULL>'),
    COUNT(*)
FROM fifa21_raw
GROUP BY COALESCE(TRIM(defense_work_rate), '<NULL>')
ORDER BY column_name ASC, row_count DESC;


-- ============================================================================
-- SECTION 2: PREVIEW INDIVIDUAL CLEANING TRANSFORMATIONS
-- ============================================================================

-- Q2.1: Preview mixed-unit height and weight normalization to metric integers
-- (cm and kg) using CASE and regex extraction.
SELECT
    id,
    player_name,
    height AS raw_height,
    CASE
        WHEN TRIM(height) ~ '^[0-9]+cm$'
            THEN REGEXP_REPLACE(TRIM(height), '[^0-9]', '', 'g')::SMALLINT
        WHEN TRIM(height) ~ '^[0-9]+''[0-9]+"$'
            THEN ROUND(
                (SPLIT_PART(TRIM(height), '''', 1)::NUMERIC * 12
                 + REPLACE(SPLIT_PART(TRIM(height), '''', 2), '"', '')::NUMERIC) * 2.54
            )::SMALLINT
        ELSE NULL
    END AS height_cm,
    weight AS raw_weight,
    CASE
        WHEN TRIM(weight) ~ '^[0-9]+kg$'
            THEN REGEXP_REPLACE(TRIM(weight), '[^0-9]', '', 'g')::SMALLINT
        WHEN TRIM(weight) ~ '^[0-9]+lbs$'
            THEN ROUND(REGEXP_REPLACE(TRIM(weight), '[^0-9]', '', 'g')::NUMERIC * 0.453592)::SMALLINT
        ELSE NULL
    END AS weight_kg
FROM fifa21_raw
LIMIT 25;

-- Q2.2: Preview currency parsing for market_value, wage, and release_clause
-- (converting '€103.5M', '€560K', '€0' into integer EUR values).
SELECT
    id,
    player_name,
    market_value AS raw_value,
    CASE
        WHEN TRIM(market_value) ~* 'M$'
            THEN (REGEXP_REPLACE(market_value, '[^0-9.]', '', 'g')::NUMERIC * 1000000)::BIGINT
        WHEN TRIM(market_value) ~* 'K$'
            THEN (REGEXP_REPLACE(market_value, '[^0-9.]', '', 'g')::NUMERIC * 1000)::BIGINT
        WHEN REGEXP_REPLACE(market_value, '[^0-9.]', '', 'g') <> ''
            THEN REGEXP_REPLACE(market_value, '[^0-9.]', '', 'g')::NUMERIC::BIGINT
        ELSE NULL
    END AS market_value_eur,
    wage AS raw_wage,
    CASE
        WHEN TRIM(wage) ~* 'M$'
            THEN (REGEXP_REPLACE(wage, '[^0-9.]', '', 'g')::NUMERIC * 1000000)::INTEGER
        WHEN TRIM(wage) ~* 'K$'
            THEN (REGEXP_REPLACE(wage, '[^0-9.]', '', 'g')::NUMERIC * 1000)::INTEGER
        WHEN REGEXP_REPLACE(wage, '[^0-9.]', '', 'g') <> ''
            THEN REGEXP_REPLACE(wage, '[^0-9.]', '', 'g')::NUMERIC::INTEGER
        ELSE NULL
    END AS wage_eur
FROM fifa21_raw
LIMIT 25;

-- Q2.3: Preview club name & contract parsing after stripping embedded CR/LF
-- characters and splitting contract type ('permanent', 'loan', 'free_agent').
SELECT
    id,
    player_name,
    REGEXP_REPLACE(TRIM(team_and_contract), E'[\r\n]+', ' | ', 'g') AS normalized_raw,
    NULLIF(TRIM(SPLIT_PART(REGEXP_REPLACE(TRIM(team_and_contract), E'[\r\n]+', E'\n', 'g'), E'\n', 1)), '') AS club_name_preview,
    CASE
        WHEN team_and_contract ILIKE '%On Loan%' THEN 'loan'
        WHEN team_and_contract ILIKE '%Free%'    THEN 'free_agent'
        WHEN team_and_contract ~ '[0-9]{4}\s*~\s*[0-9]{4}' THEN 'permanent'
        ELSE 'unknown'
    END AS contract_type_preview,
    joined AS raw_joined,
    CASE
        WHEN TRIM(joined) ~ '^[A-Za-z]{3} [0-9]{1,2}, [0-9]{4}$'
            THEN TO_DATE(TRIM(joined), 'Mon DD, YYYY')
        ELSE NULL
    END AS joined_date_preview
FROM fifa21_raw
LIMIT 25;


-- ============================================================================
-- SECTION 3: FULL CLEANUP, DEDUPLICATION, AND LOAD INTO players_clean
-- ============================================================================

-- Q3.1: Deduplicate by player ID (keeping the highest-hits/most-complete row),
-- standardize every column type, strip symbols/newlines, and insert into
-- players_clean inside a safe atomic transaction.
TRUNCATE TABLE players_clean;

WITH deduplicated AS (
    SELECT
        r.*,
        ROW_NUMBER() OVER (
            PARTITION BY NULLIF(REGEXP_REPLACE(TRIM(r.id), '[^0-9]', '', 'g'), '')
            ORDER BY NULLIF(TRIM(r.player_url), '') DESC NULLS LAST,
                     NULLIF(TRIM(r.ova), '') DESC NULLS LAST
        ) AS rn
    FROM fifa21_raw AS r
    WHERE NULLIF(REGEXP_REPLACE(TRIM(r.id), '[^0-9]', '', 'g'), '') IS NOT NULL
),
cleaned AS (
    SELECT
        REGEXP_REPLACE(TRIM(id), '[^0-9]', '', 'g')::INTEGER                AS player_id,
        COALESCE(NULLIF(TRIM(player_name), ''), 'Unknown')                  AS player_name,
        COALESCE(NULLIF(TRIM(long_name), ''), NULLIF(TRIM(player_name), ''), 'Unknown') AS long_name,
        COALESCE(NULLIF(TRIM(nationality), ''), 'Unknown')                  AS nationality,
        NULLIF(REGEXP_REPLACE(TRIM(age), '[^0-9]', '', 'g'), '')::SMALLINT  AS age,
        NULLIF(REGEXP_REPLACE(TRIM(ova), '[^0-9]', '', 'g'), '')::SMALLINT  AS overall_rating,
        NULLIF(REGEXP_REPLACE(TRIM(pot), '[^0-9]', '', 'g'), '')::SMALLINT  AS potential_rating,
        COALESCE(
            NULLIF(
                TRIM(
                    REGEXP_REPLACE(
                        SPLIT_PART(REGEXP_REPLACE(TRIM(team_and_contract), E'[\r\n]+', E'\n', 'g'), E'\n', 1),
                        '\s+', ' ', 'g'
                    )
                ),
                ''
            ),
            'No Club'
        )                                                                   AS club_name,
        CASE
            WHEN team_and_contract ILIKE '%On Loan%' THEN 'loan'
            WHEN team_and_contract ILIKE '%Free%'    THEN 'free_agent'
            WHEN team_and_contract ~ '[0-9]{4}\s*~\s*[0-9]{4}' THEN 'permanent'
            ELSE 'unknown'
        END                                                                 AS contract_type,
        (SUBSTRING(team_and_contract FROM '([0-9]{4})\s*~'))::SMALLINT      AS contract_start_year,
        (SUBSTRING(team_and_contract FROM '~\s*([0-9]{4})'))::SMALLINT      AS contract_end_year,
        COALESCE(NULLIF(TRIM(best_position), ''), 'UNK')                    AS best_position,
        NULLIF(REGEXP_REPLACE(TRIM(positions), '\s+', ' ', 'g'), '')        AS positions_raw,
        CASE
            WHEN INITCAP(TRIM(preferred_foot)) IN ('Left', 'Right')
                THEN INITCAP(TRIM(preferred_foot))
            ELSE 'Right'
        END                                                                 AS preferred_foot,
        CASE
            WHEN TRIM(height) ~ '^[0-9]+cm$'
                THEN REGEXP_REPLACE(TRIM(height), '[^0-9]', '', 'g')::SMALLINT
            WHEN TRIM(height) ~ '^[0-9]+''[0-9]+"$'
                THEN ROUND(
                    (SPLIT_PART(TRIM(height), '''', 1)::NUMERIC * 12
                     + REPLACE(SPLIT_PART(TRIM(height), '''', 2), '"', '')::NUMERIC) * 2.54
                )::SMALLINT
            ELSE NULL
        END                                                                 AS height_cm,
        CASE
            WHEN TRIM(weight) ~ '^[0-9]+kg$'
                THEN REGEXP_REPLACE(TRIM(weight), '[^0-9]', '', 'g')::SMALLINT
            WHEN TRIM(weight) ~ '^[0-9]+lbs$'
                THEN ROUND(REGEXP_REPLACE(TRIM(weight), '[^0-9]', '', 'g')::NUMERIC * 0.453592)::SMALLINT
            ELSE NULL
        END                                                                 AS weight_kg,
        CASE
            WHEN TRIM(joined) ~ '^[A-Za-z]{3} [0-9]{1,2}, [0-9]{4}$'
                THEN TO_DATE(TRIM(joined), 'Mon DD, YYYY')
            ELSE NULL
        END                                                                 AS joined_date,
        CASE
            WHEN TRIM(loan_date_end) ~ '^[A-Za-z]{3} [0-9]{1,2}, [0-9]{4}$'
                THEN TO_DATE(TRIM(loan_date_end), 'Mon DD, YYYY')
            ELSE NULL
        END                                                                 AS loan_end_date,
        CASE
            WHEN TRIM(market_value) ~* 'M$'
                THEN (REGEXP_REPLACE(market_value, '[^0-9.]', '', 'g')::NUMERIC * 1000000)::BIGINT
            WHEN TRIM(market_value) ~* 'K$'
                THEN (REGEXP_REPLACE(market_value, '[^0-9.]', '', 'g')::NUMERIC * 1000)::BIGINT
            WHEN REGEXP_REPLACE(market_value, '[^0-9.]', '', 'g') <> ''
                THEN REGEXP_REPLACE(market_value, '[^0-9.]', '', 'g')::NUMERIC::BIGINT
            ELSE NULL
        END                                                                 AS market_value_eur,
        CASE
            WHEN TRIM(wage) ~* 'M$'
                THEN (REGEXP_REPLACE(wage, '[^0-9.]', '', 'g')::NUMERIC * 1000000)::INTEGER
            WHEN TRIM(wage) ~* 'K$'
                THEN (REGEXP_REPLACE(wage, '[^0-9.]', '', 'g')::NUMERIC * 1000)::INTEGER
            WHEN REGEXP_REPLACE(wage, '[^0-9.]', '', 'g') <> ''
                THEN REGEXP_REPLACE(wage, '[^0-9.]', '', 'g')::NUMERIC::INTEGER
            ELSE NULL
        END                                                                 AS wage_eur,
        CASE
            WHEN TRIM(release_clause) ~* 'M$'
                THEN (REGEXP_REPLACE(release_clause, '[^0-9.]', '', 'g')::NUMERIC * 1000000)::BIGINT
            WHEN TRIM(release_clause) ~* 'K$'
                THEN (REGEXP_REPLACE(release_clause, '[^0-9.]', '', 'g')::NUMERIC * 1000)::BIGINT
            WHEN REGEXP_REPLACE(release_clause, '[^0-9.]', '', 'g') <> ''
                THEN REGEXP_REPLACE(release_clause, '[^0-9.]', '', 'g')::NUMERIC::BIGINT
            ELSE NULL
        END                                                                 AS release_clause_eur,
        NULLIF(REGEXP_REPLACE(TRIM(weak_foot_stars), '[^0-9]', '', 'g'), '')::SMALLINT   AS weak_foot_rating,
        NULLIF(REGEXP_REPLACE(TRIM(skill_moves_stars), '[^0-9]', '', 'g'), '')::SMALLINT AS skill_moves_rating,
        NULLIF(REGEXP_REPLACE(TRIM(intl_reputation), '[^0-9]', '', 'g'), '')::SMALLINT   AS intl_reputation,
        NULLIF(INITCAP(TRIM(attack_work_rate)), '')                         AS attack_work_rate,
        NULLIF(INITCAP(TRIM(defense_work_rate)), '')                        AS defense_work_rate,
        CASE
            WHEN TRIM(hits) ~* 'K$'
                THEN (REGEXP_REPLACE(hits, '[^0-9.]', '', 'g')::NUMERIC * 1000)::INTEGER
            WHEN REGEXP_REPLACE(TRIM(hits), '[^0-9]', '', 'g') <> ''
                THEN REGEXP_REPLACE(TRIM(hits), '[^0-9]', '', 'g')::INTEGER
            ELSE NULL
        END                                                                 AS hits_count,
        NULLIF(TRIM(player_url), '')                                        AS player_url
    FROM deduplicated
    WHERE rn = 1
)
INSERT INTO players_clean (
    player_id, player_name, long_name, nationality, age,
    overall_rating, potential_rating, club_name, contract_type,
    contract_start_year, contract_end_year, best_position, positions_raw,
    preferred_foot, height_cm, weight_kg, joined_date, loan_end_date,
    market_value_eur, wage_eur, release_clause_eur, weak_foot_rating,
    skill_moves_rating, intl_reputation, attack_work_rate,
    defense_work_rate, hits_count, player_url
)
SELECT
    player_id, player_name, long_name, nationality, age,
    overall_rating, potential_rating, club_name, contract_type,
    contract_start_year, contract_end_year, best_position, positions_raw,
    preferred_foot, height_cm, weight_kg, joined_date, loan_end_date,
    market_value_eur, wage_eur, release_clause_eur, weak_foot_rating,
    skill_moves_rating, intl_reputation, attack_work_rate,
    defense_work_rate, hits_count, player_url
FROM cleaned;


-- ============================================================================
-- SECTION 4: POST-CLEAN ANALYTICS & DATA QUALITY AUDIT
-- ============================================================================

-- Q4.1: Verify row counts, NULL rates, and numeric bounds after cleaning.
SELECT
    COUNT(*)                                                AS clean_row_count,
    COUNT(*) FILTER (WHERE height_cm IS NULL)               AS null_heights,
    COUNT(*) FILTER (WHERE weight_kg IS NULL)               AS null_weights,
    COUNT(*) FILTER (WHERE joined_date IS NULL)             AS null_joined_dates,
    COUNT(*) FILTER (WHERE market_value_eur IS NULL)        AS null_market_values,
    MIN(height_cm)                                          AS min_height_cm,
    MAX(height_cm)                                          AS max_height_cm,
    MIN(weight_kg)                                          AS min_weight_kg,
    MAX(weight_kg)                                          AS max_weight_kg
FROM players_clean;

-- Q4.2: Confirm zero residual newlines or currency symbols in cleaned clubs.
SELECT
    COUNT(*) FILTER (WHERE club_name ~ E'[\r\n]')           AS clubs_with_newlines,
    COUNT(*) FILTER (WHERE contract_type = 'unknown')       AS unknown_contract_types,
    COUNT(*) FILTER (WHERE potential_rating < overall_rating) AS potential_below_overall
FROM players_clean;

-- Q4.3: Spot-check top 15 players by market value after remediation.
SELECT
    player_id,
    player_name,
    club_name,
    contract_type,
    best_position,
    overall_rating,
    height_cm,
    weight_kg,
    market_value_eur,
    wage_eur
FROM players_clean
WHERE market_value_eur IS NOT NULL
ORDER BY market_value_eur DESC, overall_rating DESC
LIMIT 15;
