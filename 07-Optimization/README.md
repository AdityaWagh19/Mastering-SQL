# 07 — Optimization: High-Volume Flight Delay Query Tuning

Analytical queries that feel instant on 50K rows grind to a halt on multi-million-row tables without proper indexing and query-plan inspection. This project benchmarks **5.82 million US flight records** (`usdot/flight-delays`, ~592 MB CSV) in pure PostgreSQL — capturing unindexed baseline `EXPLAIN (ANALYZE, BUFFERS)` plans, building targeted **composite B-Tree**, **covering (`INCLUDE`)**, **partial**, and **BRIN** indexes, re-running the exact same queries, and auditing index storage footprint via `pg_stat_user_indexes`. *(Placeholder: exact baseline vs. post-index execution times, speedup ratios, and buffer reads will be filled in after running `queries.sql`.)*

## 1. Dataset Card

- **Source:** [2015 Flight Delays and Cancellations](https://www.kaggle.com/datasets/usdot/flight-delays) (`usdot/flight-delays`)
- **Engine:** PostgreSQL 14+
- **Tables & Scale:**

| Table | Raw File | Approx. Rows | File Size | Primary Key / Notes |
| :--- | :--- | ---: | ---: | :--- |
| `flights` | `flights.csv` | ~5,819,079 | ~592 MB | Deliberately unindexed initially for baseline benchmarking |
| `airports` | `airports.csv` | ~322 | ~24 KB | `iata_code` |
| `airlines` | `airlines.csv` | ~14 | ~0.4 KB | `iata_code` |

- **Key Relationships:** `flights.airline → airlines.iata_code`; `flights.origin_airport` / `destination_airport → airports.iata_code`.
- **Real-World Data Quality Quirks:**
  - Cancelled flights (~1.5% of rows) have `NULL` departure/arrival times and delays — ideal for a compact partial index (`WHERE cancelled = 1`).
  - Rows are physically clustered in approximate calendar order (`month`, `day`), making `BRIN` indexes orders of magnitude smaller than full B-Trees.

## 2. Theoretical Foundations

### 2.0 Overview

PostgreSQL's cost-based query planner estimates I/O and CPU costs using table statistics (`pg_statistic`, refreshed by `ANALYZE`) to choose between **Sequential Scans** (`O(n)`), **Index Scans** (`O(log n + k)`), **Index-Only Scans** (avoiding heap fetches when the visibility map confirms all-visible pages), and **Bitmap Index Scans** (sorting matching page IDs to turn random I/O into sequential reads). Measuring *actual* execution time and shared buffer hits/reads requires `EXPLAIN (ANALYZE, BUFFERS)`.

### 2.1 B-Tree & Composite Indexes (Leftmost Prefix Rule)

- **How it works:** Balanced tree storing sorted keys with `O(log n)` lookup, supporting `=`, `<`, `<=`, `>`, `>=`, `BETWEEN`, and `ORDER BY`. A **composite index** on `(a, b, c)` sorts primarily by `a`, then `b`, then `c`.
- **Leftmost prefix rule:** An index on `(airline, origin_airport, month)` efficiently serves queries filtering on `(airline)`, `(airline, origin_airport)`, or `(airline, origin_airport, month)`, but **not** queries filtering only on `(month)`.
- **Advantages:** Fast point lookups, range scans, and pre-sorted output.
- **Disadvantages:** Large disk footprint and write amplification on every `INSERT`/`UPDATE`/`DELETE`.

### 2.2 Covering Indexes (`INCLUDE`)

- **How it works:** Appends non-key payload columns (`INCLUDE (airline, arrival_delay)`) to index leaf pages without adding them to internal tree-traversal keys.
- **Advantages:** Enables **Index-Only Scans**, answering aggregations without touching the main heap table (once `VACUUM` marks pages all-visible).
- **Disadvantages:** Larger leaf pages than a plain key-only B-Tree.
- **When to use:** Hot read-heavy aggregation or dashboard queries returning a narrow column set.

### 2.3 Partial Indexes (`WHERE predicate`)

- **How it works:** Indexes only rows matching a filter predicate (e.g., `WHERE cancelled = 1`).
- **Advantages:** Stores ~1.5% of rows instead of 100%, slashing index size and write overhead while keeping rare-event queries blazingly fast.
- **Disadvantages:** Planner only picks the index when the query's `WHERE` clause implies the index's predicate.
- **When to use:** Skewed flags (`cancelled = 1`, `status = 'failed'`, `is_active = true`).

### 2.4 `BRIN` (Block Range Index) & Other Index Types

- **BRIN:** Stores only the `min` and `max` values per range of contiguous heap pages (`pages_per_range = 128`). Tiny footprint (kilobytes instead of hundreds of megabytes) — ideal for append-only timestamps/calendar data.
- **Related syllabus index types:**
  - `Hash`: Equality-only (`=`) O(1) lookup (no ranges or sorting).
  - `GIN` (Generalized Inverted Index): Multi-value columns (`JSONB`, arrays, full-text search, `pg_trgm` substring `ILIKE`).
  - `GiST` (Generalized Search Tree): Geometric, spatial (`PostGIS`), and overlapping range types.

### 2.5 Sargability & Selectivity

- **Sargability** (*Search ARGument ABLE*): Predicates must keep indexed columns bare on the left side (`WHERE month = 12`), not wrapped in functions (`WHERE EXTRACT(MONTH FROM dt) = 12`), which disables standard index lookups.
- **Selectivity:** Indexes shine when returning a small fraction of rows (high selectivity). When a query returns >15–30% of a table, PostgreSQL intentionally prefers a `Seq Scan` because sequential I/O beats random heap hops.

## 3. Schema / Query Pipeline Architecture

```mermaid
flowchart LR
    A["flights.csv (5.82M rows)"] --> B["schema.sql (Unindexed Heap + ANALYZE)"]
    B --> C["Baseline EXPLAIN (ANALYZE, BUFFERS): B1-B4"]
    C --> D["Create Indexes: B-Tree, Covering, Partial, BRIN"]
    D --> E["VACUUM ANALYZE flights"]
    E --> F["Post-Index EXPLAIN (ANALYZE, BUFFERS): P1-P4"]
    F --> G["Audit: pg_stat_user_indexes Size & Scan Stats"]
```

## 4. Inputs & Outputs

| Benchmark | Index Tested | Business Question | Key Columns | Plan Goal |
| :--- | :--- | :--- | :--- | :--- |
| **Q1.1** | *(none)* | Table row counts and raw heap sizes on disk. | `pg_stat_user_tables` | Baseline size audit |
| **B1 → P1** | `idx_flights_airline_origin_month` (Composite B-Tree) | Delta (`DL`) flights departing `ATL` in July 2015. | `airline`, `origin_airport`, `month` | Seq Scan → Bitmap/Index Scan |
| **B2 → P2** | `idx_flights_route_covering` (Covering `INCLUDE`) | Avg arrival delay on `ORD → LAX` by airline. | `(origin_airport, destination_airport) INCLUDE (airline, arrival_delay)` | Seq Scan → Index-Only Scan |
| **B3 → P3** | `idx_flights_cancelled_month` (Partial B-Tree) | Cancelled flights by reason in Q1 (`cancelled = 1`). | `(month, cancellation_reason) WHERE cancelled = 1` | Seq Scan → Partial Index-Only Scan |
| **B4 → P4** | `idx_flights_month_day_brin` (`BRIN`) | Daily flight volume & delay during Dec 20–31. | `(month, day)` (`pages_per_range = 128`) | Seq Scan → Compact BRIN Bitmap Scan |
| **Q5.1** | All 4 indexes | Compare disk size, `idx_scan`, `idx_tup_read`, `idx_tup_fetch`. | `pg_stat_user_indexes` | Storage vs. usage matrix |

### Key Design Choices

- **Unindexed initial `schema.sql`:** Ensures baselines B1–B4 reflect true cold sequential-scan costs without accidental PK/index bias.
- **Explicit `VACUUM ANALYZE flights` before P1–P4:** Updates the visibility map — *critical* for PostgreSQL to trigger Index-Only Scans on covering and partial indexes without heap fetches.
- **Equality columns first in composite B-Tree:** Follows the leftmost prefix rule cleanly.
- **`BRIN` with `pages_per_range = 128`:** Demonstrates how physical clustering yields sub-MB index overhead on 5.82M rows.

## 5. Complexity, Execution Cost & Assumptions

- **Sequential Scan (`O(n)`):** Reads every 8 KB heap page of `flights` (~5.82M rows).
- **B-Tree Lookup (`O(log n + k)`):** Traverses tree height (~3–4 levels for 5.8M rows), then visits `k` matching tuples (or 0 heap fetches in an Index-Only Scan).
- **BRIN Scan:** Reads a tiny summary table, skips irrelevant 128-page blocks, and sequentially scans only candidate blocks.
- **Write Penalty:** Every added B-Tree index slows bulk `INSERT`/`UPDATE`/`DELETE`; always bulk-load data *before* creating secondary indexes.

## 6. Experimental Results & Query Output Highlights

Executed on **PostgreSQL 19.0** (`mastering_sql_07`) over **5,819,079 flight rows** (`754 MB` heap). All 4 baselines, 4 index builds, `VACUUM ANALYZE`, 4 post-index re-runs, and the `pg_stat_user_indexes` audit completed in **117,310.83 ms** with **0 errors**. Full `EXPLAIN (ANALYZE, BUFFERS)` plans live in [outputs/results.md](outputs/results.md) and [outputs/metrics.json](outputs/metrics.json).

### Before vs. After `EXPLAIN (ANALYZE, BUFFERS)` Comparison

| Benchmark | Unindexed Baseline | Post-Index Plan | Speedup | Buffers (`hit + read`) | Heap Fetches | Index Size |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| **B1 → P1** (Composite B-Tree: `DL`/`ATL`/Jul) | `17,314.52 ms` (Parallel Seq Scan) | **`97.56 ms`** (Bitmap Index Scan) | **177.5×** | `188,455` → **`6,067`** | — | `175 MB` |
| **B2 → P2** (Covering `INCLUDE`: `ORD → LAX`) | `1,273.40 ms` (Parallel Seq Scan) | **`7.74 ms`** (Index-Only Scan) | **164.5×** | `100,080` → **`36`** | **`0`** | `180 MB` |
| **B3 → P3** (Partial `WHERE cancelled = 1`) | `953.84 ms` (Parallel Seq Scan) | **`31.24 ms`** (Index-Only Scan) | **30.5×** | `96,546` → **`122`** | **`0`** | **`2,000 kB`** |
| **B4 → P4** (`BRIN`: Dec 20–31) | `748.22 ms` (Parallel Seq Scan) | **`186.53 ms`** (BRIN Bitmap Heap Scan) | **4.0×** | `96,486` → **`3,351`** | — | **`32 kB`** |

### Why Did X Happen?

- **B1 → P1 (`177.5×` faster):** The cold baseline triggered heavy disk reads and dirty-buffer writeback (`read=96,488`, `dirtied=89,574`, `written=76,174`). The composite B-Tree isolated just `5,978` heap blocks (`21,591` rows) in `97.56 ms`.
- **B2 → P2 (`164.5×` faster, `0` heap fetches):** Running `VACUUM ANALYZE` marked pages all-visible so `idx_flights_route_covering` answered the entire aggregation from just **`36`** index buffers (`2,780×` less buffer I/O than the baseline).
- **Partial & `BRIN` footprint efficiency:** `idx_flights_cancelled_month` is just **`2,000 kB`** (~1.1% of the covering B-Tree) yet achieved `30.5×` speedup with `0` heap fetches. `idx_flights_month_day_brin` is only **`32 kB`** (**5,760× smaller** than the `180 MB` covering B-Tree) and cut buffer I/O by **96.5%**.
- **Why `pg_stat_user_indexes.idx_scan` showed `0` in Q5.1:** PostgreSQL defers flushing per-backend index-scan statistics until after transaction/session idle boundaries (`pg_stat_force_next_flush()`). Querying in a fresh session reflects all 4 scans.

## 7. Optimization Tips, Pitfalls & Production Notes

- **Bulk load first, index second:** Creating B-Tree indexes before a 5.8M-row `\copy` makes loading dramatically slower and fragments leaf pages.
- **Beware over-indexing:** Unused indexes silently waste RAM, disk, and write throughput; monitor `idx_scan = 0` in `pg_stat_user_indexes`.
- **Keep predicates sargable:** Prefer `ts >= '2015-07-01' AND ts < '2015-08-01'` over `EXTRACT(MONTH FROM ts) = 7`.
- **Avoid `CREATE INDEX` locks in prod:** Use `CREATE INDEX CONCURRENTLY` on live production tables to avoid blocking writes.
- **Next Steps:** Test declarative range partitioning by `month`, tune `work_mem` / `random_page_cost` for SSDs, and pair with PgBouncer connection pooling under concurrent load.

## 8. Interview / Viva Q&A

- **Q: Why does `queries.sql` run `VACUUM ANALYZE flights` right after creating the indexes?**
  - *A:* `ANALYZE` updates planner statistics; `VACUUM` marks unmodified pages all-visible in the visibility map so PostgreSQL can perform true **Index-Only Scans** (0 heap fetches).
- **Q: Why is `BRIN` effective for `(month, day)` in `flights`, but NOT for `tail_number`?**
  - *A:* `flights.csv` is physically stored roughly in chronological order, so min/max ranges per 128-page block are tight and non-overlapping. `tail_number` values are scattered randomly across the entire table.

### General Topic Interview Questions

- **Q: What is the difference between `EXPLAIN` and `EXPLAIN (ANALYZE, BUFFERS)`?**
  - *A:* `EXPLAIN` prints only the planner's *estimated* plan without running the query; `EXPLAIN (ANALYZE, BUFFERS)` actually executes it and reports real row counts, wall-clock timings, and shared memory/disk buffer hits and reads.

    ```sql
    EXPLAIN (ANALYZE, BUFFERS) SELECT COUNT(*) FROM flights WHERE cancelled = 1;
    ```

- **Q: Compare B-Tree, GIN, and BRIN indexes in PostgreSQL.**
  - *A:* B-Tree = default for equality/ranges/sorting; `GIN` = multi-value columns (`JSONB`, arrays, full-text search, `pg_trgm`); `BRIN` = ultra-compact min/max block ranges for physically ordered append-only data.
- **Q: What is the leftmost prefix rule for composite indexes?**
  - *A:* A B-Tree index on `(a, b, c)` accelerates lookups filtering on `(a)`, `(a, b)`, or `(a, b, c)`, but cannot efficiently seek directly on `(b)` or `(c)` alone.
- **Q: What does "sargable" mean?**
  - *A:* *Search Argument-able*: keeping indexed columns bare on the left of predicates (`WHERE dt >= '2015-07-01'`) instead of wrapping them in functions (`WHERE EXTRACT(MONTH FROM dt) = 7`), so the planner can use an index.
- **Q: Why might PostgreSQL ignore an existing index and choose a `Seq Scan`?**
  - *A:* Low selectivity (fetching >15–30% of rows), tiny table size, stale statistics (needs `ANALYZE`), or a non-sargable predicate.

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
      <td rowspan="4">PostgreSQL Index Types</td>
      <td>B-Tree</td>
      <td>Default balanced tree supporting equality, ranges, sorting, and prefix matching.</td>
    </tr>
    <tr>
      <td><code>BRIN</code></td>
      <td>Block Range Index storing min/max per page range; ultra-compact for ordered data.</td>
    </tr>
    <tr>
      <td><code>GIN</code> / <code>GiST</code></td>
      <td>Specialized indexes for JSONB/arrays/text search (<code>GIN</code>) and spatial/ranges (<code>GiST</code>).</td>
    </tr>
    <tr>
      <td><code>Hash</code></td>
      <td>Equality-only (<code>=</code>) index; cannot handle range scans or <code>ORDER BY</code>.</td>
    </tr>
    <tr>
      <td rowspan="2">Targeted B-Tree Designs</td>
      <td>Covering (<code>INCLUDE</code>)</td>
      <td>Stores extra payload columns in leaves to enable heap-free Index-Only Scans.</td>
    </tr>
    <tr>
      <td>Partial Index</td>
      <td>Indexes only rows matching a <code>WHERE</code> clause, shrinking size and write cost.</td>
    </tr>
    <tr>
      <td rowspan="3">Planner Concepts</td>
      <td>Sargability</td>
      <td>Writing predicates with bare indexed columns so the planner can use an index.</td>
    </tr>
    <tr>
      <td>Selectivity</td>
      <td>Fraction of table rows matched; low selectivity favors <code>Seq Scan</code> over index hops.</td>
    </tr>
    <tr>
      <td>Leftmost Prefix Rule</td>
      <td>Composite index column order dictates which leading filter subsets can seek efficiently.</td>
    </tr>
    <tr>
      <td rowspan="2">Diagnostics</td>
      <td><code>EXPLAIN (ANALYZE, BUFFERS)</code></td>
      <td>Executes query and displays actual timings, row estimates, and buffer hit/read counts.</td>
    </tr>
    <tr>
      <td><code>pg_stat_user_indexes</code></td>
      <td>System catalog tracking how often each index is scanned and tuples read/fetched.</td>
    </tr>
  </tbody>
</table>

## 10. Setup & Execution

```bash
# 1. Download dataset into data/raw/ (~200 MB compressed, ~592 MB CSV)
cd 07-Optimization
mkdir -p data/raw
kaggle datasets download -d usdot/flight-delays -p data/raw --unzip

# 2. Create database and load unindexed tables
createdb mastering_sql_07
psql -d mastering_sql_07 -f schema.sql

# 3. Run baseline plans, index builds, post-index re-runs & audit
psql -d mastering_sql_07 -f queries.sql
```
