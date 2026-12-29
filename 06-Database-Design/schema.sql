-- ============================================================================
-- Module 06: Database Design
-- Dataset:   TMDB 5000 Movie Dataset (tmdb/tmdb-movie-metadata)
-- File:      schema.sql
-- Engine:    PostgreSQL 14+
-- ============================================================================
-- Progressive schema evolution:
--   Stage 0: Unnormalized Form (UNF) staging tables with JSON-in-cell arrays
--   Stage 1: First Normal Form (1NF) atomic values (no repeating JSON groups)
--   Stage 2: Second Normal Form (2NF) removing partial dependencies
--   Stage 3: Third Normal Form / BCNF (3NF) full entity & junction separation
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS unf;
CREATE SCHEMA IF NOT EXISTS nf1;
CREATE SCHEMA IF NOT EXISTS nf2;
CREATE SCHEMA IF NOT EXISTS nf3;

-- ============================================================================
-- STAGE 0: UNNORMALIZED FORM (UNF) — Raw CSV Staging Tables
-- Problem: Repeating groups packed inside JSON text columns (genres, keywords,
-- production_companies, cast, crew).
-- ============================================================================

DROP TABLE IF EXISTS unf.raw_credits;
DROP TABLE IF EXISTS unf.raw_movies;

CREATE TABLE unf.raw_movies (
    budget                BIGINT,
    genres                JSONB,
    homepage              TEXT,
    movie_id              INTEGER,
    keywords              JSONB,
    original_language     TEXT,
    original_title        TEXT,
    overview              TEXT,
    popularity            NUMERIC(12, 6),
    production_companies  JSONB,
    production_countries  JSONB,
    release_date          DATE,
    revenue               BIGINT,
    runtime               NUMERIC(6, 1),
    spoken_languages      JSONB,
    status                TEXT,
    tagline               TEXT,
    title                 TEXT,
    vote_average          NUMERIC(4, 2),
    vote_count            INTEGER
);

CREATE TABLE unf.raw_credits (
    movie_id     INTEGER,
    title        TEXT,
    cast_json    JSONB,
    crew_json    JSONB
);

-- Load raw CSV files into UNF staging tables via psql client-side \copy.
-- Run from the 06-Database-Design directory after unzipping into data/raw/.
\copy unf.raw_movies (budget, genres, homepage, movie_id, keywords, original_language, original_title, overview, popularity, production_companies, production_countries, release_date, revenue, runtime, spoken_languages, status, tagline, title, vote_average, vote_count) FROM 'data/raw/tmdb_5000_movies.csv' WITH (FORMAT csv, HEADER true, NULL '');
\copy unf.raw_credits (movie_id, title, cast_json, crew_json) FROM 'data/raw/tmdb_5000_credits.csv' WITH (FORMAT csv, HEADER true, NULL '');


-- ============================================================================
-- STAGE 1: FIRST NORMAL FORM (1NF) — Atomic Values Only
-- Improvement: JSON arrays are exploded into separate atomic rows.
-- Remaining flaw: Composite keys carry partial dependencies (e.g., movie_title
-- and genre_name both repeat on every (movie_id, genre_id) row).
-- ============================================================================

DROP TABLE IF EXISTS nf1.movie_genres_flat;
DROP TABLE IF EXISTS nf1.movie_cast_flat;

CREATE TABLE nf1.movie_genres_flat (
    movie_id     INTEGER NOT NULL,
    movie_title  TEXT    NOT NULL,
    genre_id     INTEGER NOT NULL,
    genre_name   TEXT    NOT NULL,
    PRIMARY KEY (movie_id, genre_id)
);

CREATE TABLE nf1.movie_cast_flat (
    movie_id       INTEGER NOT NULL,
    movie_title    TEXT    NOT NULL,
    person_id      INTEGER NOT NULL,
    person_name    TEXT    NOT NULL,
    cast_id        INTEGER,
    character_name TEXT,
    cast_order     INTEGER,
    PRIMARY KEY (movie_id, person_id, cast_id)
);


