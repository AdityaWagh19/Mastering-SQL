-- ============================================================================
-- Module 06: Database Design
-- Dataset:   TMDB 5000 Movie Dataset
-- File:      queries.sql
-- Engine:    PostgreSQL 14+
-- ============================================================================

-- ============================================================================
-- SECTION 1: PROFILE UNF STAGING TABLES
-- ============================================================================

-- Q1.1: Inspect raw counts and check for duplicate movie_ids or NULL JSON
-- arrays in the unnormalized staging tables.
SELECT
    (SELECT COUNT(*) FROM unf.raw_movies)                                        AS raw_movie_rows,
    (SELECT COUNT(DISTINCT movie_id) FROM unf.raw_movies)                        AS distinct_movie_ids,
    (SELECT COUNT(*) FROM unf.raw_credits)                                       AS raw_credit_rows,
    (SELECT COUNT(*) FROM unf.raw_movies WHERE jsonb_array_length(genres) = 0)   AS movies_without_genres,
    (SELECT COUNT(*) FROM unf.raw_movies WHERE release_date IS NULL)             AS movies_without_release_date;


-- ============================================================================
-- SECTION 2: POPULATE 3NF DIMENSION & FACT TABLES FROM JSONB
-- ============================================================================

-- Q2.1: Populate languages from both original_language and spoken_languages.
INSERT INTO nf3.languages (iso_639_1, language_name)
SELECT DISTINCT
    code,
    COALESCE(NULLIF(TRIM(lang_name), ''), code) AS language_name
FROM (
    SELECT
        LOWER(TRIM(original_language)) AS code,
        UPPER(TRIM(original_language)) AS lang_name
    FROM unf.raw_movies
    WHERE original_language ~ '^[A-Za-z]{2}$'
    UNION
    SELECT
        LOWER(TRIM(elem ->> 'iso_639_1')) AS code,
        elem ->> 'name'                   AS lang_name
    FROM unf.raw_movies,
         LATERAL jsonb_array_elements(COALESCE(spoken_languages, '[]'::JSONB)) AS elem
    WHERE (elem ->> 'iso_639_1') ~ '^[A-Za-z]{2}$'
) AS combined_langs
ON CONFLICT (iso_639_1) DO NOTHING;

-- Q2.2: Populate release_statuses lookup table.
INSERT INTO nf3.release_statuses (status_name)
SELECT DISTINCT TRIM(status)
FROM unf.raw_movies
WHERE NULLIF(TRIM(status), '') IS NOT NULL
ON CONFLICT (status_name) DO NOTHING;

-- Q2.3: Populate genres, keywords, companies, and countries lookup tables.
INSERT INTO nf3.genres (genre_id, genre_name)
SELECT DISTINCT
    (elem ->> 'id')::INTEGER AS genre_id,
    TRIM(elem ->> 'name')    AS genre_name
FROM unf.raw_movies,
     LATERAL jsonb_array_elements(COALESCE(genres, '[]'::JSONB)) AS elem
ON CONFLICT (genre_id) DO NOTHING;

INSERT INTO nf3.keywords (keyword_id, keyword_name)
SELECT DISTINCT
    (elem ->> 'id')::INTEGER AS keyword_id,
    TRIM(elem ->> 'name')    AS keyword_name
FROM unf.raw_movies,
     LATERAL jsonb_array_elements(COALESCE(keywords, '[]'::JSONB)) AS elem
ON CONFLICT (keyword_id) DO NOTHING;

INSERT INTO nf3.companies (company_id, company_name)
SELECT DISTINCT
    (elem ->> 'id')::INTEGER AS company_id,
    TRIM(elem ->> 'name')    AS company_name
FROM unf.raw_movies,
     LATERAL jsonb_array_elements(COALESCE(production_companies, '[]'::JSONB)) AS elem
ON CONFLICT (company_id) DO NOTHING;

INSERT INTO nf3.countries (iso_3166_1, country_name)
SELECT DISTINCT
    UPPER(TRIM(elem ->> 'iso_3166_1')) AS iso_3166_1,
    TRIM(elem ->> 'name')              AS country_name
FROM unf.raw_movies,
     LATERAL jsonb_array_elements(COALESCE(production_countries, '[]'::JSONB)) AS elem
WHERE (elem ->> 'iso_3166_1') ~ '^[A-Za-z]{2}$'
ON CONFLICT (iso_3166_1) DO NOTHING;

-- Q2.4: Populate unified people dimension from both cast and crew JSON arrays.
INSERT INTO nf3.people (person_id, person_name, gender_code)
SELECT DISTINCT ON (person_id)
    person_id,
    person_name,
    gender_code
