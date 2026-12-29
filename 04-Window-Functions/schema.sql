-- ============================================================================
-- Module 04: Window Functions
-- Dataset:   Formula 1 World Championship (1950 - 2024)
--            (rohanrao/formula-1-world-championship-1950-2020)
-- File:      schema.sql
-- Engine:    PostgreSQL 14+
-- ============================================================================

DROP TABLE IF EXISTS constructor_standings;
DROP TABLE IF EXISTS driver_standings;
DROP TABLE IF EXISTS lap_times;
DROP TABLE IF EXISTS pit_stops;
DROP TABLE IF EXISTS qualifying;
DROP TABLE IF EXISTS results;
DROP TABLE IF EXISTS races;
DROP TABLE IF EXISTS status;
DROP TABLE IF EXISTS seasons;
DROP TABLE IF EXISTS drivers;
DROP TABLE IF EXISTS constructors;
DROP TABLE IF EXISTS circuits;

CREATE TABLE circuits (
    circuit_id  INTEGER PRIMARY KEY,
    circuit_ref TEXT    NOT NULL UNIQUE,
    name        TEXT    NOT NULL,
    location    TEXT,
    country     TEXT,
    lat         DOUBLE PRECISION,
    lng         DOUBLE PRECISION,
    alt         INTEGER,
    url         TEXT
);

CREATE TABLE constructors (
    constructor_id  INTEGER PRIMARY KEY,
    constructor_ref TEXT    NOT NULL UNIQUE,
    name            TEXT    NOT NULL,
    nationality     TEXT,
    url             TEXT
);

CREATE TABLE drivers (
    driver_id   INTEGER PRIMARY KEY,
    driver_ref  TEXT    NOT NULL UNIQUE,
    number      INTEGER,
    code        TEXT,
    forename    TEXT    NOT NULL,
    surname     TEXT    NOT NULL,
    dob         DATE,
    nationality TEXT,
    url         TEXT
);

CREATE TABLE seasons (
    year INTEGER PRIMARY KEY,
    url  TEXT
);

CREATE TABLE status (
    status_id INTEGER PRIMARY KEY,
    status    TEXT    NOT NULL
);

CREATE TABLE races (
    race_id     INTEGER PRIMARY KEY,
    year        INTEGER NOT NULL REFERENCES seasons (year),
    round       INTEGER NOT NULL,
    circuit_id  INTEGER NOT NULL REFERENCES circuits (circuit_id),
    name        TEXT    NOT NULL,
    race_date   DATE    NOT NULL,
    race_time   TEXT,
    url         TEXT,
    fp1_date    DATE,
    fp1_time    TEXT,
    fp2_date    DATE,
    fp2_time    TEXT,
    fp3_date    DATE,
    fp3_time    TEXT,
    quali_date  DATE,
    quali_time  TEXT,
    sprint_date DATE,
    sprint_time TEXT
);

CREATE TABLE results (
    result_id          INTEGER PRIMARY KEY,
    race_id            INTEGER NOT NULL REFERENCES races (race_id),
    driver_id          INTEGER NOT NULL REFERENCES drivers (driver_id),
    constructor_id     INTEGER NOT NULL REFERENCES constructors (constructor_id),
    number             INTEGER,
    grid               INTEGER,
    position           INTEGER,
    position_text      TEXT    NOT NULL,
    position_order     INTEGER NOT NULL,
    points             DOUBLE PRECISION NOT NULL DEFAULT 0,
    laps               INTEGER NOT NULL DEFAULT 0,
    finish_time        TEXT,
    milliseconds       INTEGER,
    fastest_lap        INTEGER,
    rank               INTEGER,
    fastest_lap_time   TEXT,
    fastest_lap_speed  DOUBLE PRECISION,
    status_id          INTEGER NOT NULL REFERENCES status (status_id)
);

CREATE TABLE qualifying (
    qualify_id     INTEGER PRIMARY KEY,
    race_id        INTEGER NOT NULL REFERENCES races (race_id),
    driver_id      INTEGER NOT NULL REFERENCES drivers (driver_id),
    constructor_id INTEGER NOT NULL REFERENCES constructors (constructor_id),
    number         INTEGER,
    position       INTEGER,
    q1             TEXT,
    q2             TEXT,
    q3             TEXT
);