-- ============================================================================
-- STAGE 2: SECOND NORMAL FORM (2NF) — Remove Partial Dependencies
-- Improvement: Non-key attributes depend on the WHOLE primary key.
-- Remaining flaw: Transitive dependencies remain (e.g., movie status strings
-- or country/language names still embedded as free text inside fact rows).
-- ============================================================================

DROP TABLE IF EXISTS nf2.movie_genres;
DROP TABLE IF EXISTS nf2.movies_base;
DROP TABLE IF EXISTS nf2.genres;

CREATE TABLE nf2.genres (
    genre_id   INTEGER PRIMARY KEY,
    genre_name TEXT    NOT NULL UNIQUE
);

CREATE TABLE nf2.movies_base (
    movie_id          INTEGER       PRIMARY KEY,
    title             TEXT          NOT NULL,
    original_language CHAR(2)       NOT NULL,
    release_date      DATE,
    budget            BIGINT        NOT NULL DEFAULT 0 CHECK (budget >= 0),
    revenue           BIGINT        NOT NULL DEFAULT 0 CHECK (revenue >= 0),
    status_name       TEXT
);

CREATE TABLE nf2.movie_genres (
    movie_id INTEGER NOT NULL REFERENCES nf2.movies_base (movie_id),
    genre_id INTEGER NOT NULL REFERENCES nf2.genres (genre_id),
    PRIMARY KEY (movie_id, genre_id)
);


-- ============================================================================
-- STAGE 3: THIRD NORMAL FORM / BCNF (3NF) — Full Relational Production Schema
-- Improvement: Every non-key attribute depends solely on the key, the whole
-- key, and nothing but the key. Strong PKs, FKs, UNIQUE, NOT NULL, and CHECK
-- constraints enforce integrity declaratively in PostgreSQL.
-- ============================================================================

DROP TABLE IF EXISTS nf3.movie_crew;
DROP TABLE IF EXISTS nf3.movie_cast;
DROP TABLE IF EXISTS nf3.movie_spoken_languages;
DROP TABLE IF EXISTS nf3.movie_countries;
DROP TABLE IF EXISTS nf3.movie_companies;
DROP TABLE IF EXISTS nf3.movie_keywords;
DROP TABLE IF EXISTS nf3.movie_genres;
DROP TABLE IF EXISTS nf3.movies;
DROP TABLE IF EXISTS nf3.release_statuses;
DROP TABLE IF EXISTS nf3.languages;
DROP TABLE IF EXISTS nf3.countries;
DROP TABLE IF EXISTS nf3.companies;
DROP TABLE IF EXISTS nf3.keywords;
DROP TABLE IF EXISTS nf3.genres;
DROP TABLE IF EXISTS nf3.people;

CREATE TABLE nf3.languages (
    iso_639_1     CHAR(2) PRIMARY KEY CHECK (iso_639_1 ~ '^[a-z]{2}$'),
    language_name TEXT    NOT NULL
);

CREATE TABLE nf3.release_statuses (
    status_id   SMALLSERIAL PRIMARY KEY,
    status_name TEXT        NOT NULL UNIQUE
);

CREATE TABLE nf3.genres (
    genre_id   INTEGER PRIMARY KEY,
    genre_name TEXT    NOT NULL UNIQUE CHECK (LENGTH(TRIM(genre_name)) > 0)
);

CREATE TABLE nf3.keywords (
    keyword_id   INTEGER PRIMARY KEY,
    keyword_name TEXT    NOT NULL UNIQUE CHECK (LENGTH(TRIM(keyword_name)) > 0)
);

CREATE TABLE nf3.companies (
    company_id   INTEGER PRIMARY KEY,
    company_name TEXT    NOT NULL CHECK (LENGTH(TRIM(company_name)) > 0)
);

CREATE TABLE nf3.countries (
    iso_3166_1   CHAR(2) PRIMARY KEY CHECK (iso_3166_1 ~ '^[A-Z]{2}$'),
    country_name TEXT    NOT NULL UNIQUE
);

