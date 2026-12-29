# 07-Optimization - Execution Results

- Engine: PostgreSQL 19.0
- Database: `mastering_sql_07`
- Loaded Rows (`flights`): 5819079
- Queries + Index Builds + VACUUM Total Wall Time: 117310.83 ms

```text
 table_name | estimated_rows | table_size_heap | indexes_size | total_size 
------------+----------------+-----------------+--------------+------------
 flights    |        5820719 | 754 MB          | 0 bytes      | 754 MB
 airports   |            322 | 72 kB           | 16 kB        | 88 kB
 airlines   |             14 | 16 kB           | 16 kB        | 32 kB
(3 rows)

                                                              QUERY PLAN                                                              
--------------------------------------------------------------------------------------------------------------------------------------
 Gather  (cost=1000.00..140356.74 rows=4420 width=22) (actual time=8215.214..17311.078 rows=21591.00 loops=1)
   Workers Planned: 2
   Workers Launched: 2
   Buffers: shared hit=91967 read=96488 dirtied=89574 written=76174
   ->  Parallel Seq Scan on flights  (cost=0.00..138914.74 rows=1842 width=22) (actual time=8136.158..17217.301 rows=7197.00 loops=3)
         Filter: ((airline = 'DL'::bpchar) AND (origin_airport = 'ATL'::text) AND (month = 7))
         Rows Removed by Filter: 1932496
         Buffers: shared hit=91967 read=96488 dirtied=89574 written=76174
 Planning:
   Buffers: shared hit=49
 Planning Time: 2.203 ms
 Execution Time: 17314.516 ms
(12 rows)

                                                                       QUERY PLAN                                                                        
---------------------------------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=134100.35..134100.38 rows=14 width=43) (actual time=1255.832..1272.740 rows=5.00 loops=1)
   Sort Key: (round(avg(arrival_delay), 2)) DESC
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=8560 read=91520 dirtied=3517 written=10611
   ->  Finalize GroupAggregate  (cost=134056.90..134100.08 rows=14 width=43) (actual time=1255.034..1272.712 rows=5.00 loops=1)
         Group Key: airline
         Buffers: shared hit=8557 read=91520 dirtied=3517 written=10611
         ->  Gather Merge  (cost=134056.90..134099.61 rows=34 width=43) (actual time=1254.587..1272.300 rows=15.00 loops=1)
               Workers Planned: 2
               Workers Launched: 2
               Buffers: shared hit=8557 read=91520 dirtied=3517 written=10611
               ->  Partial GroupAggregate  (cost=133056.88..133095.67 rows=14 width=43) (actual time=1157.929..1158.635 rows=5.00 loops=3)
                     Group Key: airline
                     Buffers: shared hit=8557 read=91520 dirtied=3517 written=10611
                     ->  Sort  (cost=133056.88..133066.54 rows=3865 width=7) (actual time=1157.426..1157.696 rows=2647.00 loops=3)
                           Sort Key: airline
                           Sort Method: quicksort  Memory: 173kB
                           Buffers: shared hit=8557 read=91520 dirtied=3517 written=10611
                           Worker 0:  Sort Method: quicksort  Memory: 153kB
                           Worker 1:  Sort Method: quicksort  Memory: 150kB
                           ->  Parallel Seq Scan on flights  (cost=0.00..132826.59 rows=3865 width=7) (actual time=2.327..1151.301 rows=2647.00 loops=3)
                                 Filter: ((origin_airport = 'ORD'::text) AND (destination_airport = 'LAX'::text))
                                 Rows Removed by Filter: 1937046
                                 Buffers: shared hit=8484 read=91519 dirtied=3517 written=10609
 Planning:
   Buffers: shared hit=24 read=14
 Planning Time: 6.352 ms
 Execution Time: 1273.400 ms
(28 rows)

                                                                       QUERY PLAN                                                                        
---------------------------------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=140522.85..140522.86 rows=3 width=10) (actual time=942.242..953.480 rows=4.00 loops=1)
   Sort Key: (count(*)) DESC
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=16032 read=80514 written=43
   ->  Finalize GroupAggregate  (cost=140456.52..140522.83 rows=3 width=10) (actual time=941.459..953.468 rows=4.00 loops=1)
         Group Key: cancellation_reason
         Buffers: shared hit=16032 read=80514 written=43
         ->  Gather Merge  (cost=140456.52..140522.76 rows=7 width=10) (actual time=938.226..953.447 rows=12.00 loops=1)
               Workers Planned: 2
               Workers Launched: 2
               Buffers: shared hit=16032 read=80514 written=43
               ->  Partial GroupAggregate  (cost=139456.49..139521.93 rows=3 width=10) (actual time=842.901..847.151 rows=4.00 loops=3)
                     Group Key: cancellation_reason
                     Buffers: shared hit=16032 read=80514 written=43
                     ->  Sort  (cost=139456.49..139478.30 rows=8721 width=2) (actual time=841.602..843.367 rows=14500.33 loops=3)
                           Sort Key: cancellation_reason
                           Sort Method: quicksort  Memory: 915kB
                           Buffers: shared hit=16032 read=80514 written=43
                           Worker 0:  Sort Method: quicksort  Memory: 450kB
                           Worker 1:  Sort Method: quicksort  Memory: 512kB
                           ->  Parallel Seq Scan on flights  (cost=0.00..138885.69 rows=8721 width=2) (actual time=1.567..834.037 rows=14500.33 loops=3)
                                 Filter: ((month >= 1) AND (month <= 3) AND (cancelled = 1))
                                 Rows Removed by Filter: 1925193
                                 Buffers: shared hit=15958 read=80514 written=43
 Planning:
   Buffers: shared hit=3 read=5 dirtied=2
 Planning Time: 2.160 ms
 Execution Time: 953.840 ms
(28 rows)

                                                                      QUERY PLAN                                                                      
------------------------------------------------------------------------------------------------------------------------------------------------------
 Finalize GroupAggregate  (cost=140456.55..140466.19 rows=31 width=44) (actual time=727.831..747.689 rows=12.00 loops=1)
   Group Key: day
   Buffers: shared hit=15946 read=80540 written=19
   ->  Gather Merge  (cost=140456.55..140465.17 rows=74 width=44) (actual time=727.808..747.636 rows=36.00 loops=1)
         Workers Planned: 2
         Workers Launched: 2
         Buffers: shared hit=15946 read=80540 written=19
         ->  Sort  (cost=139456.53..139456.61 rows=31 width=44) (actual time=643.083..643.087 rows=12.00 loops=3)
               Sort Key: day
               Sort Method: quicksort  Memory: 25kB
               Buffers: shared hit=15946 read=80540 written=19
               Worker 0:  Sort Method: quicksort  Memory: 25kB
               Worker 1:  Sort Method: quicksort  Memory: 25kB
               ->  Partial HashAggregate  (cost=139455.45..139455.76 rows=31 width=44) (actual time=643.003..643.014 rows=12.00 loops=3)
                     Group Key: day
                     Batches: 1  Memory Usage: 32kB
                     Buffers: shared hit=15932 read=80540 written=19
                     Worker 0:  Batches: 1  Memory Usage: 32kB
                     Worker 1:  Batches: 1  Memory Usage: 32kB
                     ->  Parallel Seq Scan on flights  (cost=0.00..138885.69 rows=75968 width=8) (actual time=580.376..606.263 rows=61523.33 loops=3)
                           Filter: ((day >= 20) AND (day <= 31) AND (month = 12))
                           Rows Removed by Filter: 1878170
                           Buffers: shared hit=15932 read=80540 written=19
 Planning:
   Buffers: shared hit=9 read=3
 Planning Time: 1.618 ms
 Execution Time: 748.215 ms
(27 rows)

CREATE INDEX
CREATE INDEX
CREATE INDEX
CREATE INDEX
VACUUM
                                                                     QUERY PLAN                                                                      
-----------------------------------------------------------------------------------------------------------------------------------------------------
 Bitmap Heap Scan on flights  (cost=137.65..15864.35 rows=4801 width=22) (actual time=11.732..93.490 rows=21591.00 loops=1)
   Recheck Cond: ((airline = 'DL'::bpchar) AND (origin_airport = 'ATL'::text) AND (month = 7))
   Heap Blocks: exact=5978
   Buffers: shared hit=1149 read=4918
   ->  Bitmap Index Scan on idx_flights_airline_origin_month  (cost=0.00..136.44 rows=4801 width=0) (actual time=9.275..9.275 rows=21591.00 loops=1)
         Index Cond: ((airline = 'DL'::bpchar) AND (origin_airport = 'ATL'::text) AND (month = 7))
         Index Searches: 1
         Buffers: shared hit=3 read=86
 Planning:
   Buffers: shared hit=78
 Planning Time: 7.999 ms
 Execution Time: 97.559 ms
(12 rows)

                                                                           QUERY PLAN                                                                           
----------------------------------------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=430.35..430.38 rows=14 width=43) (actual time=7.286..7.288 rows=5.00 loops=1)
   Sort Key: (round(avg(arrival_delay), 2)) DESC
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=3 read=33
   ->  HashAggregate  (cost=429.87..430.08 rows=14 width=43) (actual time=7.251..7.260 rows=5.00 loops=1)
         Group Key: airline
         Batches: 1  Memory Usage: 32kB
         Buffers: shared hit=3 read=33
         ->  Index Only Scan using idx_flights_route_covering on flights  (cost=0.43..358.54 rows=9511 width=7) (actual time=0.488..3.411 rows=7941.00 loops=1)
               Index Cond: ((origin_airport = 'ORD'::text) AND (destination_airport = 'LAX'::text))
               Heap Fetches: 0
               Index Searches: 1
               Buffers: shared hit=3 read=33
 Planning:
   Buffers: shared hit=3
 Planning Time: 0.221 ms
 Execution Time: 7.742 ms
(17 rows)

                                                                             QUERY PLAN                                                                             
--------------------------------------------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=791.10..791.10 rows=3 width=10) (actual time=31.202..31.204 rows=4.00 loops=1)
   Sort Key: (count(*)) DESC
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=1 read=121
   ->  HashAggregate  (cost=791.04..791.07 rows=3 width=10) (actual time=31.188..31.191 rows=4.00 loops=1)
         Group Key: cancellation_reason
         Batches: 1  Memory Usage: 32kB
         Buffers: shared hit=1 read=121
         ->  Index Only Scan using idx_flights_cancelled_month on flights  (cost=0.42..683.37 rows=21535 width=2) (actual time=0.057..13.684 rows=43501.00 loops=1)
               Index Cond: ((month >= 1) AND (month <= 3))
               Heap Fetches: 0
               Index Searches: 1
               Buffers: shared hit=1 read=121
 Planning:
   Buffers: shared hit=23
 Planning Time: 0.177 ms
 Execution Time: 31.235 ms
(17 rows)

                                                                               QUERY PLAN                                                                               
------------------------------------------------------------------------------------------------------------------------------------------------------------------------
 Finalize GroupAggregate  (cost=127227.47..127237.11 rows=31 width=44) (actual time=173.385..186.427 rows=12.00 loops=1)
   Group Key: day
   Buffers: shared hit=3227 read=124
   ->  Gather Merge  (cost=127227.47..127236.09 rows=74 width=44) (actual time=173.362..186.356 rows=26.00 loops=1)
         Workers Planned: 2
         Workers Launched: 2
         Buffers: shared hit=3227 read=124
         ->  Sort  (cost=126227.45..126227.53 rows=31 width=44) (actual time=87.984..87.988 rows=8.67 loops=3)
               Sort Key: day
               Sort Method: quicksort  Memory: 25kB
               Buffers: shared hit=3227 read=124
               Worker 0:  Sort Method: quicksort  Memory: 25kB
               Worker 1:  Sort Method: quicksort  Memory: 25kB
               ->  Partial HashAggregate  (cost=126226.37..126226.68 rows=31 width=44) (actual time=87.933..87.942 rows=8.67 loops=3)
                     Group Key: day
                     Batches: 1  Memory Usage: 32kB
                     Buffers: shared hit=3213 read=124
                     Worker 0:  Batches: 1  Memory Usage: 32kB
                     Worker 1:  Batches: 1  Memory Usage: 32kB
                     ->  Parallel Bitmap Heap Scan on flights  (cost=62.17..125658.90 rows=75663 width=8) (actual time=2.531..38.301 rows=61523.33 loops=3)
                           Recheck Cond: ((month = 12) AND (day >= 20) AND (day <= 31))
                           Rows Removed by Index Recheck: 3415
                           Heap Blocks: lossy=2299
                           Buffers: shared hit=3213 read=124
                           Worker 0:  Heap Blocks: lossy=597
                           Worker 1:  Heap Blocks: lossy=392
                           ->  Bitmap Index Scan on idx_flights_month_day_brin  (cost=0.00..16.77 rows=185211 width=0) (actual time=0.505..0.505 rows=32880.00 loops=1)
                                 Index Cond: ((month = 12) AND (day >= 20) AND (day <= 31))
                                 Index Searches: 1
                                 Buffers: shared hit=9
 Planning:
   Buffers: shared hit=4
 Planning Time: 0.300 ms
 Execution Time: 186.532 ms
(34 rows)

            index_name            | index_size | times_scanned | tuples_read | tuples_fetched 
----------------------------------+------------+---------------+-------------+----------------
 idx_flights_route_covering       | 180 MB     |             0 |           0 |              0
 idx_flights_airline_origin_month | 175 MB     |             0 |           0 |              0
 idx_flights_cancelled_month      | 2000 kB    |             0 |           0 |              0
 idx_flights_month_day_brin       | 32 kB      |             0 |           0 |              0
(4 rows)

```
