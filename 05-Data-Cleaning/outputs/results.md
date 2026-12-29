# 05-Data-Cleaning - Execution Results

- Engine: PostgreSQL 19.0
- Database: `mastering_sql_05`
- Schema Load Time: 346.41 ms
- Queries Total Wall Time: 1681.27 ms

```text
 total_staged_rows | distinct_player_ids | duplicate_id_rows 
-------------------+---------------------+-------------------
             18979 |               18979 |                 0
(1 row)

 height_in_cm | height_in_feet_inches | weight_in_kg | weight_in_lbs | value_in_millions | value_in_thousands | weak_foot_with_star_glyph | club_with_newlines | blank_loan_dates 
--------------+-----------------------+--------------+---------------+-------------------+--------------------+---------------------------+--------------------+------------------
        18939 |                    40 |        18939 |            40 |              9300 |               9431 |                     18979 |              18742 |            17966
(1 row)

    column_name    | raw_value | row_count 
-------------------+-----------+-----------
 attack_work_rate  | Medium    |     12701
 attack_work_rate  | High      |      5288
 attack_work_rate  | Low       |       990
 defense_work_rate | Medium    |     13956
 defense_work_rate | High      |      3297
 defense_work_rate | Low       |      1726
 preferred_foot    | Right     |     14445
 preferred_foot    | Left      |      4534
(8 rows)

   id   |    player_name    | raw_height | height_cm | raw_weight | weight_kg 
--------+-------------------+------------+-----------+------------+-----------
 158023 | L. Messi          | 170cm      |       170 | 72kg       |        72
 20801  | Cristiano Ronaldo | 187cm      |       187 | 83kg       |        83
 200389 | J. Oblak          | 188cm      |       188 | 87kg       |        87
 192985 | K. De Bruyne      | 181cm      |       181 | 70kg       |        70
 190871 | Neymar Jr         | 175cm      |       175 | 68kg       |        68
 188545 | R. Lewandowski    | 184cm      |       184 | 80kg       |        80
 209331 | M. Salah          | 175cm      |       175 | 71kg       |        71
 212831 | Alisson           | 191cm      |       191 | 91kg       |        91
 231747 | K. Mbappé         | 178cm      |       178 | 73kg       |        73
 192448 | M. ter Stegen     | 187cm      |       187 | 85kg       |        85
 203376 | V. van Dijk       | 193cm      |       193 | 92kg       |        92
 208722 | S. Mané           | 175cm      |       175 | 69kg       |        69
 200145 | Casemiro          | 185cm      |       185 | 84kg       |        84
 192119 | T. Courtois       | 199cm      |       199 | 96kg       |        96
 167495 | M. Neuer          | 193cm      |       193 | 92kg       |        92
 165153 | K. Benzema        | 185cm      |       185 | 81kg       |        81
 155862 | Sergio Ramos      | 184cm      |       184 | 82kg       |        82
 153079 | S. Agüero         | 173cm      |       173 | 70kg       |        70
 202652 | R. Sterling       | 170cm      |       170 | 69kg       |        69
 215914 | N. Kanté          | 168cm      |       168 | 70kg       |        70
 212622 | J. Kimmich        | 176cm      |       176 | 73kg       |        73
 211110 | P. Dybala         | 177cm      |       177 | 75kg       |        75
 210257 | Ederson           | 188cm      |       188 | 86kg       |        86
 202126 | H. Kane           | 188cm      |       188 | 89kg       |        89
 162835 | S. Handanovič     | 193cm      |       193 | 92kg       |        92
(25 rows)

   id   |    player_name    | raw_value | market_value_eur | raw_wage | wage_eur 
--------+-------------------+-----------+------------------+----------+----------
 158023 | L. Messi          | €103.5M   |        103500000 | €560K    |   560000
 20801  | Cristiano Ronaldo | €63M      |         63000000 | €220K    |   220000
 200389 | J. Oblak          | €120M     |        120000000 | €125K    |   125000
 192985 | K. De Bruyne      | €129M     |        129000000 | €370K    |   370000
 190871 | Neymar Jr         | €132M     |        132000000 | €270K    |   270000
 188545 | R. Lewandowski    | €111M     |        111000000 | €240K    |   240000
 209331 | M. Salah          | €120.5M   |        120500000 | €250K    |   250000
 212831 | Alisson           | €102M     |        102000000 | €160K    |   160000
 231747 | K. Mbappé         | €185.5M   |        185500000 | €160K    |   160000
 192448 | M. ter Stegen     | €110M     |        110000000 | €260K    |   260000
 203376 | V. van Dijk       | €113M     |        113000000 | €210K    |   210000
 208722 | S. Mané           | €120.5M   |        120500000 | €250K    |   250000
 200145 | Casemiro          | €90.5M    |         90500000 | €310K    |   310000
 192119 | T. Courtois       | €82M      |         82000000 | €250K    |   250000
 167495 | M. Neuer          | €17.5M    |         17500000 | €130K    |   130000
 165153 | K. Benzema        | €83.5M    |         83500000 | €350K    |   350000
 155862 | Sergio Ramos      | €33.5M    |         33500000 | €300K    |   300000
 153079 | S. Agüero         | €83.5M    |         83500000 | €300K    |   300000
 202652 | R. Sterling       | €114.5M   |        114500000 | €270K    |   270000
 215914 | N. Kanté          | €78M      |         78000000 | €190K    |   190000
 212622 | J. Kimmich        | €103M     |        103000000 | €145K    |   145000
 211110 | P. Dybala         | €109M     |        109000000 | €190K    |   190000
 210257 | Ederson           | €92M      |         92000000 | €195K    |   195000
 202126 | H. Kane           | €109M     |        109000000 | €220K    |   220000
 162835 | S. Handanovič     | €10M      |         10000000 | €100K    |   100000
(25 rows)

   id   |    player_name    |  club_name_preview   | raw_contract | contract_type_preview |  raw_joined  | joined_date_preview 
--------+-------------------+----------------------+--------------+-----------------------+--------------+---------------------
 158023 | L. Messi          |  FC Barcelona        | 2004 ~ 2021  | permanent             | Jul 1, 2004  | 2004-07-01
 20801  | Cristiano Ronaldo |  Juventus            | 2018 ~ 2022  | permanent             | Jul 10, 2018 | 2018-07-10
 200389 | J. Oblak          |  Atlético Madrid     | 2014 ~ 2023  | permanent             | Jul 16, 2014 | 2014-07-16
 192985 | K. De Bruyne      |  Manchester City     | 2015 ~ 2023  | permanent             | Aug 30, 2015 | 2015-08-30
 190871 | Neymar Jr         |  Paris Saint-Germain | 2017 ~ 2022  | permanent             | Aug 3, 2017  | 2017-08-03
 188545 | R. Lewandowski    |  FC Bayern München   | 2014 ~ 2023  | permanent             | Jul 1, 2014  | 2014-07-01
 209331 | M. Salah          |  Liverpool           | 2017 ~ 2023  | permanent             | Jul 1, 2017  | 2017-07-01
 212831 | Alisson           |  Liverpool           | 2018 ~ 2024  | permanent             | Jul 19, 2018 | 2018-07-19
 231747 | K. Mbappé         |  Paris Saint-Germain | 2018 ~ 2022  | permanent             | Jul 1, 2018  | 2018-07-01
 192448 | M. ter Stegen     |  FC Barcelona        | 2014 ~ 2022  | permanent             | Jul 1, 2014  | 2014-07-01
 203376 | V. van Dijk       |  Liverpool           | 2018 ~ 2023  | permanent             | Jan 1, 2018  | 2018-01-01
 208722 | S. Mané           |  Liverpool           | 2016 ~ 2023  | permanent             | Jul 1, 2016  | 2016-07-01
 200145 | Casemiro          |  Real Madrid         | 2013 ~ 2023  | permanent             | Jul 11, 2013 | 2013-07-11
 192119 | T. Courtois       |  Real Madrid         | 2018 ~ 2024  | permanent             | Aug 9, 2018  | 2018-08-09
 167495 | M. Neuer          |  FC Bayern München   | 2011 ~ 2023  | permanent             | Jul 1, 2011  | 2011-07-01
 165153 | K. Benzema        |  Real Madrid         | 2009 ~ 2022  | permanent             | Jul 9, 2009  | 2009-07-09
 155862 | Sergio Ramos      |  Real Madrid         | 2005 ~ 2021  | permanent             | Aug 1, 2005  | 2005-08-01
 153079 | S. Agüero         |  Manchester City     | 2011 ~ 2021  | permanent             | Jul 28, 2011 | 2011-07-28
 202652 | R. Sterling       |  Manchester City     | 2015 ~ 2023  | permanent             | Jul 14, 2015 | 2015-07-14
 215914 | N. Kanté          |  Chelsea             | 2016 ~ 2023  | permanent             | Jul 16, 2016 | 2016-07-16
 212622 | J. Kimmich        |  FC Bayern München   | 2015 ~ 2023  | permanent             | Jul 1, 2015  | 2015-07-01
 211110 | P. Dybala         |  Juventus            | 2015 ~ 2022  | permanent             | Jul 1, 2015  | 2015-07-01
 210257 | Ederson           |  Manchester City     | 2017 ~ 2024  | permanent             | Jul 1, 2017  | 2017-07-01
 202126 | H. Kane           |  Tottenham Hotspur   | 2010 ~ 2024  | permanent             | Jul 1, 2010  | 2010-07-01
 162835 | S. Handanovič     |  Inter               | 2012 ~ 2021  | permanent             | Jul 1, 2012  | 2012-07-01
(25 rows)

TRUNCATE TABLE
INSERT 0 18979
 clean_row_count | null_heights | null_weights | null_joined_dates | null_market_values | min_height_cm | max_height_cm | min_weight_kg | max_weight_kg 
-----------------+--------------+--------------+-------------------+--------------------+---------------+---------------+---------------+---------------
           18979 |            0 |            0 |                 0 |                  0 |           155 |           206 |            50 |           110
(1 row)

 clubs_with_newlines | unknown_contract_types | potential_below_overall 
---------------------+------------------------+-------------------------
                   0 |                      0 |                       0
(1 row)

 player_id |     player_name     |      club_name      | contract_type | best_position | overall_rating | height_cm | weight_kg | market_value_eur | wage_eur 
-----------+---------------------+---------------------+---------------+---------------+----------------+-----------+-----------+------------------+----------
    231747 | K. Mbappé           | Paris Saint-Germain | permanent     | ST            |             90 |       178 |        73 |        185500000 |   160000
    190871 | Neymar Jr           | Paris Saint-Germain | permanent     | LW            |             91 |       175 |        68 |        132000000 |   270000
    192985 | K. De Bruyne        | Manchester City     | permanent     | CAM           |             91 |       181 |        70 |        129000000 |   370000
    233049 | J. Sancho           | Borussia Dortmund   | permanent     | CAM           |             87 |       180 |        76 |        124000000 |    82000
    235790 | K. Havertz          | Chelsea             | permanent     | CAM           |             85 |       188 |        83 |        121000000 |   105000
    208722 | S. Mané             | Liverpool           | permanent     | LW            |             90 |       175 |        69 |        120500000 |   250000
    209331 | M. Salah            | Liverpool           | permanent     | RW            |             90 |       175 |        71 |        120500000 |   250000
    200389 | J. Oblak            | Atlético Madrid     | permanent     | GK            |             91 |       188 |        87 |        120000000 |   125000
    202652 | R. Sterling         | Manchester City     | permanent     | LW            |             88 |       170 |        69 |        114500000 |   270000
    231281 | T. Alexander-Arnold | Liverpool           | permanent     | RB            |             87 |       180 |        69 |        114000000 |   110000
    203376 | V. van Dijk         | Liverpool           | permanent     | CB            |             90 |       193 |        92 |        113000000 |   210000
    188545 | R. Lewandowski      | FC Bayern München   | permanent     | ST            |             91 |       184 |        80 |        111000000 |   240000
    192448 | M. ter Stegen       | FC Barcelona        | permanent     | GK            |             90 |       187 |        85 |        110000000 |   260000
    211110 | P. Dybala           | Juventus            | permanent     | CAM           |             88 |       177 |        75 |        109000000 |   190000
    202126 | H. Kane             | Tottenham Hotspur   | permanent     | ST            |             88 |       188 |        89 |        109000000 |   220000
(15 rows)

```