FROM (
    SELECT
        (elem ->> 'id')::INTEGER     AS person_id,
        TRIM(elem ->> 'name')        AS person_name,
        (elem ->> 'gender')::SMALLINT AS gender_code
    FROM unf.raw_credits,
         LATERAL jsonb_array_elements(COALESCE(cast_json, '[]'::JSONB)) AS elem
    UNION ALL
    SELECT
        (elem ->> 'id')::INTEGER     AS person_id,
        TRIM(elem ->> 'name')        AS person_name,
        (elem ->> 'gender')::SMALLINT AS gender_code
    FROM unf.raw_credits,
         LATERAL jsonb_array_elements(COALESCE(crew_json, '[]'::JSONB)) AS elem
) AS all_people
WHERE person_id IS NOT NULL
  AND NULLIF(person_name, '') IS NOT NULL
ORDER BY person_id, gender_code DESC NULLS LAST
ON CONFLICT (person_id) DO NOTHING;

-- Q2.5: Populate core nf3.movies table referencing normalized lookup keys.
INSERT INTO nf3.movies (
    movie_id, title, original_title, original_language, status_id,
    release_date, runtime_minutes, budget_usd, revenue_usd,
    popularity, vote_average, vote_count, homepage, tagline, overview
)
SELECT
    rm.movie_id,
    TRIM(rm.title)                  AS title,
    TRIM(rm.original_title)         AS original_title,
    LOWER(TRIM(rm.original_language)) AS original_language,
    rs.status_id,
    rm.release_date,
    rm.runtime                      AS runtime_minutes,
    COALESCE(rm.budget, 0)          AS budget_usd,
    COALESCE(rm.revenue, 0)         AS revenue_usd,
    rm.popularity,
    rm.vote_average,
    COALESCE(rm.vote_count, 0)      AS vote_count,
    NULLIF(TRIM(rm.homepage), '')   AS homepage,
    NULLIF(TRIM(rm.tagline), '')    AS tagline,
    NULLIF(TRIM(rm.overview), '')   AS overview
FROM unf.raw_movies AS rm
LEFT JOIN nf3.release_statuses AS rs
    ON rs.status_name = TRIM(rm.status)
ON CONFLICT (movie_id) DO NOTHING;


-- ============================================================================
-- SECTION 3: POPULATE M:N JUNCTION TABLES
-- ============================================================================

-- Q3.1: Load movie_genres, movie_keywords, movie_companies, movie_countries,
-- and movie_spoken_languages junction tables.
INSERT INTO nf3.movie_genres (movie_id, genre_id)
SELECT DISTINCT
    rm.movie_id,
    (elem ->> 'id')::INTEGER
FROM unf.raw_movies AS rm,
     LATERAL jsonb_array_elements(COALESCE(rm.genres, '[]'::JSONB)) AS elem
ON CONFLICT (movie_id, genre_id) DO NOTHING;

INSERT INTO nf3.movie_keywords (movie_id, keyword_id)
SELECT DISTINCT
    rm.movie_id,
    (elem ->> 'id')::INTEGER
FROM unf.raw_movies AS rm,
     LATERAL jsonb_array_elements(COALESCE(rm.keywords, '[]'::JSONB)) AS elem
ON CONFLICT (movie_id, keyword_id) DO NOTHING;

INSERT INTO nf3.movie_companies (movie_id, company_id)
SELECT DISTINCT
    rm.movie_id,
    (elem ->> 'id')::INTEGER
FROM unf.raw_movies AS rm,
     LATERAL jsonb_array_elements(COALESCE(rm.production_companies, '[]'::JSONB)) AS elem
ON CONFLICT (movie_id, company_id) DO NOTHING;

INSERT INTO nf3.movie_countries (movie_id, iso_3166_1)
SELECT DISTINCT
    rm.movie_id,
    UPPER(TRIM(elem ->> 'iso_3166_1'))
FROM unf.raw_movies AS rm,
     LATERAL jsonb_array_elements(COALESCE(rm.production_countries, '[]'::JSONB)) AS elem
WHERE (elem ->> 'iso_3166_1') ~ '^[A-Za-z]{2}$'
ON CONFLICT (movie_id, iso_3166_1) DO NOTHING;

INSERT INTO nf3.movie_spoken_languages (movie_id, iso_639_1)
SELECT DISTINCT
    rm.movie_id,
    LOWER(TRIM(elem ->> 'iso_639_1'))
FROM unf.raw_movies AS rm,
     LATERAL jsonb_array_elements(COALESCE(rm.spoken_languages, '[]'::JSONB)) AS elem
WHERE (elem ->> 'iso_639_1') ~ '^[A-Za-z]{2}$'
ON CONFLICT (movie_id, iso_639_1) DO NOTHING;