CREATE TABLE nf3.people (
    person_id   INTEGER  PRIMARY KEY,
    person_name TEXT     NOT NULL CHECK (LENGTH(TRIM(person_name)) > 0),
    gender_code SMALLINT CHECK (gender_code IN (0, 1, 2, 3))
);

CREATE TABLE nf3.movies (
    movie_id          INTEGER        PRIMARY KEY,
    title             TEXT           NOT NULL CHECK (LENGTH(TRIM(title)) > 0),
    original_title    TEXT           NOT NULL,
    original_language CHAR(2)        NOT NULL REFERENCES nf3.languages (iso_639_1),
    status_id         SMALLINT       REFERENCES nf3.release_statuses (status_id),
    release_date      DATE,
    runtime_minutes   NUMERIC(6, 1)  CHECK (runtime_minutes IS NULL OR runtime_minutes >= 0),
    budget_usd        BIGINT         NOT NULL DEFAULT 0 CHECK (budget_usd >= 0),
    revenue_usd       BIGINT         NOT NULL DEFAULT 0 CHECK (revenue_usd >= 0),
    popularity        NUMERIC(12, 6) CHECK (popularity IS NULL OR popularity >= 0),
    vote_average      NUMERIC(4, 2)  CHECK (vote_average IS NULL OR vote_average BETWEEN 0 AND 10),
    vote_count        INTEGER        NOT NULL DEFAULT 0 CHECK (vote_count >= 0),
    homepage          TEXT,
    tagline           TEXT,
    overview          TEXT
);

CREATE TABLE nf3.movie_genres (
    movie_id INTEGER NOT NULL REFERENCES nf3.movies (movie_id) ON DELETE CASCADE,
    genre_id INTEGER NOT NULL REFERENCES nf3.genres (genre_id),
    PRIMARY KEY (movie_id, genre_id)
);

CREATE TABLE nf3.movie_keywords (
    movie_id   INTEGER NOT NULL REFERENCES nf3.movies (movie_id) ON DELETE CASCADE,
    keyword_id INTEGER NOT NULL REFERENCES nf3.keywords (keyword_id),
    PRIMARY KEY (movie_id, keyword_id)
);

CREATE TABLE nf3.movie_companies (
    movie_id   INTEGER NOT NULL REFERENCES nf3.movies (movie_id) ON DELETE CASCADE,
    company_id INTEGER NOT NULL REFERENCES nf3.companies (company_id),
    PRIMARY KEY (movie_id, company_id)
);

CREATE TABLE nf3.movie_countries (
    movie_id   INTEGER NOT NULL REFERENCES nf3.movies (movie_id) ON DELETE CASCADE,
    iso_3166_1 CHAR(2) NOT NULL REFERENCES nf3.countries (iso_3166_1),
    PRIMARY KEY (movie_id, iso_3166_1)
);

CREATE TABLE nf3.movie_spoken_languages (
    movie_id  INTEGER NOT NULL REFERENCES nf3.movies (movie_id) ON DELETE CASCADE,
    iso_639_1 CHAR(2) NOT NULL REFERENCES nf3.languages (iso_639_1),
    PRIMARY KEY (movie_id, iso_639_1)
);

CREATE TABLE nf3.movie_cast (
    credit_id      TEXT     PRIMARY KEY,
    movie_id       INTEGER  NOT NULL REFERENCES nf3.movies (movie_id) ON DELETE CASCADE,
    person_id      INTEGER  NOT NULL REFERENCES nf3.people (person_id),
    character_name TEXT,
    cast_order     INTEGER  NOT NULL CHECK (cast_order >= 0)
);

CREATE TABLE nf3.movie_crew (
    credit_id  TEXT    PRIMARY KEY,
    movie_id   INTEGER NOT NULL REFERENCES nf3.movies (movie_id) ON DELETE CASCADE,
    person_id  INTEGER NOT NULL REFERENCES nf3.people (person_id),
    department TEXT    NOT NULL,
    job_title  TEXT    NOT NULL
);
