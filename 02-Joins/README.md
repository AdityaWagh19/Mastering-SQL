# 02 — Joins: E-Commerce Fulfillment & Seller Network Analysis

Modern marketplaces split operational state across normalized tables for orders, customers, items, payments, reviews, products, and sellers — meaning almost every business question requires stitching tables together without duplicating revenue or losing unmatched rows. This project analyzes the **Brazilian E-Commerce Public Dataset by Olist** (**9 relational tables, ~100K orders**) in pure PostgreSQL covering `INNER`, `LEFT`, `RIGHT`, `FULL OUTER`, `SELF` joins, and fan-out-safe pre-aggregation. *(Placeholder: exact row counts, reconciliation variances, and timings will be filled in after running `queries.sql`.)*

## 1. Dataset Card

- **Source:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (`olistbr/brazilian-ecommerce`)
- **Engine:** PostgreSQL 14+
- **Tables & Scale:**

| Table | Raw File | Approx. Rows | Primary Key |
| :--- | :--- | ---: | :--- |
| `orders` | `olist_orders_dataset.csv` | ~99,441 | `order_id` |
| `customers` | `olist_customers_dataset.csv` | ~99,441 | `customer_id` |
| `order_items` | `olist_order_items_dataset.csv` | ~112,650 | `(order_id, order_item_id)` |
| `order_payments` | `olist_order_payments_dataset.csv` | ~103,886 | `(order_id, payment_sequential)` |
| `order_reviews` | `olist_order_reviews_dataset.csv` | ~99,224 | `(review_id, order_id)` |
| `products` | `olist_products_dataset.csv` | ~32,951 | `product_id` |
| `sellers` | `olist_sellers_dataset.csv` | ~3,095 | `seller_id` |
| `geolocation` | `olist_geolocation_dataset.csv` | ~1,000,163 | *(none — zip prefix lookup)* |
| `product_category_translation` | `product_category_name_translation.csv` | ~71 | `product_category_name` |

- **Key Relationships:** `customers (1) → (N) orders`; `orders (1) → (N) order_items`, `order_payments`, `order_reviews`; `products (1) → (N) order_items`; `sellers (1) → (N) order_items`; `product_category_translation (1) → (N) products`.
- **Real-World Data Quality Quirks:**
  - `customer_id` is unique *per order*; repeat buyers share the same `customer_unique_id`.
  - Some Portuguese `product_category_name` values are `NULL` or missing from `product_category_translation`.
  - Original Kaggle CSV column names contain a spelling typo (`product_name_lenght`, `product_description_lenght`) preserved in `schema.sql` to match `\copy`.
  - A handful of orders have zero payments or multiple review records.

## 2. Theoretical Foundations

### 2.0 Overview

Relational joins combine rows from two relations based on a join predicate (`ON`), implementing relational algebra operations directly in SQL. Understanding both **join semantics** (which unmatched rows survive) and **join cardinality** (`1:1`, `1:N`, `M:N`) prevents silent bugs such as dropped records or double-counted revenue.

### 2.1 `INNER JOIN`

- **How it works:** Emits only rows where the join predicate evaluates to `TRUE` in both tables.
- **Advantages:** Cleanest and fastest option when every record is guaranteed to match (e.g., enforced foreign keys).
- **Disadvantages:** Silently drops unmatched rows (e.g., unreviewed orders or missing category translations).
- **When to use:** Core transactional pipelines where incomplete entities should be excluded.

### 2.2 `LEFT JOIN` & Anti-Joins

- **How it works:** Preserves every row from the left table and attaches matching rows from the right table; non-matches are padded with `NULL`s. Filtering `WHERE right.key IS NULL` yields an **anti-join** (rows present only on the left).
- **Advantages:** Surfaces missing relationships without dropping master records.
- **Disadvantages:** Accidentally adding a `right.col = 'x'` filter in `WHERE` (instead of `ON`) silently converts a `LEFT JOIN` into an `INNER JOIN`.
- **When to use:** Coverage reports, optional lookups (reviews, translations), and anomaly audits.

### 2.3 `RIGHT JOIN`

- **How it works:** Mirror image of `LEFT JOIN`: preserves every row from the right table and pads unmatched left rows with `NULL`s.
- **Advantages:** Occasionally convenient when joining an already-built fact stream onto a master dimension placed last.
- **Disadvantages:** Harder to read in multi-join chains; most teams rewrite `RIGHT JOIN` as `LEFT JOIN` by swapping table order.
- **When to use:** Dimension coverage checks when explicitly demonstrating right-table preservation.

### 2.4 `FULL OUTER JOIN`

