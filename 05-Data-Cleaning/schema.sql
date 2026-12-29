-- ============================================================================
-- Module 05: Data Cleaning
-- Dataset:   FIFA 21 Messy, Raw Dataset for Cleaning / Exploring
--            (yagunnersya/fifa-21-messy-raw-dataset-for-cleaning-exploring)
-- File:      schema.sql
-- Engine:    PostgreSQL 14+
-- ============================================================================

-- Staging table uses TEXT for every column so dirty values (symbols, mixed
-- units, newlines, invalid dates) load without aborting \copy.
DROP TABLE IF EXISTS players_clean;
DROP TABLE IF EXISTS fifa21_raw;

CREATE TABLE fifa21_raw (
    id                 TEXT,
    player_name        TEXT,
    long_name          TEXT,
    photo_url          TEXT,
    player_url         TEXT,
    nationality        TEXT,
    age                TEXT,
    ova                TEXT,
    pot                TEXT,
    club               TEXT,
    contract           TEXT,
    positions          TEXT,
    height             TEXT,
    weight             TEXT,
    preferred_foot     TEXT,
    bov                TEXT,
    best_position      TEXT,
    joined             TEXT,
    loan_date_end      TEXT,
    market_value       TEXT,
    wage               TEXT,
    release_clause     TEXT,
    attacking          TEXT,
    crossing           TEXT,
    finishing          TEXT,
    heading_accuracy   TEXT,
    short_passing      TEXT,
    volleys            TEXT,
    skill              TEXT,
    dribbling          TEXT,
    curve              TEXT,
    fk_accuracy        TEXT,
    long_passing       TEXT,
    ball_control       TEXT,
    movement           TEXT,
    acceleration       TEXT,
    sprint_speed       TEXT,
    agility            TEXT,
    reactions          TEXT,
    balance            TEXT,
    power              TEXT,
    shot_power         TEXT,
    jumping            TEXT,
    stamina            TEXT,
    strength           TEXT,
    long_shots         TEXT,
    mentality          TEXT,
    aggression         TEXT,
    interceptions      TEXT,
    positioning        TEXT,
    vision             TEXT,
    penalties          TEXT,
    composure          TEXT,
    defending          TEXT,
    marking            TEXT,
    standing_tackle    TEXT,
    sliding_tackle     TEXT,
    goalkeeping        TEXT,
    gk_diving          TEXT,
    gk_handling        TEXT,
    gk_kicking         TEXT,
    gk_positioning     TEXT,
    gk_reflexes        TEXT,
    total_stats        TEXT,
    base_stats         TEXT,
    weak_foot_stars    TEXT,
    skill_moves_stars  TEXT,
    attack_work_rate   TEXT,
    defense_work_rate  TEXT,
    intl_reputation    TEXT,
    pac                TEXT,
    sho                TEXT,
    pas                TEXT,
    dri                TEXT,
    def                TEXT,
    phy                TEXT,
    hits               TEXT
);

-- Strongly typed target table populated by queries.sql after cleaning.
CREATE TABLE players_clean (
    player_id             INTEGER         PRIMARY KEY,
    player_name           TEXT            NOT NULL,
    long_name             TEXT            NOT NULL,
    nationality           TEXT            NOT NULL,
    age                   SMALLINT        NOT NULL CHECK (age BETWEEN 15 AND 55),
    overall_rating        SMALLINT        NOT NULL CHECK (overall_rating BETWEEN 1 AND 99),
    potential_rating      SMALLINT        NOT NULL CHECK (potential_rating BETWEEN 1 AND 99),
    club_name             TEXT            NOT NULL,
    contract_type         TEXT            NOT NULL CHECK (contract_type IN ('permanent', 'loan', 'free_agent', 'unknown')),
    contract_start_year   SMALLINT,
    contract_end_year     SMALLINT,
    best_position         TEXT            NOT NULL,
    positions_raw         TEXT,
    preferred_foot        TEXT            NOT NULL CHECK (preferred_foot IN ('Left', 'Right')),
    height_cm             SMALLINT        CHECK (height_cm BETWEEN 140 AND 220),
    weight_kg             SMALLINT        CHECK (weight_kg BETWEEN 40 AND 130),
    joined_date           DATE,
    loan_end_date         DATE,
    market_value_eur      BIGINT          CHECK (market_value_eur >= 0),
    wage_eur              INTEGER         CHECK (wage_eur >= 0),
    release_clause_eur    BIGINT          CHECK (release_clause_eur >= 0),
    weak_foot_rating      SMALLINT        CHECK (weak_foot_rating BETWEEN 1 AND 5),
    skill_moves_rating    SMALLINT        CHECK (skill_moves_rating BETWEEN 1 AND 5),
    intl_reputation       SMALLINT        CHECK (intl_reputation BETWEEN 1 AND 5),
    attack_work_rate      TEXT,
    defense_work_rate     TEXT,
    hits_count            INTEGER         CHECK (hits_count >= 0),
    player_url            TEXT
);

-- Load raw CSV into the staging table via psql client-side \copy.
-- Run from the 05-Data-Cleaning directory after unzipping into data/raw/.
-- Note: Verify header column count against fifa21 raw data v2.csv before loading.
\copy fifa21_raw FROM 'data/raw/fifa21 raw data v2.csv' WITH (FORMAT csv, HEADER true, NULL '');
