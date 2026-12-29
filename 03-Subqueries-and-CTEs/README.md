# 03-Subqueries-and-CTEs

## Project Overview

**Global Flight Route Graph & Hub Analytics** — a self-contained PostgreSQL project demonstrating nested subqueries, correlated subqueries, `EXISTS` / `NOT EXISTS`, multi-step CTE pipelines, and **recursive CTEs** over a real directed graph of global airline routes.

## Dataset

- **Source:** [Airports, Airlines, Planes & Routes (Update 2024)](https://www.kaggle.com/datasets/ahmadrafiee/airports-airlines-planes-and-routes-update-2024) (`ahmadrafiee/airports-airlines-planes-and-routes-update-2024`)
- **Scale:** 4 CSV files (`airports.csv`, `airlines.csv`, `airplanes.csv`, `routes.csv`) — ~67K+ routes, ~7K+ airports (~3.6 MB uncompressed)
- **Download via Kaggle CLI:**

```bash
mkdir -p data/raw
kaggle datasets download -d ahmadrafiee/airports-airlines-planes-and-routes-update-2024 -p data/raw --unzip
```

## Files

| File | Description |
| :--- | :--- |
| `schema.sql` | PostgreSQL DDL for `airports`, `airlines`, `airplanes`, and `routes` with staging cleanup notes and `\copy` loaders. |
| `queries.sql` | Numbered PostgreSQL queries: profiling, scalar/IN/nested subqueries, correlated subqueries, `EXISTS`/`NOT EXISTS`, chained CTEs, recursive CTE graph traversal (with cycle prevention), and audit checks. |

## How to Run

```bash
createdb mastering_sql_03
psql -d mastering_sql_03 -f schema.sql
psql -d mastering_sql_03 -f queries.sql
```

## Topics Covered

- Scalar, table, and `IN` / `NOT IN` nested subqueries
- Correlated subqueries (per-country / per-airline dynamic comparisons)
- `EXISTS` / `NOT EXISTS` semi-joins and anti-joins
- Multi-stage Common Table Expressions (`WITH`)
- `WITH RECURSIVE` graph reachability, multi-leg pathfinding, and cycle guards
- `EXPLAIN (ANALYZE, BUFFERS)` comparing correlated subqueries vs CTE/JOIN rewrites
