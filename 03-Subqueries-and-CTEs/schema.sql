-- ============================================================================
-- Module 03: Subqueries and CTEs
-- Dataset:   Airports, Airlines, Planes & Routes [Update 2024]
--            (ahmadrafiee/airports-airlines-planes-and-routes-update-2024)
-- File:      schema.sql
-- Engine:    PostgreSQL 14+
-- ============================================================================

DROP TABLE IF EXISTS routes;
DROP TABLE IF EXISTS airplanes;
DROP TABLE IF EXISTS airlines;
DROP TABLE IF EXISTS airports;

CREATE TABLE airports (
    airport_id  INTEGER         PRIMARY KEY,
    airport_name TEXT           NOT NULL,
    city        TEXT,
    country     TEXT            NOT NULL,
    iata        TEXT,
    icao        TEXT,
    latitude    NUMERIC(10, 6),
    longitude   NUMERIC(10, 6),
    altitude_ft INTEGER,
    timezone    TEXT,
    dst         TEXT,
    tz_database TEXT,
    airport_type TEXT,
    data_source TEXT
);

CREATE TABLE airlines (
    airline_id   INTEGER PRIMARY KEY,
    airline_name TEXT    NOT NULL,
    alias        TEXT,
    iata         TEXT,
    icao         TEXT,
    callsign     TEXT,
    country      TEXT,
    active       TEXT
);

CREATE TABLE airplanes (
    airplane_name TEXT PRIMARY KEY,
    iata_code     TEXT,
    icao_code     TEXT
);

CREATE TABLE routes (
    route_id                SERIAL  PRIMARY KEY,
    airline_code            TEXT,
    airline_id              INTEGER,
    source_airport_code     TEXT    NOT NULL,
    source_airport_id       INTEGER,
    destination_airport_code TEXT   NOT NULL,
    destination_airport_id  INTEGER,
    codeshare               TEXT,
    stops                   INTEGER NOT NULL DEFAULT 0,
    equipment               TEXT
);

-- Load raw CSV files via psql client-side \copy.
-- Run from the 03-Subqueries-and-CTEs directory after unzipping into data/raw/.
-- Note: OpenFlights-derived CSVs commonly encode missing values as '\N'.
\copy airports (airport_id, airport_name, city, country, iata, icao, latitude, longitude, altitude_ft, timezone, dst, tz_database, airport_type, data_source) FROM 'data/raw/airports.csv' WITH (FORMAT csv, HEADER true, NULL '\N');
\copy airlines (airline_id, airline_name, alias, iata, icao, callsign, country, active) FROM 'data/raw/airlines.csv' WITH (FORMAT csv, HEADER true, NULL '\N');
\copy airplanes (airplane_name, iata_code, icao_code) FROM 'data/raw/airplanes.csv' WITH (FORMAT csv, HEADER true, NULL '\N');
\copy routes (airline_code, airline_id, source_airport_code, source_airport_id, destination_airport_code, destination_airport_id, codeshare, stops, equipment) FROM 'data/raw/routes.csv' WITH (FORMAT csv, HEADER true, NULL '\N');
