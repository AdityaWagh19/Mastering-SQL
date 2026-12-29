# 04 — Window Functions: Formula 1 Season Momentum & Telemetry

Championship telemetry and sports analytics require comparing every driver's result against rivals, prior races, and rolling stints *without collapsing individual rows* into grouped summaries. This project analyzes **Formula 1 World Championship (1950–2024)** (**12 loaded tables, ~580K+ lap times**) in pure PostgreSQL using `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`, `PERCENT_RANK`, running totals, 5-lap rolling averages, `LAG`/`LEAD`, `FIRST_VALUE`/`LAST_VALUE`, and gaps-and-islands win streaks. *(Placeholder: exact streak leaders, deltas, and timings will be filled in after running `queries.sql`.)*

## 1. Dataset Card

- **Source:** [Formula 1 World Championship (1950–2024)](https://www.kaggle.com/datasets/rohanrao/formula-1-world-championship-1950-2020) (`rohanrao/formula-1-world-championship-1950-2020`)
- **Engine:** PostgreSQL 14+
- **Loaded Tables & Scale (12 of 14 CSVs):**

| Table | Raw File | Approx. Rows | Primary Key |
| :--- | :--- | ---: | :--- |
| `lap_times` | `lap_times.csv` | ~589,081 | `(race_id, driver_id, lap)` |
| `driver_standings` | `driver_standings.csv` | ~34,863 | `driver_standings_id` |
| `results` | `results.csv` | ~26,759 | `result_id` |
| `constructor_standings` | `constructor_standings.csv` | ~13,391 | `constructor_standings_id` |
| `pit_stops` | `pit_stops.csv` | ~11,371 | `(race_id, driver_id, stop)` |
| `qualifying` | `qualifying.csv` | ~10,494 | `qualify_id` |
| `races` | `races.csv` | ~1,125 | `race_id` |
| `drivers` | `drivers.csv` | ~861 | `driver_id` |
| `constructors` | `constructors.csv` | ~212 | `constructor_id` |
| `status` | `status.csv` | ~139 | `status_id` |
| `circuits` | `circuits.csv` | ~77 | `circuit_id` |
| `seasons` | `seasons.csv` | ~75 | `year` |

- **Key Relationships:** `seasons (1) → (N) races`; `circuits (1) → (N) races`; `races (1) → (N) results`, `qualifying`, `pit_stops`, `lap_times`, `driver_standings`, `constructor_standings`; `drivers`/`constructors`/`status` link into `results`.
- **Real-World Data Quality Quirks:**
  - Missing values are encoded as literal `\N` (`NULL '\N'` used in `\copy`).
  - Historical 1950s races sometimes lack `grid` values (`0` = pit-lane start) or `milliseconds` for lapped/DNF cars.
  - `lap_times` and `pit_stops` begin in the modern telemetry era (1996 / 2011), not 1950.

## 2. Theoretical Foundations

### 2.0 Overview

Window functions (`func() OVER (PARTITION BY ... ORDER BY ... frame)`) perform calculations across a set of rows related to the current row **while retaining every input row**. Logically, window functions execute *after* `WHERE`, `GROUP BY`, and `HAVING`, and *before* `ORDER BY` and `LIMIT` — meaning you cannot filter a window output directly inside `WHERE` (wrap it in a CTE instead).

### 2.1 Ranking Functions (`ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`, `PERCENT_RANK`)

- **How it works:**
  - `ROW_NUMBER()`: Strictly unique sequential integers (`1, 2, 3, 4`).
  - `RANK()`: Assigns identical rank to ties and **leaves gaps** (`1, 1, 3, 4`).
  - `DENSE_RANK()`: Assigns identical rank to ties with **no gaps** (`1, 1, 2, 3`).
  - `NTILE(k)`: Splits ordered rows into `k` roughly equal buckets (quartiles, deciles).
  - `PERCENT_RANK()`: Relative rank `(rank - 1) / (total_rows - 1)` in `[0, 1]`.
- **When to use:** Top-N per group (`ROW_NUMBER`), sports podiums (`RANK`), tie-safe tiers (`DENSE_RANK`), percentile segmentation (`NTILE`/`PERCENT_RANK`).

### 2.2 Window Frames (`ROWS` vs. `RANGE` vs. `GROUPS`)

- **How it works:** Defines the exact sliding slice inside a partition relative to the current row:
  - `ROWS`: Physical row offsets (e.g., `ROWS BETWEEN 4 PRECEDING AND CURRENT ROW` for exact 5-lap rolling average).
  - `RANGE`: Logical value offsets (PostgreSQL's **default** when `ORDER BY` is present: `RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`, which groups peer ties together!).
  - `GROUPS`: Counts distinct peer groups (PostgreSQL 11+).
- **Pitfall:** `LAST_VALUE()` with default frame stops at the *current row*, returning the current row itself instead of the partition's last row! Always specify `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING`.

### 2.3 Offset Functions (`LAG`, `LEAD`)

- **How it works:** Accesses a column value from `n` rows before (`LAG(col, 1, default)`) or after (`LEAD(col, 1, default)`) the current row inside the same partition.
- **Advantages:** Computes race-over-race deltas and lap-over-lap position changes cleanly without self-joins.
- **When to use:** Time-series differences, churn/return tracking, and momentum metrics.

### 2.4 Value Functions (`FIRST_VALUE`, `LAST_VALUE`) & Named `WINDOW` Clauses

- **How it works:** Returns the first or last value in the active frame. Named `WINDOW w AS (...)` clauses prevent duplicating identical partition/order specs across multiple expressions in one `SELECT`.

### 2.5 Gaps-and-Islands Pattern

- **How it works:** Assigns a global sequence number `g` (all races) and a per-entity sequence number `r` (races won by driver `d`). For consecutive wins, `g - r` stays **constant**, forming a unique island ID to `GROUP BY`.

## 3. Schema / Query Pipeline Architecture

```mermaid
erDiagram
    seasons ||--o{ races : contains
    circuits ||--o{ races : hosts
    races ||--o{ results : records
    races ||--o{ lap_times : measures
    races ||--o{ pit_stops : logs
    drivers ||--o{ results : drives
    drivers ||--o{ lap_times : laps
    constructors ||--o{ results : fields
    status ||--o{ results : classifies
```

## 4. Inputs & Outputs

| Query | SQL Technique(s) | Business Question | Key Tables | Expected Output Shape |
| :--- | :--- | :--- | :--- | :--- |
| **Q1.1** | Scalar subqueries | What is the season span and row count of core F1 tables? | `seasons`, `races`, `drivers`, `constructors`, `results`, `lap_times` | 1 summary row |
| **Q2.1** | `ROW_NUMBER`, `RANK`, `DENSE_RANK`, named `WINDOW` | Top 3 drivers per season since 2010 showing tie behavior. | `results`, `races`, `drivers` | ~45 season-podium rows |
| **Q2.2** | `NTILE(4)`, `PERCENT_RANK` | Career points quartiles and percentile tiers (≥50 starts). | `results`, `drivers` | Top 30 drivers |
| **Q3.1** | `SUM() OVER` running total | Race-by-race cumulative points for top 3 constructors in 2021. | `results`, `races`, `constructors` | ~66 race-constructor rows |
| **Q3.2** | `AVG() OVER` (`ROWS BETWEEN 4 PRECEDING AND CURRENT ROW`) | 5-lap rolling average lap time in 2023 Monaco GP. | `lap_times`, `races`, `drivers` | First 100 ordered lap rows |
| **Q4.1** | `LAG`, `LEAD` with default | Lewis Hamilton's 2020 race-over-race points and deltas. | `results`, `races`, `drivers` | ~17 race rows |
| **Q4.2** | `LAG` partitioned by `(race_id, driver_id)` | Largest single-lap position gains in any 2023 race. | `lap_times`, `races`, `drivers` | Top 20 overtakes |
| **Q5.1** | `FIRST_VALUE`, `LAST_VALUE` + full frame | Gap to winner and last classified finisher in 2023 British GP. | `results`, `races`, `drivers` | ~15–20 classified finishers |
| **Q6.1** | Gaps-and-islands (`global_seq - ROW_NUMBER`) | Longest consecutive F1 race win streaks (≥5 wins). | `races`, `results`, `drivers` | Historic streak leaders |
| **Q7.1** | `FILTER` + duplicate-winner check | Audit pit-lane grids, DNFs, and races with multiple winners. | `results` | 1 audit row, 3 flags |

### Key Design Choices

- **Explicit `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` in Q3.1:** Guarantees deterministic running totals even if ties occur in `ORDER BY`.
- **Full frame in Q5.1 (`UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING`):** Prevents PostgreSQL's default `LAST_VALUE` trap.
- **Filtering ranked outputs inside an outer `SELECT` over a CTE (Q2.1):** Required because window functions run after `WHERE`.
- **Named `WINDOW w AS (...)`:** Eliminates repetition across `ROW_NUMBER`, `RANK`, and `DENSE_RANK`.

## 5. Complexity, Execution Cost & Assumptions

- **Sort Cost (`O(n log n)`):** Every distinct `PARTITION BY / ORDER BY` ordering requires sorting the input stream. When multiple window expressions share the same `WINDOW w AS (...)`, PostgreSQL reuses a single sort!
- **`lap_times` Scale (~589K rows):** Filtering `WHERE ra.year = 2023` before windowing dramatically shrinks the sort input vs. windowing the entire 589K-row table.
- **Assumptions & Pitfalls:**
  - Historical F1 points systems changed repeatedly (e.g., 8 → 9 → 10 → 25 pts for a win); cross-era career points are not normalized.
  - Gaps-and-islands streaks in Q6.1 require globally unique race ordering (`race_date, race_id`).

## 6. Experimental Results & Query Output Highlights

Executed on **PostgreSQL 19.0** (`mastering_sql_04`) — schema load & `\copy` of **12 F1 tables (589,081 lap times)** completed in **18,979.69 ms**, all 10 analytical queries completed in **958.68 ms** with **0 errors**. Full output logs live in [outputs/results.md](outputs/results.md) and [outputs/metrics.json](outputs/metrics.json).

### Key Summary Metrics

- **Dataset span (Q1.1):** `1950–2024` · `1,125` races · `861` drivers · `212` constructors · `26,759` results · `589,081` lap times
- **Longest consecutive win streaks (Q6.1):** **Max Verstappen (`10`, May–Sep 2023)**, **Sebastian Vettel (`9`, Aug–Nov 2013)**, **Max Verstappen (`9`, Sep 2023–Mar 2024)**, followed by Ascari/Schumacher/Rosberg (`7` each)
- **2021 Constructor title battle (Q3.1):** Mercedes finished Round 22 at `604.5` cumulative race points vs. Red Bull `578.5` and Ferrari `322.5` (deadlocked `472.5–472.5` after Round 18 Mexico City GP!)
- **2023 British GP gap-to-winner (Q5.1):** Verstappen won (`5,116,938 ms`); Norris `+3.798 s`, Hamilton `+6.783 s`, last classified driver Nyck de Vries `+33.128 s`
- **Audit checks (Q7.1):** `1,638` pit-lane/missing-grid starts · `10,953` DNF/unclassified rows · `3` historical races with multiple `position = 1` entries (shared drives in the 1950s)

### Why Did X Happen?

- **Sub-second analytics over 589K lap rows (`958.68 ms` total):** Filtering `WHERE ra.year = 2023` before `AVG() OVER` / `LAG() OVER` kept sort inputs small enough to execute entirely in memory.
- **2021 Round 18 deadlock:** Using `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` produced exact cumulative race-by-race sums without grouping across tied points.
- **3 races with multiple winners:** In early-1950s F1 rules, drivers could share a car mid-race and both receive classified `position = 1` entries.

## 7. Optimization Tips, Pitfalls & Production Notes

- **Share `WINDOW` definitions:** Consolidating identical `OVER` specs lets PostgreSQL reuse one sort pass instead of re-sorting per column.
- **Prefer `ROWS` over `RANGE` for running totals:** `RANGE` groups ties together, producing identical cumulative values across tied rows — often surprising in financial ledgers.
- **Filter early with CTEs/WHERE:** Push selective date/season predicates *before* the window operator so fewer rows hit `work_mem`.
- **Next Steps:** Add a composite index on `lap_times (race_id, driver_id, lap)` (already PK) and `races (year, name)` for instant single-GP telemetry slicing.

## 8. Interview / Viva Q&A

- **Q: Why does Q5.1 include `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING`?**
  - *A:* Without it, PostgreSQL's default frame ends at `CURRENT ROW`, so `LAST_VALUE()` would return each driver's own row instead of the last classified finisher.
- **Q: How does Q6.1 detect consecutive win streaks without self-joins?**
  - *A:* Subtracting a driver's win sequence number from the global chronological race number produces a constant key for every consecutive winning streak.

### General Topic Interview Questions

- **Q: Compare `ROW_NUMBER()`, `RANK()`, and `DENSE_RANK()` on values `[100, 90, 90, 80]`.**
  - *A:* `ROW_NUMBER()` → `1, 2, 3, 4`; `RANK()` → `1, 2, 2, 4` (gap); `DENSE_RANK()` → `1, 2, 2, 3` (no gap).
- **Q: Can you write `WHERE ROW_NUMBER() OVER (...) = 1` directly?**
  - *A:* No — window functions run after `WHERE`. Wrap the query in a CTE or subquery and filter in the outer `WHERE`.

    ```sql
    WITH r AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY year ORDER BY points DESC) AS rn FROM season_pts)
    SELECT year, driver_name FROM r WHERE rn = 1;
    ```

- **Q: How do you find the Nth highest salary (or value) with ties handled cleanly?**
  - *A:* Use `DENSE_RANK() OVER (ORDER BY salary DESC)` and filter `WHERE rnk = N` (with `DISTINCT` if multiple rows tie).
- **Q: What is the difference between `ROWS` and `RANGE` in a window frame?**
  - *A:* `ROWS` counts exact physical row offsets; `RANGE` (PostgreSQL default with `ORDER BY`) groups peer rows sharing the same sort value together.
- **Q: How do `LAG()` and `LEAD()` simplify time-series queries?**
  - *A:* They pull previous/next row values inside a partition in a single sort pass, avoiding expensive self-joins for period-over-period deltas.

    ```sql
    SELECT round, points - LAG(points, 1, 0) OVER (ORDER BY round) AS delta FROM hamilton_2020;
    ```

## 9. Key Terms & Concepts

<table>
  <thead>
    <tr>
      <th>Concept</th>
      <th>Variant / Subtype</th>
      <th>Description</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td rowspan="3">Ranking Functions</td>
      <td><code>ROW_NUMBER()</code></td>
      <td>Unique sequential integer per row; breaks ties arbitrarily unless tie-breaker columns are listed.</td>
    </tr>
    <tr>
      <td><code>RANK()</code></td>
      <td>Equal ranks for ties with gaps after tied positions (e.g., 1, 2, 2, 4).</td>
    </tr>
    <tr>
      <td><code>DENSE_RANK()</code></td>
      <td>Equal ranks for ties without gaps (e.g., 1, 2, 2, 3).</td>
    </tr>
    <tr>
      <td rowspan="2">Distribution Functions</td>
      <td><code>NTILE(k)</code></td>
      <td>Divides ordered partition rows into <code>k</code> roughly equal buckets.</td>
    </tr>
    <tr>
      <td><code>PERCENT_RANK()</code></td>
      <td>Computes relative standing from 0.0 to 1.0 within a partition.</td>
    </tr>
    <tr>
      <td rowspan="3">Window Frames</td>
      <td><code>ROWS</code></td>
      <td>Physical row-offset bounds relative to the current row.</td>
    </tr>
    <tr>
      <td><code>RANGE</code></td>
      <td>Logical value-offset bounds; PostgreSQL default with <code>ORDER BY</code> (groups ties).</td>
    </tr>
    <tr>
      <td><code>GROUPS</code></td>
      <td>Counts distinct peer groups relative to the current row (PG 11+).</td>
    </tr>
    <tr>
      <td rowspan="2">Offset &amp; Value Functions</td>
      <td><code>LAG()</code> / <code>LEAD()</code></td>
      <td>Reads a column value from a prior or subsequent row inside the same partition.</td>
    </tr>
    <tr>
      <td><code>FIRST_VALUE()</code> / <code>LAST_VALUE()</code></td>
      <td>Returns the boundary value of the active window frame.</td>
    </tr>
  </tbody>
</table>

## 10. Setup & Execution

```bash
# 1. Download dataset into data/raw/
cd 04-Window-Functions
mkdir -p data/raw
kaggle datasets download -d rohanrao/formula-1-world-championship-1950-2020 -p data/raw --unzip

# 2. Create database and load 12 tables
createdb mastering_sql_04
psql -d mastering_sql_04 -f schema.sql

# 3. Run all window-function queries
psql -d mastering_sql_04 -f queries.sql
```
