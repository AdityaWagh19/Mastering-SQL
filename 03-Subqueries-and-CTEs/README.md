# 03 — Subqueries & CTEs: Global Flight Route Graph & Hub Analytics

Airline route networks form directed graphs where answering multi-leg reachability, hub dominance, and domestic-only carrier questions requires breaking complex logic into composable subqueries and recursive traversals. This project analyzes the **Airports, Airlines, Planes & Routes (2024)** dataset (**4 tables, ~67K+ routes, ~7K+ airports**) in pure PostgreSQL using nested, scalar, and correlated subqueries, `EXISTS`/`NOT EXISTS`, chained CTEs, and `WITH RECURSIVE` graph traversal with cycle guards. *(Placeholder: exact route counts, path counts, and `EXPLAIN` timings will be filled in after running `queries.sql`.)*

## 1. Dataset Card

- **Source:** [Airports, Airlines, Planes & Routes (Update 2024)](https://www.kaggle.com/datasets/ahmadrafiee/airports-airlines-planes-and-routes-update-2024) (`ahmadrafiee/airports-airlines-planes-and-routes-update-2024`)
- **Engine:** PostgreSQL 14+
- **Tables & Scale:**

| Table | Raw File | Approx. Rows | Primary Key |
| :--- | :--- | ---: | :--- |
| `airports` | `airports.csv` | ~7,698 | `airport_id` |
| `airlines` | `airlines.csv` | ~6,162 | `airline_id` |
| `airplanes` | `airplanes.csv` | ~246 | `airplane_name` |
| `routes` | `routes.csv` | ~67,663 | `route_id` (`SERIAL`) |

- **Key Relationships:** Directed graph on `routes`: `source_airport_id → airports.airport_id` and `destination_airport_id → airports.airport_id`; `routes.airline_id → airlines.airline_id`.
- **Real-World Data Quality Quirks:**
  - OpenFlights-derived CSVs encode missing values as literal `\N`, handled via `NULL '\N'` in `\copy`.
  - Some routes reference missing or inactive `airport_id`/`airline_id` values, so foreign keys are intentionally omitted on `routes` during staging to avoid aborting load and allow orphan audits in Q7.2.
  - Self-loop routes (same source and destination) and `NULL` IATA codes occur in small numbers and are filtered out before recursive traversal.

## 2. Theoretical Foundations

### 2.0 Overview

Subqueries and Common Table Expressions (CTEs) decompose complex analytical problems into modular steps. **Uncorrelated subqueries** execute once independently of the outer query; **correlated subqueries** conceptually execute once per outer row (referencing an outer column). **CTEs (`WITH`)** give intermediate result sets readable names and can recurse on themselves (`WITH RECURSIVE`) to traverse trees and directed graphs.

### 2.1 Nested & Scalar Subqueries

- **How it works:** A scalar subquery returns at most 1 row × 1 column (usable in `SELECT` or `WHERE col > (...)`). A derived table in `FROM` acts as an inline view.
- **Advantages:** Self-contained and readable for single threshold comparisons (e.g., global average outbound routes).
- **Disadvantages:** Deeply nested subqueries become difficult to debug and maintain compared to linear CTE pipelines.
- **When to use:** Quick global threshold checks and inline aggregations.

### 2.2 Correlated Subqueries

- **How it works:** References a column from the outer query (e.g., `WHERE ar2.country = ar1.country`), computing a context-specific metric for each candidate row.
- **Advantages:** Expresses per-group relative comparisons naturally without extra joins.
- **Disadvantages:** Naive execution is `O(n × m)` unless PostgreSQL flattens it into a semi-join or hash aggregate.
- **When to use:** Small outer sets or when rewritten/verified with `EXPLAIN (ANALYZE, BUFFERS)`.

### 2.3 `EXISTS` / `NOT EXISTS` vs. `IN` / `NOT IN` with `NULL`s

- **How it works:** `EXISTS` stops scanning as soon as the first matching row is found (semi-join). `NOT EXISTS` returns outer rows with zero matches (anti-join).
- **Advantages:** `NOT EXISTS` is **NULL-safe** and often faster via short-circuiting.
- **Disadvantages:** `NOT IN (SELECT col ...)` returns **zero rows** if the subquery emits *even a single `NULL`*, because `x <> NULL` evaluates to `UNKNOWN` under three-valued logic.
- **When to use:** Always prefer `NOT EXISTS` over `NOT IN` on nullable columns.

### 2.4 Chained CTEs vs. Views, Materialized Views, and Temp Tables

- **PostgreSQL CTE inlining (PG 12+):** Non-recursive CTEs referenced once are automatically **inlined** by the planner so predicates push down into base scans. Use `AS MATERIALIZED` to force an optimization fence, or `AS NOT MATERIALIZED` to encourage inlining.
- **Comparison:** CTE = query-scoped; View = saved virtual SQL definition (re-evaluated each query); Materialized View = stored snapshot refreshed via `REFRESH MATERIALIZED VIEW`; Temp Table = session-scoped physical table that can hold indexes and `ANALYZE` stats.

### 2.5 Recursive CTEs (`WITH RECURSIVE`)

- **How it works:** Consists of an **anchor member** (base case, e.g., 1-leg flights from `LHR`), `UNION ALL`, and a **recursive member** joining the working table to the edge list until no new rows are produced or a depth limit (`rc.legs < 2`) stops expansion.
- **Cycle prevention:** Flight graphs contain cycles (`LHR → JFK → LHR`). Tracking an array `path` and filtering `NOT (de.to_iata = ANY(rc.path))` guarantees termination.
- **Advantages:** Solves arbitrary-depth hierarchies and shortest-hop graph problems natively in SQL.
- **Disadvantages:** Exponential branching factor (`b^d`) on high-degree hub nodes if depth limits or deduplication are omitted.
- **When to use:** Org charts, bills of materials, category trees, and bounded multi-leg routing.

## 3. Schema / Query Pipeline Architecture

```mermaid
erDiagram
    airlines ||--o{ routes : operates
    airports ||--o{ routes : source_airport
    airports ||--o{ routes : destination_airport
    airplanes }o--o{ routes : equipment_text
```

```mermaid
flowchart LR
    A["Anchor: from_iata = 'BOM' (legs = 1)"] --> B["UNION ALL Working Table"]
    B --> C["Join direct_edges on from_iata = prev.to_iata"]
    C --> D{"legs < 3 AND not in route_path?"}
    D -- Yes --> B
    D -- No --> E["Filter to_iata = 'JFK' & Order by legs"]
```

## 4. Inputs & Outputs

| Query | SQL Technique(s) | Business Question | Key Tables | Expected Output Shape |
| :--- | :--- | :--- | :--- | :--- |
| **Q1.1** | Scalar subqueries | What are entity counts and how many routes lack valid numeric airport IDs? | `airports`, `airlines`, `airplanes`, `routes` | 1 summary row, 6 metrics |
| **Q1.2** | `COALESCE`, `GROUP BY` | How do active vs. inactive airlines compare by count and countries? | `airlines` | ~2–3 status rows |
| **Q2.1** | Nested derived table + scalar avg | Which airports operate more outbound routes than the global average? | `airports`, `routes` | Top 25 hubs |
| **Q2.2** | Scalar subquery + `LIKE` | Which airports sit higher than the average European airport? | `airports` | Top 20 high-altitude airports |
| **Q3.1** | Correlated subquery + CTE | Which airports exceed the average outbound route count of their *own country*? | `airports`, `routes` | Top 30 domestic hubs |
| **Q4.1** | `NOT EXISTS` anti-join | Which active airlines have zero recorded routes? | `airlines`, `routes` | Up to 30 inactive routes |
| **Q4.2** | `EXISTS` + `NOT EXISTS` | Which airlines operate *exclusively* domestic routes? | `airlines`, `routes`, `airports` | Up to 30 domestic carriers |
| **Q5.1** | 3-stage CTE pipeline | Rank countries by registered airports, active hubs, and international share. | `routes`, `airports` | Top 20 countries |
| **Q6.1** | `WITH RECURSIVE` + `ARRAY` cycle guard | Which airports are reachable from `LHR` within 2 hops? | `routes`, `airports` | Top 30 destinations |
| **Q6.2** | `WITH RECURSIVE` pathfinding | What are up to 3-leg flight itineraries from `BOM` to `JFK`? | `routes`, `airports` | Top 25 itineraries |
| **Q7.1** | `EXPLAIN (ANALYZE, BUFFERS)` | How does PostgreSQL execute a correlated `NOT EXISTS` anti-join? | `airlines`, `routes` | Query plan output |
| **Q7.2** | `FILTER` + `NOT EXISTS` audit | How many routes are self-loops or orphan airport IDs? | `routes`, `airports` | 1 audit row, 3 flags |

### Key Design Choices

- **`NOT EXISTS` over `NOT IN`:** Prevents the silent empty-set bug when `routes.airline_id` contains `NULL`.
- **Distinct `direct_edges` CTE before recursion:** Deduplicates multi-airline parallel edges between the same airport pair so recursive branching explores *topology*, not redundant carrier copies.
- **`ARRAY` path cycle guard + depth bound (`legs < 2` / `< 3`):** Ensures guaranteed termination and avoids runaway memory growth.
- **`NULL '\N'` in `schema.sql`:** Handles OpenFlights missing-value encoding directly during `\copy`.

## 5. Complexity, Execution Cost & Assumptions

- **Correlated Subqueries:** Naive `O(n²)` if unflattened; PostgreSQL often rewrites `EXISTS` / `NOT EXISTS` into a **Hash Anti Join** (`O(n + m)`).
- **Recursive Graph Traversal:** Worst-case `O(b^d)` where `b` is average hub out-degree and `d` is max legs. Major hubs like `LHR`/`FRA`/`ORD` connect to 100+ airports, so keeping `d ≤ 3` and deduplicating edges is critical.
- **Assumptions & Pitfalls:**
  - Route directionality matters: `(A → B)` does not guarantee `(B → A)`.
  - `stops` column in `routes.csv` reflects direct segment metadata; multi-leg itineraries are synthesized from edge chaining.

## 6. Experimental Results & Query Output Highlights

Executed on **PostgreSQL 19.0** (`mastering_sql_03`) — schema load & `\copy` across 4 tables completed in **1,456.2 ms**, all 12 queries (including recursive multi-leg pathfinding and `EXPLAIN`) completed in **7,536.65 ms** with **0 errors**. Full output logs live in [outputs/results.md](outputs/results.md) and [outputs/metrics.json](outputs/metrics.json).

### Key Summary Metrics

- **Entity counts (Q1.1):** `7,698` airports · `6,162` airlines · `246` airplanes · `67,663` routes (`220` NULL source IDs, `221` NULL destination IDs)
- **Active airlines (Q1.2):** `1,255` active (`Y`), `4,906` inactive (`N`), plus `1` lowercase `'n'` data-quality quirk
- **Top global hubs (Q2.1):** `ATL` (`915` outbound routes), `ORD` (`558`), `PEK` (`535`), `LHR` (`527`), `CDG` (`524`)
- **Highest-altitude airport (Q2.2):** Daocheng Yading (`DCY`, China) at `14,472 ft`
- **Multi-leg `BOM → JFK` (Q6.2):** 22 distinct 2-leg itineraries found (e.g., `BOM -> DXB -> JFK`, `BOM -> LHR -> JFK`, `BOM -> FRA -> JFK`, `BOM -> DEL -> JFK`)
- **Orphan & loop audit (Q7.2):** `1` self-loop route · `483` orphan source IDs · `488` orphan destination IDs

### `EXPLAIN (ANALYZE, BUFFERS)` — `NOT EXISTS` Anti-Join (Q7.1)

```text
Hash Right Anti Join  (actual time=56.513..59.173 rows=5615.00 loops=1)
  Hash Cond: (r.airline_id = al.airline_id)
  Buffers: shared hit=728
  -> Seq Scan on routes r  (actual time=0.049..13.692 rows=67663.00 loops=1)
  -> Hash -> Seq Scan on airlines al  (actual time=0.018..1.920 rows=6162.00 loops=1)
Planning Time: 0.275 ms | Execution Time: 59.948 ms
```

### Why Did X Happen?

- **Correlated `NOT EXISTS` ran in 59.9 ms:** PostgreSQL automatically transformed the correlated `NOT EXISTS` subquery into a single-pass **`Hash Right Anti Join`** (building a 390 KB hash table on `airlines` and probing it once with `routes`), avoiding `O(n × m)` nested loops.
- **Deduplicating `direct_edges`:** Removing duplicate carrier edges before recursion kept the 2-leg `LHR` reachability and 3-leg `BOM → JFK` path searches fast (~7.5 s total for the entire script).
- **Orphan IDs confirmed:** `483`/`488` routes point to airport IDs absent from `airports.csv`, validating the decision to load `routes` without strict FKs before auditing.

## 7. Optimization Tips, Pitfalls & Production Notes

- **Never omit a depth cap in `WITH RECURSIVE` on cyclic graphs:** Always combine cycle tracking (`NOT (node = ANY(path))`) with a hard `legs < k` guard.
- **Beware `NOT IN` with nullable columns:** Even one `NULL` makes `x NOT IN (..., NULL)` evaluate to `UNKNOWN` for every row.
- **Use `MATERIALIZED` intentionally:** In PG 12+, if a heavy CTE is referenced multiple times or must block predicate pushdown, mark it `AS MATERIALIZED`.
- **Next Steps:** Add `CREATE INDEX` on `routes (source_airport_id)` and `routes (destination_airport_id)`, and compute great-circle Haversine distance per leg.

## 8. Interview / Viva Q&A

- **Q: Why does Q6.1 deduplicate `direct_edges` before the recursive CTE?**
  - *A:* Multiple airlines fly the same `A → B` pair. Without `SELECT DISTINCT`, a 2-leg search multiplies redundant paths exponentially.
- **Q: How does Q4.2 express "exclusively domestic" airlines?**
  - *A:* It combines `EXISTS` (must have at least one route — avoids vacuous truth) with `NOT EXISTS` (must have zero routes where `src.country <> dst.country`).

### General Topic Interview Questions

- **Q: Why is `NOT EXISTS` safer than `NOT IN`?**
  - *A:* If the subquery returns any `NULL`, `NOT IN` yields `UNKNOWN` and returns zero rows; `NOT EXISTS` evaluates presence/absence per row and stays accurate.

    ```sql
    SELECT a.airline_id FROM airlines a WHERE NOT EXISTS (SELECT 1 FROM routes r WHERE r.airline_id = a.airline_id);
    ```

- **Q: What are the two required parts of a recursive CTE?**
  - *A:* An anchor (non-recursive base query) and a recursive member joined via `UNION` or `UNION ALL` referencing the CTE itself.
- **Q: How do you prevent infinite loops in a recursive CTE over a cyclic graph?**
  - *A:* Track visited node IDs in an `ARRAY` path and guard recursion with `NOT (next_node = ANY(path))` plus a maximum depth bound (`legs < k`).
- **Q: In PostgreSQL 12+, are CTEs always materialized as optimization fences?**
  - *A:* No — single-use non-recursive CTEs are inlined by default so predicates push down. Use `AS MATERIALIZED` explicitly if you want to compute the CTE once.
- **Q: When should you use a View, Materialized View, or Temp Table instead of a CTE?**
  - *A:* CTE = single query scope; View = reusable virtual SQL definition; Materialized View = stored snapshot requiring `REFRESH`; Temp Table = session-scoped table that can hold indexes and stats.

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
      <td rowspan="3">Subquery Types</td>
      <td>Scalar Subquery</td>
      <td>Returns a single value (1 row, 1 column) usable inside <code>SELECT</code> or <code>WHERE</code>.</td>
    </tr>
    <tr>
      <td>Uncorrelated Subquery</td>
      <td>Independent of outer query; executes once before or alongside outer evaluation.</td>
    </tr>
    <tr>
      <td>Correlated Subquery</td>
      <td>References outer-query columns; logically evaluated per candidate outer row.</td>
    </tr>
    <tr>
      <td rowspan="2">Existence Tests</td>
      <td><code>EXISTS</code> / <code>NOT EXISTS</code></td>
      <td>Short-circuiting semi-join / anti-join checks; completely safe with <code>NULL</code> values.</td>
    </tr>
    <tr>
      <td><code>IN</code> / <code>NOT IN</code></td>
      <td>List membership test; <code>NOT IN</code> returns zero rows if any subquery value is <code>NULL</code>.</td>
    </tr>
    <tr>
      <td rowspan="3">CTE &amp; Persistence Options</td>
      <td><code>WITH</code> (CTE)</td>
      <td>Query-scoped named expression; inlined by default in PostgreSQL 12+ unless materialized.</td>
    </tr>
    <tr>
      <td><code>MATERIALIZED</code> CTE</td>
      <td>Forces PostgreSQL to compute and store the CTE result once as an optimization fence.</td>
    </tr>
    <tr>
      <td>View / Materialized View</td>
      <td>Reusable schema objects; materialized views store snapshots on disk and require refresh.</td>
    </tr>
    <tr>
      <td rowspan="2">Recursive Traversal</td>
      <td>Anchor &amp; Recursive Member</td>
      <td>Base-case seed rows combined via <code>UNION ALL</code> with iterative edge expansion.</td>
    </tr>
    <tr>
      <td>Cycle Prevention</td>
      <td>Tracking visited nodes in an <code>ARRAY</code> and checking <code>NOT (node = ANY(path))</code>.</td>
    </tr>
  </tbody>
</table>

## 10. Setup & Execution

```bash
# 1. Download dataset into data/raw/
cd 03-Subqueries-and-CTEs
mkdir -p data/raw
kaggle datasets download -d ahmadrafiee/airports-airlines-planes-and-routes-update-2024 -p data/raw --unzip

# 2. Create database and load schema + CSVs
createdb mastering_sql_03
psql -d mastering_sql_03 -f schema.sql

# 3. Run all subquery & recursive CTE queries
psql -d mastering_sql_03 -f queries.sql
```