CREATE TABLE pit_stops (
    race_id      INTEGER NOT NULL REFERENCES races (race_id),
    driver_id    INTEGER NOT NULL REFERENCES drivers (driver_id),
    stop         INTEGER NOT NULL,
    lap          INTEGER NOT NULL,
    stop_time    TEXT,
    duration     TEXT,
    milliseconds INTEGER,
    PRIMARY KEY (race_id, driver_id, stop)
);

CREATE TABLE lap_times (
    race_id      INTEGER NOT NULL REFERENCES races (race_id),
    driver_id    INTEGER NOT NULL REFERENCES drivers (driver_id),
    lap          INTEGER NOT NULL,
    position     INTEGER,
    lap_time     TEXT,
    milliseconds INTEGER NOT NULL,
    PRIMARY KEY (race_id, driver_id, lap)
);

CREATE TABLE driver_standings (
    driver_standings_id INTEGER PRIMARY KEY,
    race_id             INTEGER NOT NULL REFERENCES races (race_id),
    driver_id           INTEGER NOT NULL REFERENCES drivers (driver_id),
    points              DOUBLE PRECISION NOT NULL,
    position            INTEGER,
    position_text       TEXT,
    wins                INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE constructor_standings (
    constructor_standings_id INTEGER PRIMARY KEY,
    race_id                  INTEGER NOT NULL REFERENCES races (race_id),
    constructor_id           INTEGER NOT NULL REFERENCES constructors (constructor_id),
    points                   DOUBLE PRECISION NOT NULL,
    position                 INTEGER,
    position_text            TEXT,
    wins                     INTEGER NOT NULL DEFAULT 0
);

-- Load raw CSV files via psql client-side \copy.
-- Run from the 04-Window-Functions directory after unzipping into data/raw/.
-- F1 Kaggle CSVs use '\N' to represent NULL values.
\copy circuits (circuit_id, circuit_ref, name, location, country, lat, lng, alt, url) FROM 'data/raw/circuits.csv' WITH (FORMAT csv, HEADER true, NULL '\N');
\copy constructors (constructor_id, constructor_ref, name, nationality, url) FROM 'data/raw/constructors.csv' WITH (FORMAT csv, HEADER true, NULL '\N');
\copy drivers (driver_id, driver_ref, number, code, forename, surname, dob, nationality, url) FROM 'data/raw/drivers.csv' WITH (FORMAT csv, HEADER true, NULL '\N');
\copy seasons (year, url) FROM 'data/raw/seasons.csv' WITH (FORMAT csv, HEADER true, NULL '\N');
\copy status (status_id, status) FROM 'data/raw/status.csv' WITH (FORMAT csv, HEADER true, NULL '\N');
\copy races (race_id, year, round, circuit_id, name, race_date, race_time, url, fp1_date, fp1_time, fp2_date, fp2_time, fp3_date, fp3_time, quali_date, quali_time, sprint_date, sprint_time) FROM 'data/raw/races.csv' WITH (FORMAT csv, HEADER true, NULL '\N');
\copy results (result_id, race_id, driver_id, constructor_id, number, grid, position, position_text, position_order, points, laps, finish_time, milliseconds, fastest_lap, rank, fastest_lap_time, fastest_lap_speed, status_id) FROM 'data/raw/results.csv' WITH (FORMAT csv, HEADER true, NULL '\N');
\copy qualifying (qualify_id, race_id, driver_id, constructor_id, number, position, q1, q2, q3) FROM 'data/raw/qualifying.csv' WITH (FORMAT csv, HEADER true, NULL '\N');
\copy pit_stops (race_id, driver_id, stop, lap, stop_time, duration, milliseconds) FROM 'data/raw/pit_stops.csv' WITH (FORMAT csv, HEADER true, NULL '\N');
\copy lap_times (race_id, driver_id, lap, position, lap_time, milliseconds) FROM 'data/raw/lap_times.csv' WITH (FORMAT csv, HEADER true, NULL '\N');
\copy driver_standings (driver_standings_id, race_id, driver_id, points, position, position_text, wins) FROM 'data/raw/driver_standings.csv' WITH (FORMAT csv, HEADER true, NULL '\N');
\copy constructor_standings (constructor_standings_id, race_id, constructor_id, points, position, position_text, wins) FROM 'data/raw/constructor_standings.csv' WITH (FORMAT csv, HEADER true, NULL '\N');
