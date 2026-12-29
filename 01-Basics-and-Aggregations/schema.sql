-- ============================================================================
-- Module 01: Basics and Aggregations
-- Dataset:   New York City Airbnb Open Data (dgomonov/new-york-city-airbnb-open-data)
-- File:      schema.sql
-- Engine:    PostgreSQL 14+
-- ============================================================================

DROP TABLE IF EXISTS nyc_listings;

CREATE TABLE nyc_listings (
    listing_id                      BIGINT          PRIMARY KEY,
    listing_name                    TEXT,
    host_id                         BIGINT          NOT NULL,
    host_name                       TEXT,
    neighbourhood_group             TEXT            NOT NULL,
    neighbourhood                   TEXT            NOT NULL,
    latitude                        NUMERIC(9, 6)   NOT NULL,
    longitude                       NUMERIC(9, 6)   NOT NULL,
    room_type                       TEXT            NOT NULL,
    price                           INTEGER         NOT NULL CHECK (price >= 0),
    minimum_nights                  INTEGER         NOT NULL CHECK (minimum_nights >= 1),
    number_of_reviews               INTEGER         NOT NULL CHECK (number_of_reviews >= 0),
    last_review                     DATE,
    reviews_per_month               NUMERIC(6, 2),
    calculated_host_listings_count  INTEGER         NOT NULL CHECK (calculated_host_listings_count >= 1),
    availability_365                INTEGER         NOT NULL CHECK (availability_365 BETWEEN 0 AND 365)
);

-- Load raw CSV into PostgreSQL via psql client-side \copy.
-- Run from the 01-Basics-and-Aggregations directory after unzipping into data/raw/.
\copy nyc_listings (listing_id, listing_name, host_id, host_name, neighbourhood_group, neighbourhood, latitude, longitude, room_type, price, minimum_nights, number_of_reviews, last_review, reviews_per_month, calculated_host_listings_count, availability_365) FROM 'data/raw/AB_NYC_2019.csv' WITH (FORMAT csv, HEADER true, NULL '');
