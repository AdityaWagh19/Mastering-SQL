-- ============================================================================
-- Module 07: Optimization
-- Dataset:   2015 Flight Delays and Cancellations (usdot/flight-delays)
-- File:      schema.sql
-- Engine:    PostgreSQL 14+
-- ============================================================================
-- Note: Deliberately omits secondary indexes on `flights` so queries.sql can
-- capture true unindexed baseline EXPLAIN (ANALYZE, BUFFERS) plans first.
-- ============================================================================

DROP TABLE IF EXISTS flights;
DROP TABLE IF EXISTS airports;
DROP TABLE IF EXISTS airlines;

CREATE TABLE airlines (
    iata_code CHAR(2) PRIMARY KEY,
    airline   TEXT    NOT NULL
);

CREATE TABLE airports (
    iata_code CHAR(3)       PRIMARY KEY,
    airport   TEXT          NOT NULL,
    city      TEXT,
    state     CHAR(2),
    country   TEXT,
    latitude  NUMERIC(9, 6),
    longitude NUMERIC(9, 6)
);

CREATE TABLE flights (
    year                SMALLINT    NOT NULL,
    month               SMALLINT    NOT NULL,
    day                 SMALLINT    NOT NULL,
    day_of_week         SMALLINT    NOT NULL,
    airline             CHAR(2)     NOT NULL,
    flight_number       INTEGER     NOT NULL,
    tail_number         TEXT,
    origin_airport      TEXT        NOT NULL,
    destination_airport TEXT        NOT NULL,
    scheduled_departure INTEGER,
    departure_time      INTEGER,
    departure_delay     INTEGER,
    taxi_out            INTEGER,
    wheels_off          INTEGER,
    scheduled_time      INTEGER,
    elapsed_time        INTEGER,
    air_time            INTEGER,
    distance            INTEGER,
    wheels_on           INTEGER,
    taxi_in             INTEGER,
    scheduled_arrival   INTEGER,
    arrival_time        INTEGER,
    arrival_delay       INTEGER,
    diverted            SMALLINT    NOT NULL,
    cancelled           SMALLINT    NOT NULL,
    cancellation_reason CHAR(1),
    air_system_delay    INTEGER,
    security_delay      INTEGER,
    airline_delay       INTEGER,
    late_aircraft_delay INTEGER,
    weather_delay       INTEGER
);

-- Load raw CSV files via psql client-side \copy.
-- Run from the 07-Optimization directory after unzipping into data/raw/.
\copy airlines (iata_code, airline) FROM 'data/raw/airlines.csv' WITH (FORMAT csv, HEADER true, NULL '');
\copy airports (iata_code, airport, city, state, country, latitude, longitude) FROM 'data/raw/airports.csv' WITH (FORMAT csv, HEADER true, NULL '');
\copy flights (year, month, day, day_of_week, airline, flight_number, tail_number, origin_airport, destination_airport, scheduled_departure, departure_time, departure_delay, taxi_out, wheels_off, scheduled_time, elapsed_time, air_time, distance, wheels_on, taxi_in, scheduled_arrival, arrival_time, arrival_delay, diverted, cancelled, cancellation_reason, air_system_delay, security_delay, airline_delay, late_aircraft_delay, weather_delay) FROM 'data/raw/flights.csv' WITH (FORMAT csv, HEADER true, NULL '');

-- Refresh planner statistics after bulk load.
ANALYZE airlines;
ANALYZE airports;
ANALYZE flights;
