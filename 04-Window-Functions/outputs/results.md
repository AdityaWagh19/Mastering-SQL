# 04-Window-Functions - Execution Results

- Engine: PostgreSQL 19.0
- Database: `mastering_sql_04`
- Schema Load Time: 18979.69 ms
- Queries Total Wall Time: 958.68 ms

```text
 first_season | latest_season | total_races | total_drivers | total_constructors | total_results | total_lap_times 
--------------+---------------+-------------+---------------+--------------------+---------------+-----------------
         1950 |          2024 |        1125 |           861 |                212 |         26759 |          589081
(1 row)

 year | row_num | rank_num | dense_rank_num |   driver_name    | total_points | wins 
------+---------+----------+----------------+------------------+--------------+------
 2024 |       1 |        1 |              1 | Max Verstappen   |          399 |    9
 2024 |       2 |        2 |              2 | Lando Norris     |          344 |    4
 2024 |       3 |        3 |              3 | Charles Leclerc  |          327 |    3
 2023 |       1 |        1 |              1 | Max Verstappen   |          530 |   19
 2023 |       2 |        2 |              2 | Sergio Pérez     |          260 |    2
 2023 |       3 |        3 |              3 | Lewis Hamilton   |          217 |    0
 2022 |       1 |        1 |              1 | Max Verstappen   |          433 |   15
 2022 |       2 |        2 |              2 | Charles Leclerc  |          291 |    3
 2022 |       3 |        3 |              3 | Sergio Pérez     |          291 |    2
 2021 |       1 |        1 |              1 | Max Verstappen   |        388.5 |   10
 2021 |       2 |        2 |              2 | Lewis Hamilton   |        385.5 |    8
 2021 |       3 |        3 |              3 | Valtteri Bottas  |          219 |    1
 2020 |       1 |        1 |              1 | Lewis Hamilton   |          347 |   11
 2020 |       2 |        2 |              2 | Valtteri Bottas  |          223 |    2
 2020 |       3 |        3 |              3 | Max Verstappen   |          214 |    2
 2019 |       1 |        1 |              1 | Lewis Hamilton   |          413 |   11
 2019 |       2 |        2 |              2 | Valtteri Bottas  |          326 |    4
 2019 |       3 |        3 |              3 | Max Verstappen   |          278 |    3
 2018 |       1 |        1 |              1 | Lewis Hamilton   |          408 |   11
 2018 |       2 |        2 |              2 | Sebastian Vettel |          320 |    5
 2018 |       3 |        3 |              3 | Kimi Räikkönen   |          251 |    1
 2017 |       1 |        1 |              1 | Lewis Hamilton   |          363 |    9
 2017 |       2 |        2 |              2 | Sebastian Vettel |          317 |    5
 2017 |       3 |        3 |              3 | Valtteri Bottas  |          305 |    3
 2016 |       1 |        1 |              1 | Nico Rosberg     |          385 |    9
 2016 |       2 |        2 |              2 | Lewis Hamilton   |          380 |   10
 2016 |       3 |        3 |              3 | Daniel Ricciardo |          256 |    1
 2015 |       1 |        1 |              1 | Lewis Hamilton   |          381 |   10
 2015 |       2 |        2 |              2 | Nico Rosberg     |          322 |    6
 2015 |       3 |        3 |              3 | Sebastian Vettel |          278 |    3
 2014 |       1 |        1 |              1 | Lewis Hamilton   |          384 |   11
 2014 |       2 |        2 |              2 | Nico Rosberg     |          317 |    5
 2014 |       3 |        3 |              3 | Daniel Ricciardo |          238 |    3
 2013 |       1 |        1 |              1 | Sebastian Vettel |          397 |   13
 2013 |       2 |        2 |              2 | Fernando Alonso  |          242 |    2
 2013 |       3 |        3 |              3 | Mark Webber      |          199 |    0
 2012 |       1 |        1 |              1 | Sebastian Vettel |          281 |    5
 2012 |       2 |        2 |              2 | Fernando Alonso  |          278 |    3
 2012 |       3 |        3 |              3 | Kimi Räikkönen   |          207 |    1
 2011 |       1 |        1 |              1 | Sebastian Vettel |          392 |   11
 2011 |       2 |        2 |              2 | Jenson Button    |          270 |    3
 2011 |       3 |        3 |              3 | Mark Webber      |          258 |    1
 2010 |       1 |        1 |              1 | Sebastian Vettel |          256 |    5
 2010 |       2 |        2 |              2 | Fernando Alonso  |          252 |    5
 2010 |       3 |        3 |              3 | Mark Webber      |          242 |    4
(45 rows)

    driver_name     | starts | wins | career_points | points_quartile | pct_rank 
--------------------+--------+------+---------------+-----------------+----------
 Lewis Hamilton     |    356 |  105 |        4820.5 |               1 |   1.0000
 Sebastian Vettel   |    300 |   53 |          3098 |               1 |   0.9937
 Max Verstappen     |    209 |   63 |        2912.5 |               1 |   0.9874
 Fernando Alonso    |    404 |   32 |          2329 |               1 |   0.9811
 Kimi Räikkönen     |    352 |   21 |          1873 |               1 |   0.9748
 Valtteri Bottas    |    247 |   10 |          1788 |               1 |   0.9686
 Nico Rosberg       |    206 |   23 |        1594.5 |               1 |   0.9623
 Sergio Pérez       |    283 |    6 |          1585 |               1 |   0.9560
 Michael Schumacher |    308 |   91 |          1566 |               1 |   0.9497
 Charles Leclerc    |    149 |    8 |          1363 |               1 |   0.9434
 Daniel Ricciardo   |    257 |    8 |          1320 |               1 |   0.9371
 Jenson Button      |    309 |   15 |          1235 |               1 |   0.9308
 Carlos Sainz       |    208 |    4 |        1203.5 |               1 |   0.9245
 Felipe Massa       |    271 |   11 |          1167 |               1 |   0.9182
 Mark Webber        |    217 |    9 |        1047.5 |               1 |   0.9119
 Lando Norris       |    128 |    4 |           950 |               1 |   0.9057
 Alain Prost        |    202 |   51 |         798.5 |               1 |   0.8994
 George Russell     |    128 |    3 |           664 |               1 |   0.8931
 Rubens Barrichello |    326 |   11 |           658 |               1 |   0.8868
 Ayrton Senna       |    162 |   41 |           614 |               1 |   0.8805
 Nico Hülkenberg    |    230 |    0 |           563 |               1 |   0.8742
 David Coulthard    |    247 |   13 |           535 |               1 |   0.8679
 Nelson Piquet      |    207 |   23 |         485.5 |               1 |   0.8616
 Nigel Mansell      |    192 |   31 |           482 |               1 |   0.8553
 Esteban Ocon       |    156 |    1 |           440 |               1 |   0.8491
 Pierre Gasly       |    154 |    1 |           426 |               1 |   0.8428
 Niki Lauda         |    174 |   25 |         420.5 |               1 |   0.8365
 Mika Häkkinen      |    165 |   20 |           420 |               1 |   0.8302
 Romain Grosjean    |    181 |    0 |           391 |               1 |   0.8239
 Gerhard Berger     |    210 |   10 |           385 |               1 |   0.8176
(30 rows)

 round |        grand_prix         | constructor_name | race_points | cumulative_points 
-------+---------------------------+------------------+-------------+-------------------
     1 | Bahrain Grand Prix        | Mercedes         |          41 |                41
     1 | Bahrain Grand Prix        | Red Bull         |          28 |                28
     1 | Bahrain Grand Prix        | Ferrari          |          12 |                12
     2 | Emilia Romagna Grand Prix | Mercedes         |          19 |                60
     2 | Emilia Romagna Grand Prix | Red Bull         |          25 |                53
     2 | Emilia Romagna Grand Prix | Ferrari          |          22 |                34
     3 | Portuguese Grand Prix     | Mercedes         |          41 |               101
     3 | Portuguese Grand Prix     | Red Bull         |          30 |                83
     3 | Portuguese Grand Prix     | Ferrari          |           8 |                42
     4 | Spanish Grand Prix        | Mercedes         |          40 |               141
     4 | Spanish Grand Prix        | Red Bull         |          29 |               112
     4 | Spanish Grand Prix        | Ferrari          |          18 |                60
     5 | Monaco Grand Prix         | Red Bull         |          37 |               149
     5 | Monaco Grand Prix         | Mercedes         |           7 |               148
     5 | Monaco Grand Prix         | Ferrari          |          18 |                78
     6 | Azerbaijan Grand Prix     | Red Bull         |          25 |               174
     6 | Azerbaijan Grand Prix     | Mercedes         |           0 |               148
     6 | Azerbaijan Grand Prix     | Ferrari          |          16 |                94
     7 | French Grand Prix         | Red Bull         |          41 |               215
     7 | French Grand Prix         | Mercedes         |          30 |               178
     7 | French Grand Prix         | Ferrari          |           0 |                94
     8 | Styrian Grand Prix        | Red Bull         |          37 |               252
     8 | Styrian Grand Prix        | Mercedes         |          34 |               212
     8 | Styrian Grand Prix        | Ferrari          |          14 |               108
     9 | Austrian Grand Prix       | Red Bull         |          34 |               286
     9 | Austrian Grand Prix       | Mercedes         |          30 |               242
     9 | Austrian Grand Prix       | Ferrari          |          14 |               122
    10 | British Grand Prix        | Red Bull         |           0 |               286
    10 | British Grand Prix        | Mercedes         |          40 |               282
    10 | British Grand Prix        | Ferrari          |          26 |               148
    11 | Hungarian Grand Prix      | Mercedes         |          18 |               300
    11 | Hungarian Grand Prix      | Red Bull         |           2 |               288
    11 | Hungarian Grand Prix      | Ferrari          |          15 |               163
    12 | Belgian Grand Prix        | Mercedes         |         7.5 |             307.5
    12 | Belgian Grand Prix        | Red Bull         |        12.5 |             300.5
    12 | Belgian Grand Prix        | Ferrari          |         2.5 |             165.5
    13 | Dutch Grand Prix          | Mercedes         |          34 |             341.5
    13 | Dutch Grand Prix          | Red Bull         |          29 |             329.5
    13 | Dutch Grand Prix          | Ferrari          |          16 |             181.5
    14 | Italian Grand Prix        | Mercedes         |          15 |             356.5
    14 | Italian Grand Prix        | Red Bull         |          10 |             339.5
    14 | Italian Grand Prix        | Ferrari          |          20 |             201.5
    15 | Russian Grand Prix        | Mercedes         |          35 |             391.5
    15 | Russian Grand Prix        | Red Bull         |          20 |             359.5
    15 | Russian Grand Prix        | Ferrari          |          15 |             216.5
    16 | Turkish Grand Prix        | Mercedes         |          36 |             427.5
    16 | Turkish Grand Prix        | Red Bull         |          33 |             392.5
    16 | Turkish Grand Prix        | Ferrari          |          16 |             232.5
    17 | United States Grand Prix  | Mercedes         |          27 |             454.5
    17 | United States Grand Prix  | Red Bull         |          40 |             432.5
    17 | United States Grand Prix  | Ferrari          |          18 |             250.5
    18 | Mexico City Grand Prix    | Red Bull         |          40 |             472.5
    18 | Mexico City Grand Prix    | Mercedes         |          18 |             472.5
    18 | Mexico City Grand Prix    | Ferrari          |          18 |             268.5
    19 | São Paulo Grand Prix      | Mercedes         |          40 |             512.5
    19 | São Paulo Grand Prix      | Red Bull         |          31 |             503.5
    19 | São Paulo Grand Prix      | Ferrari          |          18 |             286.5
    20 | Qatar Grand Prix          | Mercedes         |          25 |             537.5
    20 | Qatar Grand Prix          | Red Bull         |          31 |             534.5
    20 | Qatar Grand Prix          | Ferrari          |          10 |             296.5
    21 | Saudi Arabian Grand Prix  | Mercedes         |          41 |             578.5
    21 | Saudi Arabian Grand Prix  | Red Bull         |          18 |             552.5
    21 | Saudi Arabian Grand Prix  | Ferrari          |          10 |             306.5
    22 | Abu Dhabi Grand Prix      | Mercedes         |          26 |             604.5
    22 | Abu Dhabi Grand Prix      | Red Bull         |          26 |             578.5
    22 | Abu Dhabi Grand Prix      | Ferrari          |          16 |             322.5
(66 rows)

 driver_code | lap | lap_seconds | rolling_5_lap_avg_sec 
-------------+-----+-------------+-----------------------
 ALB         |   1 |      94.616 |                94.616
 ALB         |   2 |      80.977 |                87.797
 ALB         |   3 |      80.703 |                85.432
 ALB         |   4 |      80.276 |                84.143
 ALB         |   5 |      79.967 |                83.308
 ALB         |   6 |      79.165 |                80.218
 ALB         |   7 |      79.055 |                79.833
 ALB         |   8 |      78.796 |                79.452
 ALB         |   9 |      79.293 |                79.255
 ALB         |  10 |      79.338 |                79.129
 ALB         |  11 |      79.278 |                79.152
 ALB         |  12 |      80.310 |                79.403
 ALB         |  13 |      79.885 |                79.621
 ALB         |  14 |      80.259 |                79.814
 ALB         |  15 |      80.892 |                80.125
 ALB         |  16 |      80.443 |                80.358
 ALB         |  17 |      80.624 |                80.421
 ALB         |  18 |      98.414 |                84.126
 ALB         |  19 |      83.193 |                84.713
 ALB         |  20 |      78.470 |                84.229
 ALB         |  21 |      77.131 |                83.566
 ALB         |  22 |      77.105 |                82.863
 ALB         |  23 |      77.064 |                78.593
 ALB         |  24 |      76.672 |                77.288
 ALB         |  25 |      76.793 |                76.953
 ALB         |  26 |      76.962 |                76.919
 ALB         |  27 |      77.360 |                76.970
 ALB         |  28 |      78.528 |                77.263
 ALB         |  29 |      78.952 |                77.719
 ALB         |  30 |      79.457 |                78.252
 ALB         |  31 |      79.152 |                78.690
 ALB         |  32 |      79.589 |                79.136
 ALB         |  33 |      81.559 |                79.742
 ALB         |  34 |      80.731 |                80.098
 ALB         |  35 |      78.619 |                79.930
 ALB         |  36 |      78.804 |                79.860
 ALB         |  37 |      79.143 |                79.771
 ALB         |  38 |      78.633 |                79.186
 ALB         |  39 |      78.774 |                78.795
 ALB         |  40 |      78.476 |                78.766
 ALB         |  41 |      78.825 |                78.770
 ALB         |  42 |      78.930 |                78.728
 ALB         |  43 |      78.486 |                78.698
 ALB         |  44 |      78.767 |                78.697
 ALB         |  45 |      78.829 |                78.767
 ALB         |  46 |      78.900 |                78.782
 ALB         |  47 |      78.528 |                78.702
 ALB         |  48 |      78.882 |                78.781
 ALB         |  49 |      80.597 |                79.147
 ALB         |  50 |      80.166 |                79.415
 ALB         |  51 |      89.941 |                81.623
 ALB         |  52 |     115.852 |                89.088
 ALB         |  53 |      96.281 |                92.567
 ALB         |  54 |      98.297 |                96.107
 ALB         |  55 |     105.721 |               101.218
 ALB         |  56 |     104.909 |               104.212
 ALB         |  57 |     102.200 |               101.482
 ALB         |  58 |     106.101 |               103.446
 ALB         |  59 |     103.133 |               104.413
 ALB         |  60 |     115.401 |               106.349
 ALB         |  61 |     101.209 |               105.609
 ALB         |  62 |      99.897 |               105.148
 ALB         |  63 |      98.649 |               103.658
 ALB         |  64 |      97.428 |               102.517
 ALB         |  65 |      95.420 |                98.521
 ALB         |  66 |      94.016 |                97.082
 ALB         |  67 |      93.223 |                95.747
 ALB         |  68 |      93.322 |                94.682
 ALB         |  69 |      94.087 |                94.014
 ALB         |  70 |      90.630 |                93.056
 ALB         |  71 |      89.729 |                92.198
 ALB         |  72 |      89.217 |                91.397
 ALB         |  73 |      92.141 |                91.161
 ALB         |  74 |      88.241 |                89.992
 ALB         |  75 |      87.197 |                89.305
 ALB         |  76 |      86.764 |                88.712
 ALB         |  77 |      87.816 |                88.432
 ALO         |   1 |      85.527 |                85.527
 ALO         |   2 |      79.646 |                82.587
 ALO         |   3 |      79.113 |                81.429
 ALO         |   4 |      78.776 |                80.766
 ALO         |   5 |      77.939 |                80.200
 ALO         |   6 |      77.952 |                78.685
 ALO         |   7 |      77.505 |                78.257
 ALO         |   8 |      77.391 |                77.913
 ALO         |   9 |      77.783 |                77.714
 ALO         |  10 |      77.324 |                77.591
 ALO         |  11 |      77.249 |                77.450
 ALO         |  12 |      77.588 |                77.467
 ALO         |  13 |      78.443 |                77.677
 ALO         |  14 |      77.508 |                77.622
 ALO         |  15 |      77.444 |                77.646
 ALO         |  16 |      77.170 |                77.631
 ALO         |  17 |      77.699 |                77.653
 ALO         |  18 |      77.528 |                77.470
 ALO         |  19 |      77.258 |                77.420
 ALO         |  20 |      77.130 |                77.357
 ALO         |  21 |      77.664 |                77.456
 ALO         |  22 |      77.947 |                77.505
 ALO         |  23 |      77.272 |                77.454
(100 rows)

 round |         grand_prix          | finish_pos | race_points | prev_race_points | points_delta_from_prev | next_race_points 
-------+-----------------------------+------------+-------------+------------------+------------------------+------------------
     1 | Austrian Grand Prix         |          4 |          12 |                  |                     12 |               25
     2 | Styrian Grand Prix          |          1 |          25 |               12 |                     13 |               26
     3 | Hungarian Grand Prix        |          1 |          26 |               25 |                      1 |               25
     4 | British Grand Prix          |          1 |          25 |               26 |                     -1 |               19
     5 | 70th Anniversary Grand Prix |          2 |          19 |               25 |                     -6 |               25
     6 | Spanish Grand Prix          |          1 |          25 |               19 |                      6 |               25
     7 | Belgian Grand Prix          |          1 |          25 |               25 |                      0 |                7
     8 | Italian Grand Prix          |          7 |           7 |               25 |                    -18 |               26
     9 | Tuscan Grand Prix           |          1 |          26 |                7 |                     19 |               15
    10 | Russian Grand Prix          |          3 |          15 |               26 |                    -11 |               25
    11 | Eifel Grand Prix            |          1 |          25 |               15 |                     10 |               26
    12 | Portuguese Grand Prix       |          1 |          26 |               25 |                      1 |               26
    13 | Emilia Romagna Grand Prix   |          1 |          26 |               26 |                      0 |               25
    14 | Turkish Grand Prix          |          1 |          25 |               26 |                     -1 |               25
    15 | Bahrain Grand Prix          |          1 |          25 |               25 |                      0 |               15
    17 | Abu Dhabi Grand Prix        |          3 |          15 |               25 |                    -10 |                 
(16 rows)

      grand_prix      |   driver_name   | lap | prev_pos | curr_pos | positions_gained 
----------------------+-----------------+-----+----------+----------+------------------
 Dutch Grand Prix     | Pierre Gasly    |   3 |       16 |        4 |               12
 Dutch Grand Prix     | Guanyu Zhou     |   3 |       15 |        3 |               12
 Dutch Grand Prix     | Charles Leclerc |   3 |       17 |        6 |               11
 Dutch Grand Prix     | Sergio Pérez    |   3 |       11 |        1 |               10
 Dutch Grand Prix     | Yuki Tsunoda    |   3 |       18 |       11 |                7
 Dutch Grand Prix     | Liam Lawson     |   4 |       18 |       11 |                7
 Dutch Grand Prix     | Esteban Ocon    |   4 |       17 |       10 |                7
 Singapore Grand Prix | Valtteri Bottas |  21 |       16 |       10 |                6
 Dutch Grand Prix     | Kevin Magnussen |   3 |       19 |       13 |                6
 Dutch Grand Prix     | Lewis Hamilton  |   5 |       19 |       13 |                6
 Austrian Grand Prix  | Valtteri Bottas |  15 |       16 |       10 |                6
 Singapore Grand Prix | Sergio Pérez    |  21 |        9 |        4 |                5
 Austrian Grand Prix  | Kevin Magnussen |  15 |       17 |       12 |                5
 Austrian Grand Prix  | Yuki Tsunoda    |  15 |       14 |        9 |                5
 Canadian Grand Prix  | Kevin Magnussen |  12 |       12 |        7 |                5
 Canadian Grand Prix  | Carlos Sainz    |  12 |       10 |        5 |                5
 Canadian Grand Prix  | Sergio Pérez    |  12 |       11 |        6 |                5
 Belgian Grand Prix   | George Russell  |  24 |       15 |       10 |                5
 Dutch Grand Prix     | Carlos Sainz    |   4 |       12 |        7 |                5
 Qatar Grand Prix     | Logan Sargeant  |  22 |       16 |       11 |                5
(20 rows)

     grand_prix     |   driver_name   | position | finish_ms | race_winner | last_classified_driver | gap_to_winner_ms 
--------------------+-----------------+----------+-----------+-------------+------------------------+------------------
 British Grand Prix | Max Verstappen  |        1 |   5116938 | Verstappen  | de Vries               |                0
 British Grand Prix | Lando Norris    |        2 |   5120736 | Verstappen  | de Vries               |             3798
 British Grand Prix | Lewis Hamilton  |        3 |   5123721 | Verstappen  | de Vries               |             6783
 British Grand Prix | Oscar Piastri   |        4 |   5124714 | Verstappen  | de Vries               |             7776
 British Grand Prix | George Russell  |        5 |   5128144 | Verstappen  | de Vries               |            11206
 British Grand Prix | Sergio Pérez    |        6 |   5129820 | Verstappen  | de Vries               |            12882
 British Grand Prix | Fernando Alonso |        7 |   5134131 | Verstappen  | de Vries               |            17193
 British Grand Prix | Alexander Albon |        8 |   5134816 | Verstappen  | de Vries               |            17878
 British Grand Prix | Charles Leclerc |        9 |   5135627 | Verstappen  | de Vries               |            18689
 British Grand Prix | Carlos Sainz    |       10 |   5136386 | Verstappen  | de Vries               |            19448
 British Grand Prix | Logan Sargeant  |       11 |   5140570 | Verstappen  | de Vries               |            23632
 British Grand Prix | Valtteri Bottas |       12 |   5142768 | Verstappen  | de Vries               |            25830
 British Grand Prix | Nico Hülkenberg |       13 |   5143601 | Verstappen  | de Vries               |            26663
 British Grand Prix | Lance Stroll    |       14 |   5144421 | Verstappen  | de Vries               |            27483
 British Grand Prix | Guanyu Zhou     |       15 |   5146758 | Verstappen  | de Vries               |            29820
 British Grand Prix | Yuki Tsunoda    |       16 |   5148163 | Verstappen  | de Vries               |            31225
 British Grand Prix | Nyck de Vries   |       17 |   5150066 | Verstappen  | de Vries               |            33128
(17 rows)

    driver_name     | consecutive_wins | streak_start_date | streak_end_date 
--------------------+------------------+-------------------+-----------------
 Max Verstappen     |               10 | 2023-05-07        | 2023-09-03
 Sebastian Vettel   |                9 | 2013-08-25        | 2013-11-24
 Max Verstappen     |                9 | 2023-09-24        | 2024-03-09
 Alberto Ascari     |                7 | 1952-06-22        | 1953-01-18
 Michael Schumacher |                7 | 2004-05-30        | 2004-08-15
 Nico Rosberg       |                7 | 2015-11-01        | 2016-05-01
 Michael Schumacher |                6 | 2000-09-10        | 2001-03-18
 Jack Brabham       |                5 | 1960-06-06        | 1960-08-14
 Jim Clark          |                5 | 1965-06-13        | 1965-08-01
 Nigel Mansell      |                5 | 1992-03-01        | 1992-05-17
 Michael Schumacher |                5 | 2004-03-07        | 2004-05-09
 Lewis Hamilton     |                5 | 2014-09-07        | 2014-11-02
 Lewis Hamilton     |                5 | 2020-10-11        | 2020-11-29
 Max Verstappen     |                5 | 2022-07-24        | 2022-09-11
(14 rows)

 pit_lane_or_missing_grid | dnf_or_unclassified_rows | races_with_multiple_winners 
--------------------------+--------------------------+-----------------------------
                     1638 |                    10953 |                           3
(1 row)

```
