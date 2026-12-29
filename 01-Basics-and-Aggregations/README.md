# 01-Basics-and-Aggregations

## Project Overview

**NYC Short-Term Rental Market Explorer** — a self-contained PostgreSQL project covering core querying, filtering, grouping, and aggregation patterns on real New York City Airbnb listing data.

## Dataset

- **Source:** [New York City Airbnb Open Data](https://www.kaggle.com/datasets/dgomonov/new-york-city-airbnb-open-data) (`dgomonov/new-york-city-airbnb-open-data`)
- **Primary File:** `AB_NYC_2019.csv` (~48,895 listings, ~7.1 MB)
- **Download via Kaggle CLI:**

```bash
mkdir -p data/raw
kaggle datasets download -d dgomonov/new-york-city-airbnb-open-data -p data/raw --unzip
```

## Files

| File | Description |
| :--- | :--- |
| `schema.sql` | PostgreSQL DDL for `nyc_listings` table and `\copy` loader from `data/raw/AB_NYC_2019.csv`. |
| `queries.sql` | Numbered PostgreSQL queries: EDA/profiling, `SELECT`/`WHERE`, `GROUP BY`, `HAVING`, conditional aggregates, and audit checks. |

## How to Run

```bash
createdb mastering_sql_01
psql -d mastering_sql_01 -f schema.sql
psql -d mastering_sql_01 -f queries.sql
```

## Topics Covered

- `SELECT`, column aliases, `DISTINCT`, `ORDER BY`, `LIMIT` / `OFFSET`
- `WHERE` filtering (`BETWEEN`, `IN`, `ILIKE`, `IS NULL` / `IS NOT NULL`)
- Aggregate functions (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`, `ROUND`, `PERCENTILE_CONT`)
- `GROUP BY` single and multi-column rollups
- `HAVING` post-aggregation filtering
- Conditional aggregation with `FILTER (WHERE ...)`
