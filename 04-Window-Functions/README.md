# 04-Window-Functions

## Project Overview

**Formula 1 Season Momentum & Telemetry** — a self-contained PostgreSQL project showcasing window functions (`ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`, `LAG`, `LEAD`, `FIRST_VALUE`, `LAST_VALUE`, running totals, and rolling frames) on 75 years of Formula 1 World Championship data.

## Dataset

- **Source:** [Formula 1 World Championship (1950–2024)](https://www.kaggle.com/datasets/rohanrao/formula-1-world-championship-1950-2020) (`rohanrao/formula-1-world-championship-1950-2020`)
- **Scale:** 14 CSV tables (12 core analytical tables loaded), ~580K+ lap times (~6.6 MB compressed)
- **Download via Kaggle CLI:**

```bash
mkdir -p data/raw
kaggle datasets download -d rohanrao/formula-1-world-championship-1950-2020 -p data/raw --unzip
```

## Files

| File | Description |
| :--- | :--- |
| `schema.sql` | PostgreSQL DDL for 12 F1 championship tables with PKs, FKs, and `\copy` loaders (handling `\N` NULL markers). |
| `queries.sql` | Numbered PostgreSQL queries: EDA, ranking functions, running totals & moving frames, `LAG`/`LEAD` deltas, `FIRST_VALUE`/`LAST_VALUE`, `NTILE`, gaps-and-islands streaks, and audit checks. |

## How to Run

```bash
createdb mastering_sql_04
psql -d mastering_sql_04 -f schema.sql
psql -d mastering_sql_04 -f queries.sql
```

## Topics Covered

- `ROW_NUMBER()`, `RANK()`, `DENSE_RANK()`, `PERCENT_RANK()`, `NTILE()`
- Running totals and rolling averages (`ROWS BETWEEN ... AND ...`)
- `LAG()` and `LEAD()` (lap-over-lap pace, race-over-race momentum)
- `FIRST_VALUE()` / `LAST_VALUE()` with explicit frame bounds
- Named `WINDOW` clauses (`WINDOW w AS (...)`)
- Gaps-and-islands win/podium streak detection
