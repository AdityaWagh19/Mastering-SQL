# 06-Database-Design

## Project Overview

**Movie Studio 3NF Schema & Constraints Lab** — a self-contained PostgreSQL project demonstrating progressive database normalization (**UNF → 1NF → 2NF → 3NF/BCNF**) by transforming denormalized JSON-in-cell TMDB 5000 movie metadata into a clean, constrained relational schema with integrity tests.

## Dataset

- **Source:** [TMDB 5000 Movie Dataset](https://www.kaggle.com/datasets/tmdb/tmdb-movie-metadata) (`tmdb/tmdb-movie-metadata`)
- **Files:** `tmdb_5000_movies.csv` (~4,803 rows, ~5.7 MB) and `tmdb_5000_credits.csv` (~4,803 rows, ~40.0 MB)
- **Download via Kaggle CLI:**

```bash
mkdir -p data/raw
kaggle datasets download -d tmdb/tmdb-movie-metadata -p data/raw --unzip
```

## Files

| File | Description |
| :--- | :--- |
| `schema.sql` | Progressive DDL evolution: unnormalized staging (`raw_movies`, `raw_credits`) → 1NF exploded tables → 2NF entity separation → full 3NF/BCNF production schema (`movies`, `people`, `genres`, `keywords`, `companies`, `countries`, `languages`, and junction tables) with `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`, and `CHECK` constraints, plus `\copy` loaders. |
| `queries.sql` | ETL population from JSONB columns into 3NF tables, rolled-back constraint integrity tests (`BEGIN; ... ROLLBACK;`), relational queries proving zero data loss, and normalization audit checks. |

## How to Run

```bash
createdb mastering_sql_06
psql -d mastering_sql_06 -f schema.sql
psql -d mastering_sql_06 -f queries.sql
```

## Topics Covered

- Progressive normalization: Unnormalized Form (UNF) → 1NF → 2NF → 3NF / BCNF
- Unpacking nested JSON arrays via PostgreSQL `jsonb_array_elements()`
- Surrogate vs. natural keys and composite primary keys on junction tables
- Declarative constraints: `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`, `CHECK`
- Safe integrity testing with `BEGIN; ... ROLLBACK;`