- **How it works:** Preserves all rows from both tables, emitting `NULL`s on whichever side lacks a match.
- **Advantages:** Ideal for two-sided reconciliations (e.g., buyer states vs. seller states).
- **Disadvantages:** Cannot use Nested Loop join algorithms in PostgreSQL — requires Hash Join or Merge Join.
- **When to use:** Cross-system reconciliation, market coverage matrices, and diff audits.

### 2.5 `SELF JOIN`

- **How it works:** Joins a table to itself using distinct aliases (`oi1`, `oi2`). Adding an inequality guard (`oi1.product_id < oi2.product_id`) eliminates mirror duplicates `(A,B)` / `(B,A)` and self-pairs `(A,A)`.
- **Advantages:** Enables market-basket co-purchases, repeat-buyer pairing, and hierarchy traversal without extra tables.
- **Disadvantages:** Quadratic worst-case blowup (`O(k²)` per group) on large baskets or dense keys.
- **When to use:** Pairwise comparisons, sequential order gaps, and parent-child lookups.

### 2.6 Join Fan-Out & Physical Join Algorithms

- **Fan-out trap:** Joining two independent `1:N` child tables (`order_items` and `order_payments`) directly to `orders` produces a Cartesian product per order (`items × payments` rows), inflating `SUM(price)` and `SUM(payment_value)`. Pre-aggregate each `1:N` side in a CTE before joining.
- **Physical algorithms in PostgreSQL:**
  - **Nested Loop Join:** Loops over outer rows and probes inner rows (great when outer is small and inner is indexed).
  - **Hash Join:** Builds an in-memory hash table on the smaller input and probes with the larger (best for large unsorted equijoins).
  - **Merge Join:** Streams both inputs pre-sorted by join key (optimal when inputs are already sorted or huge).
- **Related syllabus concept (`LATERAL` join):** Allows a subquery on the right side of a join to reference columns from preceding tables — useful for per-entity top-N lookups.

## 3. Schema / Query Pipeline Architecture

```mermaid
erDiagram
    customers ||--o{ orders : places
    orders ||--o{ order_items : contains
    orders ||--o{ order_payments : paid_by
    orders ||--o{ order_reviews : reviewed_by
    products ||--o{ order_items : ordered_as
    sellers ||--o{ order_items : fulfills
    product_category_translation ||--o{ products : translates
```

## 4. Inputs & Outputs

| Query | SQL Technique(s) | Business Question | Key Tables | Expected Output Shape |
| :--- | :--- | :--- | :--- | :--- |
| **Q1.1** | `UNION ALL` row-count profile | What are the row counts across all nine loaded tables? | All 9 tables | 9 rows |
| **Q2.1** | 4-table `INNER JOIN`, `GROUP BY` | Which English categories generate the highest delivered GMV? | `orders`, `order_items`, `products`, `product_category_translation` | Top 20 categories |
| **Q2.2** | 4-table `INNER JOIN`, `EXTRACT(EPOCH)` | What are the top 15 customer-state to seller-state corridors and delivery times? | `orders`, `customers`, `order_items`, `sellers` | Top 15 corridors |
| **Q3.1** | `LEFT JOIN`, `FILTER (WHERE ...)` | How many orders lack reviews broken down by order status? | `orders`, `order_reviews` | 1 row per status |
| **Q3.2** | `LEFT JOIN` anti-join (`IS NULL`) | Which orders have no payment record at all? | `orders`, `customers`, `order_payments` | Unpaid order rows |
| **Q3.3** | `LEFT JOIN` anti-join | Which Portuguese product categories lack English translations? | `products`, `product_category_translation` | Untranslated categories |
| **Q4.1** | `RIGHT JOIN`, `HAVING COUNT = 0` | Which sellers in the master table have zero recorded sales? | `order_items`, `sellers` | Inactive sellers |
| **Q4.2** | `RIGHT JOIN`, `GROUP BY` | How many catalog products map to each English translation entry? | `products`, `product_category_translation` | Bottom 20 entries |
| **Q5.1** | `FULL OUTER JOIN`, `COALESCE`, `CASE` | Which Brazilian states have buyers only, sellers only, or both? | `customers`, `sellers` (CTEs) | ~27 state rows |
| **Q6.1** | `SELF JOIN` (`<` inequality) | Which product pairs are most frequently co-purchased in the same order? | `order_items` × 2 | Top 20 product pairs |
| **Q6.2** | 2-table `SELF JOIN` + `INTERVAL` | Which repeat buyers placed a second order within 30 days? | `customers` × 2, `orders` × 2 | Top 25 fastest repeats |
| **Q7.1** | Pre-aggregated CTEs + `LEFT JOIN` | Which orders show a variance between item totals and payment totals? | `orders`, `order_items`, `order_payments` | Top 25 variances |
| **Q8.1** | Audit join + scalar subquery | How many items lack categories and how many orders have multiple reviews? | `order_items`, `products`, `order_reviews` | 1 audit row |

