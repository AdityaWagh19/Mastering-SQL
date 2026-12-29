# 07-Optimization

## Project Overview

**High-Volume Flight Delay Query Tuning** — a self-contained PostgreSQL benchmarking project measuring unindexed baseline plans vs. targeted indexing strategies (`B-Tree`, composite, partial, covering `INCLUDE`, and `BRIN`) using `EXPLAIN (ANALYZE, BUFFERS)` on **5.82 million** US flight records.

## Dataset

- **Source:** [2015 Flight Delays and Cancellations](https://www.kaggle.com/datasets/usdot/flight-delays) (`usdot/flight-delays`)
- **Scale:** `flights.csv` (~5.82M rows, ~592 MB uncompressed), `airlines.csv`, `airports.csv`
- **Download via Kaggle CLI:**

```bash
mkdir -p data/raw
kaggle datasets download -d usdot/flight-delays -p data/raw --unzip
```

## Files

| File | Description |
| :--- | :--- |
| `schema.sql` | Unindexed PostgreSQL DDL for `airlines`, `airports`, and `flights` (5.82M rows) plus `\copy` loaders and `ANALYZE`. |
| `queries.sql` | Structured benchmark suite: profiling, unindexed baseline `EXPLAIN (ANALYZE, BUFFERS)` plans, targeted index creation (`B-Tree`, composite, partial, covering `INCLUDE`, `BRIN`), identical post-index `EXPLAIN (ANALYZE, BUFFERS)` re-runs, and index footprint/usage audit (`pg_stat_user_indexes`). |

## How to Run

```bash
createdb mastering_sql_07
psql -d mastering_sql_07 -f schema.sql
psql -d mastering_sql_07 -f queries.sql
```

## Topics Covered

- Reading PostgreSQL query plans (`EXPLAIN (ANALYZE, BUFFERS)`)
- Single-column `B-Tree` vs. composite index column ordering
- Partial indexes (`WHERE cancelled = 1`, `WHERE departure_delay >= 60`)
- Covering indexes (`INCLUDE (...)`) for Index-Only Scans
- `BRIN` indexes on naturally ordered calendar columns
- Auditing index size (`pg_relation_size`) and scan statistics (`pg_stat_user_indexes`)