-- Q3.2: Load movie_cast and movie_crew junction tables.
INSERT INTO nf3.movie_cast (credit_id, movie_id, person_id, character_name, cast_order)
SELECT DISTINCT
    elem ->> 'credit_id'            AS credit_id,
    rc.movie_id,
    (elem ->> 'id')::INTEGER        AS person_id,
    NULLIF(TRIM(elem ->> 'character'), '') AS character_name,
    COALESCE((elem ->> 'order')::INTEGER, 0) AS cast_order
FROM unf.raw_credits AS rc,
     LATERAL jsonb_array_elements(COALESCE(rc.cast_json, '[]'::JSONB)) AS elem
ON CONFLICT (credit_id) DO NOTHING;

INSERT INTO nf3.movie_crew (credit_id, movie_id, person_id, department, job_title)
SELECT DISTINCT
    elem ->> 'credit_id'     AS credit_id,
    rc.movie_id,
    (elem ->> 'id')::INTEGER AS person_id,
    COALESCE(NULLIF(TRIM(elem ->> 'department'), ''), 'Unknown') AS department,
    COALESCE(NULLIF(TRIM(elem ->> 'job'), ''), 'Unknown')        AS job_title
FROM unf.raw_credits AS rc,
     LATERAL jsonb_array_elements(COALESCE(rc.crew_json, '[]'::JSONB)) AS elem
ON CONFLICT (credit_id) DO NOTHING;


-- ============================================================================
-- SECTION 4: DECLARATIVE CONSTRAINT INTEGRITY TESTS (ROLLED BACK SAFELY)
-- ============================================================================

-- Q4.1: Valid transactional test insert — succeeds inside transaction and is
-- immediately rolled back so production data stays untouched.
BEGIN;

INSERT INTO nf3.movies (
    movie_id, title, original_title, original_language,
    budget_usd, revenue_usd, vote_average, vote_count
)
VALUES (
    9999999, 'Integrity Test Film', 'Integrity Test Film', 'en',
    1000000, 2500000, 7.50, 120
);

SELECT movie_id, title, budget_usd, revenue_usd
FROM nf3.movies
WHERE movie_id = 9999999;

ROLLBACK;

-- Q4.2: Negative test cases (uncomment individually to verify PostgreSQL
-- rejects every invalid write):
--
-- 1) CHECK violation (negative budget):
--    INSERT INTO nf3.movies (movie_id, title, original_title, original_language, budget_usd)
--    VALUES (9999998, 'Bad Budget', 'Bad Budget', 'en', -500);
--
-- 2) CHECK violation (vote_average > 10):
--    INSERT INTO nf3.movies (movie_id, title, original_title, original_language, vote_average)
--    VALUES (9999997, 'Bad Rating', 'Bad Rating', 'en', 11.5);
--
-- 3) FOREIGN KEY violation (non-existent language code):
--    INSERT INTO nf3.movies (movie_id, title, original_title, original_language)
--    VALUES (9999996, 'Bad Language', 'Bad Language', 'zz');
--
-- 4) UNIQUE violation (duplicate genre name):
--    INSERT INTO nf3.genres (genre_id, genre_name)
--    VALUES (9999995, 'Action');


-- ============================================================================
-- SECTION 5: NORMALIZED ANALYTICS & RECONCILIATION AUDIT
-- ============================================================================

-- Q5.1: Reconcile movie row count and total revenue between UNF and 3NF to
-- verify lossless normalization.
SELECT
    (SELECT COUNT(*) FROM unf.raw_movies)        AS unf_movie_count,
    (SELECT COUNT(*) FROM nf3.movies)            AS nf3_movie_count,
    (SELECT SUM(budget) FROM unf.raw_movies)     AS unf_total_budget,
    (SELECT SUM(budget_usd) FROM nf3.movies)     AS nf3_total_budget,
    (SELECT SUM(revenue) FROM unf.raw_movies)    AS unf_total_revenue,
    (SELECT SUM(revenue_usd) FROM nf3.movies)    AS nf3_total_revenue;

-- Q5.2: Which directors have grossed the highest cumulative box-office revenue
-- across movies stored in the normalized 3NF schema?
SELECT
    p.person_id,
    p.person_name               AS director_name,
    COUNT(DISTINCT m.movie_id)  AS movies_directed,
    SUM(m.revenue_usd)          AS total_revenue_usd,
    ROUND(AVG(m.vote_average)::NUMERIC, 2) AS avg_vote
FROM nf3.movie_crew AS mc
INNER JOIN nf3.people AS p
    ON p.person_id = mc.person_id
INNER JOIN nf3.movies AS m
    ON m.movie_id = mc.movie_id
WHERE mc.job_title = 'Director'
GROUP BY p.person_id, p.person_name
HAVING COUNT(DISTINCT m.movie_id) >= 5
ORDER BY total_revenue_usd DESC
LIMIT 15;