### Key Design Choices

- **Pre-aggregating in Q7.1 instead of raw multi-table join:** Eliminates `1:N × 1:N` row multiplication between `order_items` and `order_payments`.
- **`oi1.product_id < oi2.product_id` in Q6.1:** Ensures each co-purchased pair appears exactly once instead of both `(A,B)` and `(B,A)`.
- **`customer_unique_id` in Q6.2:** Correctly identifies repeat buyers across Olist's per-order `customer_id` surrogate keys.
- **PostgreSQL `EXTRACT(EPOCH FROM ts2 - ts1) / 86400.0`:** Produces fractional day durations cleanly (unlike integer date subtraction in some dialects).

## 5. Complexity, Execution Cost & Assumptions

- **Hash Joins (`O(n + m)`):** Primary strategy for joining ~100K-row `orders` with ~112K-row `order_items` when no secondary indexes exist on foreign keys.
- **Self-Join Pair Generation (`O(sum(k_i²))`):** In Q6.1, orders with `k` items emit `k(k-1)/2` pairs — fast here because most baskets have 1–3 items, but risky on wholesale orders with hundreds of line items.
- **Assumptions & Pitfalls:**
  - `geolocation` is intentionally not joined directly on `zip_code_prefix` because it contains multiple lat/lng rows per prefix (many-to-many fan-out).
  - Delivered duration excludes cancelled/undelivered orders via `WHERE order_delivered_customer_date IS NOT NULL`.

## 6. Experimental Results & Query Output Highlights

Executed on **PostgreSQL 19.0** (`mastering_sql_02`) — schema load & `\copy` of all **9 Olist tables (~1.55M total rows including geolocation)** completed in **42,447.21 ms**, all 13 queries completed in **18,736.53 ms** with **0 errors**. Full output logs live in [outputs/results.md](outputs/results.md) and [outputs/metrics.json](outputs/metrics.json).

### Key Summary Metrics

- **Exact table counts (Q1.1):** `orders` 99,441 · `customers` 99,441 · `order_items` 112,650 · `order_payments` 103,886 · `order_reviews` 99,224 · `products` 32,951 · `sellers` 3,095 · `geolocation` 1,000,163 · `product_category_translation` 71
- **Top delivered GMV category (Q2.1):** `health_beauty` (`R$ 1,233,131.72` item revenue, `8,647` delivered orders) followed by `watches_gifts` (`R$ 1,166,176.98`) and `bed_bath_table` (`R$ 1,023,434.76`)
- **Fastest high-volume corridor (Q2.2):** `SP → SP` (`30,829` orders, `7.93` avg delivery days) vs. `BA → SP` (`19.73` days)
- **Anti-join findings (Q3.1–Q3.3):** `646` delivered orders unreviewed · `1` order with zero payment rows (`bfbd0f9bdef84302105ad712db648a6c`) · `610` products with `NULL` category + `2` untranslated Portuguese categories (`pc_gamer`, `portateis_cozinha_e_preparadores_de_alimentos`)
- **Coverage & audit (Q4.1, Q5.1, Q8.1):** `0` inactive sellers · `4` buyer-only states (`AL`, `TO`, `AP`, `RR`) · `1,603` order items with `NULL` category · `547` orders with multiple reviews

### Why Did X Happen?

- **Top variance orders in Q7.1 are all `unavailable`/`canceled`:** Pre-aggregating `order_items` and `order_payments` separately prevented fan-out distortion and surfaced legitimate cases where payment was captured before stock became unavailable (`expected_total = 0.00`).
- **0.0-day repeat orders in Q6.2:** Several `customer_unique_id` pairs share timestamps 1–2 seconds apart, reflecting split multi-seller checkouts generated as separate orders.
- **4 states with zero sellers (`FULL OUTER JOIN`):** `AL`, `TO`, `AP`, and `RR` generate customer demand without local sellers, highlighting regional fulfillment dependence on `SP`/`PR`/`MG`.

## 7. Optimization Tips, Pitfalls & Production Notes

- **Index foreign keys explicitly:** PostgreSQL does *not* auto-create indexes on `FOREIGN KEY` columns (`orders.customer_id`, `order_items.product_id`, `order_items.seller_id`). Add them in production to speed up joins and `DELETE` checks.
- **Watch `LEFT JOIN` predicate placement:** Putting `r.review_score = 5` in `WHERE` discards `NULL` rows and turns the join into an `INNER JOIN`. Move optional filters into `ON`.
- **Aggregate before joining:** Whenever two tables both have `1:N` cardinality against a shared parent, aggregate each side in a CTE or subquery first.
- **Next Steps:** Deduplicate `geolocation` by zip prefix (`AVG(lat), AVG(lng)`) to enable shipping distance calculations in kilometers.

