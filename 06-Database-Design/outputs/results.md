# 06-Database-Design - Execution Results

- Engine: PostgreSQL 19.0
- Database: `mastering_sql_06`
- Schema Load Time: 5200.46 ms
- Queries Total Wall Time: 26837.49 ms

```text
 raw_movie_rows | distinct_movie_ids | raw_credit_rows | movies_without_genres | movies_without_release_date 
----------------+--------------------+-----------------+-----------------------+-----------------------------
           4803 |               4803 |            4803 |                    28 |                           1
(1 row)

INSERT 0 88
INSERT 0 3
INSERT 0 20
INSERT 0 9813
INSERT 0 5047
INSERT 0 88
INSERT 0 104842
INSERT 0 4803
INSERT 0 12160
INSERT 0 36194
INSERT 0 13677
INSERT 0 6436
INSERT 0 6937
INSERT 0 106257
INSERT 0 129581
BEGIN
INSERT 0 1
 movie_id |        title        | budget_usd | revenue_usd 
----------+---------------------+------------+-------------
  9999999 | Integrity Test Film |    1000000 |     2500000
(1 row)

ROLLBACK
 unf_movie_count | nf3_movie_count | unf_total_budget | nf3_total_budget | unf_total_revenue | nf3_total_revenue 
-----------------+-----------------+------------------+------------------+-------------------+-------------------
            4803 |            4803 |     139503326521 |     139503326521 |      395097847444 |      395097847444
(1 row)

 person_id |   director_name   | movies_directed | total_revenue_usd | avg_vote 
-----------+-------------------+-----------------+-------------------+----------
       488 | Steven Spielberg  |              27 |        9147393164 |     6.97
       108 | Peter Jackson     |               9 |        6498642820 |     7.33
      2710 | James Cameron     |               7 |        5883569439 |     7.33
       865 | Michael Bay       |              12 |        5832524638 |     6.40
       525 | Christopher Nolan |               8 |        4227483234 |     7.80
     10965 | Chris Columbus    |              11 |        3725631503 |     6.59
        24 | Robert Zemeckis   |              13 |        3590622002 |     6.92
         1 | George Lucas      |               5 |        3339113893 |     6.96
       510 | Tim Burton        |              14 |        3337418241 |     6.73
       578 | Ridley Scott      |              16 |        3189557997 |     6.69
      1704 | Gore Verbinski    |               7 |        3177013357 |     6.53
      7623 | Sam Raimi         |              11 |        3132901462 |     6.64
      6046 | Roland Emmerich   |               8 |        2956821040 |     6.01
     10943 | Francis Lawrence  |               5 |        2952457182 |     6.84
      6159 | Ron Howard        |              13 |        2877390547 |     6.64
(15 rows)

```