## 8. Interview / Viva Q&A

- **Q: Why does Q7.1 use two CTEs instead of joining `order_items` and `order_payments` directly?**
  - *A:* An order with 3 items and 2 payment rows would fan out into `3 × 2 = 6` rows, inflating both `SUM(price)` and `SUM(payment_value)`.
- **Q: Why did Q6.2 join on `customer_unique_id` instead of `customer_id`?**
  - *A:* In Olist's schema, `customer_id` is regenerated on every order; `customer_unique_id` is the true person-level identifier.

### General Topic Interview Questions

- **Q: What is the difference between `Nested Loop`, `Hash Join`, and `Merge Join` in PostgreSQL?**
  - *A:* Nested Loop iterates row-by-row (good for small outer + indexed inner); Hash Join hashes the smaller table for `O(n + m)` unsorted equijoins; Merge Join walks pre-sorted inputs in parallel.
- **Q: How do you find rows in table A with no matching row in table B (anti-join)?**
  - *A:* Use a `LEFT JOIN` anti-join (`WHERE b.id IS NULL`) or `NOT EXISTS`:

    ```sql
    SELECT a.order_id FROM orders a LEFT JOIN order_payments b ON b.order_id = a.order_id WHERE b.order_id IS NULL;
    ```

- **Q: Why does putting a right-table filter in `WHERE` break a `LEFT JOIN`?**
  - *A:* Unmatched rows have `NULL` in right-table columns, so `WHERE right.status = 'paid'` filters them out and silently turns the `LEFT JOIN` into an `INNER JOIN`. Move it into the `ON` clause.
- **Q: What is a self-join and how do you avoid mirror duplicates?**
  - *A:* Joining a table to itself with two aliases (e.g., employees & managers, or co-purchased items). Guard unordered pairs with `a.id < b.id`.

    ```sql
    SELECT a.product_id, b.product_id FROM order_items a JOIN order_items b ON a.order_id = b.order_id AND a.product_id < b.product_id;
    ```

- **Q: What causes join fan-out and how do you prevent it?**
  - *A:* Joining two independent `1:N` child tables directly multiplies rows (`m × n` per parent). Pre-aggregate each child table in a CTE or subquery before joining.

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
      <td rowspan="4">Outer &amp; Inner Joins</td>
      <td><code>INNER JOIN</code></td>
      <td>Returns only matching rows from both tables where the <code>ON</code> condition is true.</td>
    </tr>
    <tr>
      <td><code>LEFT JOIN</code></td>
      <td>Preserves all left-table rows; unmatched right-table columns become <code>NULL</code>.</td>
    </tr>
    <tr>
      <td><code>RIGHT JOIN</code></td>
      <td>Preserves all right-table rows; unmatched left-table columns become <code>NULL</code>.</td>
    </tr>
    <tr>
      <td><code>FULL OUTER JOIN</code></td>
      <td>Preserves unmatched rows from both sides for complete reconciliation.</td>
    </tr>
    <tr>
      <td rowspan="2">Special Joins</td>
      <td><code>SELF JOIN</code></td>
      <td>Joins a table to itself using distinct aliases to compare pairs or sequences.</td>
    </tr>
    <tr>
      <td><code>LATERAL JOIN</code></td>
      <td>Permits the right subquery to reference columns from preceding tables in <code>FROM</code>.</td>
    </tr>
    <tr>
      <td rowspan="3">Join Algorithms</td>
      <td>Nested Loop</td>
      <td>Best when the outer input is small and the inner table has an index on the join key.</td>
    </tr>
    <tr>
      <td>Hash Join</td>
      <td>Hashes the smaller input in memory; fast for large unsorted equijoins.</td>
    </tr>
    <tr>
      <td>Merge Join</td>
      <td>Merges two sorted streams; ideal for large ordered inputs or range joins.</td>
    </tr>
    <tr>
      <td rowspan="2">Cardinality Risks</td>
      <td>Join Fan-Out</td>
      <td>Row multiplication caused by joining two independent <code>1:N</code> child tables directly.</td>
    </tr>
    <tr>
      <td>Anti-Join</td>
      <td>Pattern (<code>LEFT JOIN ... WHERE r.key IS NULL</code> or <code>NOT EXISTS</code>) returning unmatched rows.</td>
    </tr>
  </tbody>
</table>

## 10. Setup & Execution

```bash
# 1. Download dataset into data/raw/
cd 02-Joins
mkdir -p data/raw
kaggle datasets download -d olistbr/brazilian-ecommerce -p data/raw --unzip

# 2. Create database and load all 9 CSVs
createdb mastering_sql_02
psql -d mastering_sql_02 -f schema.sql

# 3. Run all join queries
psql -d mastering_sql_02 -f queries.sql
```
