# 02-Joins - Execution Results

- Engine: PostgreSQL 19.0
- Database: mastering_sql_02
- Schema Load Time: 42447.21 ms
- Queries Total Wall Time: 18736.53 ms

```text
          table_name          | row_count 
------------------------------+-----------
 product_category_translation |        71
 sellers                      |      3095
 products                     |     32951
 order_payments               |    103886
 customers                    |     99441
 order_reviews                |     99224
 orders                       |     99441
 order_items                  |    112650
 geolocation                  |   1000163
(9 rows)

      category_en      | delivered_orders | units_sold | item_revenue | freight_revenue | avg_unit_price 
-----------------------+------------------+------------+--------------+-----------------+----------------
 health_beauty         |             8647 |       9465 |   1233131.72 |       178957.81 |         130.28
 watches_gifts         |             5495 |       5859 |   1166176.98 |        98156.14 |         199.04
 bed_bath_table        |             9272 |      10953 |   1023434.76 |       201774.50 |          93.44
 sports_leisure        |             7530 |       8431 |    954852.55 |       163404.36 |         113.25
 computers_accessories |             6530 |       7644 |    888724.61 |       143999.16 |         116.26
 furniture_decor       |             6307 |       8160 |    711927.69 |       168402.23 |          87.25
 housewares            |             5743 |       6795 |    615628.69 |       142763.56 |          90.60
 cool_stuff            |             3559 |       3718 |    610204.10 |        81476.79 |         164.12
 auto                  |             3810 |       4140 |    578966.65 |        90488.10 |         139.85
 toys                  |             3804 |       4030 |    471286.48 |        75774.58 |         116.94
 garden_tools          |             3448 |       4268 |    470495.28 |        96650.40 |         110.24
 baby                  |             2809 |       2982 |    400421.84 |        66305.81 |         134.28
 perfumery             |             3086 |       3340 |    390144.65 |        53026.98 |         116.81
 telephony             |             4093 |       4430 |    309860.23 |        69342.39 |          69.95
 office_furniture      |             1254 |       1668 |    268154.31 |        67057.05 |         160.76
 stationery            |             2264 |       2466 |    223788.69 |        45786.36 |          90.75
 computers             |              177 |        199 |    218684.14 |         9665.62 |        1098.92
 pet_shop              |             1688 |       1924 |    211695.64 |        38918.56 |         110.03
 musical_instruments   |              611 |        651 |    184315.74 |        17871.38 |         283.13
 small_appliances      |              609 |        658 |    182754.12 |        15354.35 |         277.74
(20 rows)

 customer_state | seller_state | order_count | avg_delivery_days 
----------------+--------------+-------------+-------------------
 SP             | SP           |       30829 |              7.93
 RJ             | SP           |        8188 |             16.11
 MG             | SP           |        7469 |             12.29
 RS             | SP           |        3613 |             16.00
 PR             | SP           |        3130 |             12.77
 SP             | PR           |        2959 |             11.12
 SP             | MG           |        2578 |             10.91
 SC             | SP           |        2336 |             15.83
 BA             | SP           |        2313 |             19.73
 MG             | MG           |        1539 |              8.63
 ES             | SP           |        1467 |             15.72
 GO             | SP           |        1424 |             15.75
 DF             | SP           |        1386 |             13.18
 SP             | RJ           |        1339 |             11.73
 SP             | SC           |        1330 |             11.98
(15 rows)

 order_status | total_orders | reviewed_orders | unreviewed_orders 
--------------+--------------+-----------------+-------------------
 delivered    |        97007 |           96361 |               646
 shipped      |         1118 |            1043 |                75
 canceled     |          629 |             609 |                20
 unavailable  |          611 |             597 |                14
 processing   |          302 |             296 |                 6
 invoiced     |          318 |             313 |                 5
 created      |            5 |               3 |                 2
 approved     |            2 |               2 |                 0
(8 rows)

             order_id             | order_status | order_purchase_timestamp |    customer_city     | customer_state 
----------------------------------+--------------+--------------------------+----------------------+----------------
 bfbd0f9bdef84302105ad712db648a6c | delivered    | 2016-09-15 12:16:38      | sao joaquim da barra | SP
(1 row)

             product_category_name             | product_count 
-----------------------------------------------+---------------
                                               |           610
 portateis_cozinha_e_preparadores_de_alimentos |            10
 pc_gamer                                      |             3
(3 rows)

 seller_id | seller_city | seller_state | items_sold 
-----------+-------------+--------------+------------
(0 rows)

       product_category_name        |     product_category_name_english     | catalog_product_count 
------------------------------------+---------------------------------------+-----------------------
 cds_dvds_musicais                  | cds_dvds_musicals                     |                     1
 seguros_e_servicos                 | security_and_services                 |                     2
 fashion_roupa_infanto_juvenil      | fashion_childrens_clothes             |                     5
 casa_conforto_2                    | home_comfort_2                        |                     5
 tablets_impressao_imagem           | tablets_printing_image                |                     9
 moveis_colchao_e_estofado          | furniture_mattress_and_upholstery     |                    10
 la_cuisine                         | la_cuisine                            |                    10
 fraldas_higiene                    | diapers_and_hygiene                   |                    12
 flores                             | flowers                               |                    14
 artes_e_artesanato                 | arts_and_craftmanship                 |                    19
 fashion_esporte                    | fashion_sport                         |                    19
 artigos_de_festas                  | party_supplies                        |                    26
 fashion_roupa_feminina             | fashio_female_clothing                |                    27
 musica                             | music                                 |                    27
 cine_foto                          | cine_photo                            |                    28
 pcs                                | computers                             |                    30
 livros_importados                  | books_imported                        |                    31
 portateis_casa_forno_e_cafe        | small_appliances_home_oven_and_coffee |                    31
 construcao_ferramentas_ferramentas | costruction_tools_tools               |                    39
 moveis_quarto                      | furniture_bedroom                     |                    45
(20 rows)

 state_code | customer_count | seller_count | market_coverage 
------------+----------------+--------------+-----------------
 SP         |          41746 |         1849 | both
 RJ         |          12852 |          171 | both
 MG         |          11635 |          244 | both
 RS         |           5466 |          129 | both
 PR         |           5045 |          349 | both
 SC         |           3637 |          190 | both
 BA         |           3380 |           19 | both
 DF         |           2140 |           30 | both
 ES         |           2033 |           23 | both
 GO         |           2020 |           40 | both
 PE         |           1652 |            9 | both
 CE         |           1336 |           13 | both
 PA         |            975 |            1 | both
 MT         |            907 |            4 | both
 MA         |            747 |            1 | both
 MS         |            715 |            5 | both
 PB         |            536 |            6 | both
 PI         |            495 |            1 | both
 RN         |            485 |            5 | both
 AL         |            413 |            0 | customer_only
 SE         |            350 |            2 | both
 TO         |            280 |            0 | customer_only
 RO         |            253 |            2 | both
 AM         |            148 |            1 | both
 AC         |             81 |            1 | both
 AP         |             68 |            0 | customer_only
 RR         |             46 |            0 | customer_only
(27 rows)

           product_a_id           |           product_b_id           | shared_order_count 
----------------------------------+----------------------------------+--------------------
 36f60d45225e60c7da4558b070ce4b60 | e53e557d5a159f5aa2c5e995dfdf244b |                 34
 35afc973633aaeb6b877ff57b2793310 | 99a4788cb24856965c36a24e339b6058 |                 29
 4fcb3d9a5f4871e8362dfedbdb02b064 | f4f67ccaece962d013a4e1d7dc3a61f7 |                 17
 36f60d45225e60c7da4558b070ce4b60 | 3f14d740544f37ece8a9e7bc8349797e |                 12
 389d119b48cf3043d311335e499d9c6b | 422879e10f46682990de24d770e7f83d |                 11
 389d119b48cf3043d311335e499d9c6b | 53759a2ecddad2bb87a079a1f1519f73 |                  9
 368c6c730842d78016ad823897a372db | 53759a2ecddad2bb87a079a1f1519f73 |                  8
 18486698933fbb64af6c0a255f7dd64c | dbb67791e405873b259e4656bf971246 |                  7
 422879e10f46682990de24d770e7f83d | 53759a2ecddad2bb87a079a1f1519f73 |                  7
 ad4b5def91ac7c575dbdf65b5be311f4 | e6b314a2236c162ede1a879f1075430f |                  6
 060cb19345d90064d1015407193c233d | 98d61056e0568ba048e5d78038790e77 |                  6
 946344697156947d846d27fe0d503033 | ad0a798e7941f3a5a2fb8139cb62ad78 |                  6
 0bcc3eeca39e1064258aa1e932269894 | 422879e10f46682990de24d770e7f83d |                  6
 0d85c435fd60b277ffb9e9b0f88f927a | ee57070aa3b24a06fdd0e02efd2d757d |                  6
 4d0ec1e9b95fb62f9a1fbe21808bf3b1 | 9ad75bd7267e5c724cb42c71ac56ca72 |                  6
 5b8a5a9417210b1b84b67b9a7aefb935 | e5ae72c62ebfa708624f5029d609b160 |                  6
 5d790355cbeded0cd60e25cbc4c527a2 | 5fc3e6a4b52b0c414458104ed4037f1c |                  6
 99a4788cb24856965c36a24e339b6058 | f2e53dd1670f3c376518263b3f71424d |                  6
 0aabfb375647d9738ad0f7b4ea3653b1 | 6c3effec7c8ddba466d4f03f982c7aa3 |                  5
 3ce943997ff85cad84ec6770b35d6bcd | b7d94dc0640c7025dc8e3b46b52d8239 |                  5
(20 rows)

        customer_unique_id        |          first_order_id          |         second_order_id          |   first_order_at    |   second_order_at   | days_between_orders 
----------------------------------+----------------------------------+----------------------------------+---------------------+---------------------+---------------------
 1225c9614c5129a3085416d30d50e143 | 8cfb75065f0afb476ac735606878a893 | 55f2090bf41dca177f3eff3f76eab561 | 2018-03-07 17:10:15 | 2018-03-07 17:38:07 |                 0.0
 10867a902e32dd54061b2cda9c55b0b6 | e5c7db6481f467875bd4d52357a8f8a1 | 03fa3f4dec4b3647d00532079f723fec | 2018-02-26 14:18:53 | 2018-02-26 14:18:54 |                 0.0
 0ddba04798f1c085d0ca93af0e91f6c1 | 275950acf4956dfc3d23514eb61f1d9b | 52c5e13fda94ceb769df5565b3415466 | 2018-02-14 16:38:58 | 2018-02-14 16:38:59 |                 0.0
 0ee1969ea903c6be704958e2300068b2 | b10b53f757455227e8b972cb1faba733 | e7fbf44c317d9ac6b87b0330fed92f1b | 2017-08-15 20:44:01 | 2017-08-15 20:44:02 |                 0.0
 100f480d33281b45b97c07395968e56c | e7d9d1c03c10e6edb7aa4a91581cf871 | 2ffc25e4c67c5d5ad8a0142b8f542d4f | 2017-09-24 15:03:45 | 2017-09-24 15:03:46 |                 0.0
 0f38a44168ec569a3f783ebf98d79095 | 41d1a34204ce66a59daa5590f05cc4fa | 46422e1ce124f2bc35a6d0a4b1bf0130 | 2017-11-22 13:45:31 | 2017-11-22 13:57:00 |                 0.0
 00cc12a6d8b578b8ebd21ea4e2ae8b27 | 64307ceb91666760cf3ff463618302fd | d61b915b69851aec8a8865f36cfd793e | 2017-03-21 19:25:22 | 2017-03-21 19:25:23 |                 0.0
 0cc2ee1112a11a1094eff52fa2e87150 | c7cfea0c153e6382e32e84c2a9dd7d2e | 00d9ac423c9ad6781c0ed04e87666691 | 2017-10-03 11:54:15 | 2017-10-03 11:54:16 |                 0.0
 0e3c753956e35026b965d9ac3590c5af | 43c564b825003473af9a68138631d388 | b61a2f7167a516d76088020bc63b4f7b | 2017-08-08 12:49:01 | 2017-08-08 12:49:02 |                 0.0
 0ac10a57d07e3d38b11f66283c44672b | 93a26c907f3cb027c20d10eb353ba175 | ce59496beb223906ab55f6bce7fa86f5 | 2017-06-02 10:53:32 | 2017-06-02 10:53:33 |                 0.0
 0f0b49d45120fcb28bda56e94bc85673 | 6596197a74edd396e3d34c53eff4ad6f | 065963d921de479181824ca8d8737935 | 2018-02-07 20:18:57 | 2018-02-07 20:18:59 |                 0.0
 06a52782a04f0086d16b9c22d0e29438 | d9e44c3fd2ce16086619f299e92e12d8 | 84f5e6c0a0e3155e38c00f434ba90ce8 | 2017-05-06 20:11:10 | 2017-05-06 20:11:11 |                 0.0
 0bdb6ad22574bad5202df1e92a9aa403 | 8add64b3a0b9b64eba32b4274ca5fb8a | 728b33a8cc080976c038c26fefaf9492 | 2018-02-15 19:59:58 | 2018-02-15 20:24:30 |                 0.0
 0a61b571f594b6919601bcf3380da7f7 | 59b8a01e16359f7855eb1fc04091ca08 | 2f43f05d6e829ed487f16b1f1cf304cb | 2017-08-11 17:35:47 | 2017-08-11 17:35:49 |                 0.0
 075c38f7a650b0dc822712c7a58e93d4 | ee9f3d0f79a91c7ea3153483af83ac3d | 0bec54b12e30ef962cea0714ea592545 | 2017-10-19 21:07:38 | 2017-10-19 21:07:40 |                 0.0
 076b7055bea51da430d6a6fa054e5075 | 8f20a2bcde63b6e9b1d88a8b7bb9ca53 | f494e4f6b6de7aeefe3af00acc8b3426 | 2017-06-09 19:13:08 | 2017-06-09 19:13:10 |                 0.0
 0b6d4f036c07e10854affe43fc4e718c | df77d1821312c74489233b53e2359215 | dcc0ebfe0fa59c24fd859aacb8e1f2e9 | 2018-03-22 15:26:05 | 2018-03-22 15:57:22 |                 0.0
 07b28cf1d8515d08ccca505e273fffaf | 9db84495f43c7c241929f3c0380dc27b | a229f8f10db36361d958831698ea6e68 | 2017-03-24 13:56:44 | 2017-03-24 13:56:45 |                 0.0
 01ea7dfdac01a4e8fbe2902b73510b20 | 4fafa25ee16300a26f7ef92f3d15b58b | 6cd2700e3e9fc015e3bbe4ee264af57b | 2018-02-09 17:36:42 | 2018-02-09 17:36:45 |                 0.0
 0af334fc660bfc9c75109752cc8271d7 | 3d3742a96f24a8fe4e2e57628807e476 | e1e8e3bca903de27e9a1c72b5a5795e0 | 2017-04-16 06:31:07 | 2017-04-16 06:31:08 |                 0.0
 060f9ea0a180843fb91d4923b6d01bea | e23c047042de8af99ddee111258c121a | fdc14b5e651ff7527c5ac587d5de96c4 | 2018-03-10 15:17:01 | 2018-03-10 15:40:45 |                 0.0
 09d7c538023c2c4fb0553c831c12f084 | 63cf2db4fe1c8f21a8a02023cef68212 | 9add7e9338f3b8cac642ce405bb64655 | 2017-05-22 19:49:12 | 2017-05-22 19:49:13 |                 0.0
 06a52782a04f0086d16b9c22d0e29438 | 56ae029ed8bd31758f66831a64bf5629 | 84f5e6c0a0e3155e38c00f434ba90ce8 | 2017-05-06 20:11:10 | 2017-05-06 20:11:11 |                 0.0
 0a609db8d244100909a15d65eadf8539 | c1f0e475378c6500b5907a2134bda1da | 66f60a049e91f3849e5f8f328ccca54f | 2017-10-18 15:53:45 | 2017-10-18 15:53:47 |                 0.0
 12328d63390726821fdcd8e8b77f10b5 | 26b6b4704db80d57e1bee54d1a453553 | 087889e1fca3301cc56532907bfe811c | 2017-11-28 09:25:59 | 2017-11-28 09:26:02 |                 0.0
(25 rows)

             order_id             | order_status | expected_total | paid_total | variance 
----------------------------------+--------------+----------------+------------+----------
 fc20b8e282da6f3fbcdd3a3cedecb723 | unavailable  |           0.00 |    3782.19 |  3782.19
 03310aa823a66056268a3bab36e827fb | canceled     |           0.00 |    3184.34 |  3184.34
 7813842ae95e8c497fc0233232ae815a | canceled     |           0.00 |    3184.34 |  3184.34
 05c852fbe20c108caf9f479633cbe088 | unavailable  |           0.00 |    2345.03 |  2345.03
 afb61112fb99b07fe17e591c68c0c84c | canceled     |           0.00 |    2266.61 |  2266.61
 2c990009034e1fc83904584b26b5fd25 | unavailable  |           0.00 |    2234.70 |  2234.70
 b465e6231fb8411e534acc602cff4adb | unavailable  |           0.00 |    2125.19 |  2125.19
 36cde427894b4797db8316e92b8e58f2 | unavailable  |           0.00 |    2116.01 |  2116.01
 2c885b285dce307562d7f4caae89c6dc | unavailable  |           0.00 |    2039.44 |  2039.44
 51375acfdef4d742df94640aa60d385b | unavailable  |           0.00 |    1643.64 |  1643.64
 9b95554e4a79777fcb0168932c4a9522 | unavailable  |           0.00 |    1641.51 |  1641.51
 4b460251c3d2ba44dd61b0b6c3410ac6 | unavailable  |           0.00 |    1631.94 |  1631.94
 12e5a909c18964acada1ce9a760d9afe | unavailable  |           0.00 |    1620.77 |  1620.77
 ac446e82125c862fbe4c638d69f807bb | unavailable  |           0.00 |    1620.77 |  1620.77
 3a0fbe8fbdae776394cd93385366a4fd | unavailable  |           0.00 |    1528.99 |  1528.99
 7ecb6c38b166531663fdecce49dc1a6f | unavailable  |           0.00 |    1528.99 |  1528.99
 b87fe28d8d70119601f63b7b131e7af0 | unavailable  |           0.00 |    1520.77 |  1520.77
 31c6c41e2949f1a20c6f8e60ac17d4fe | unavailable  |           0.00 |    1520.77 |  1520.77
 fd4c3a2912e854eedd463b329540da4b | canceled     |           0.00 |    1395.76 |  1395.76
 e5882de2409ffb5a26782367e95b91ba | unavailable  |           0.00 |    1384.73 |  1384.73
 55f1a7153e4d67447465073ad9490f04 | unavailable  |           0.00 |    1354.80 |  1354.80
 f86d7bc39aab05299691322044b63bb2 | canceled     |           0.00 |    1302.42 |  1302.42
 8ac55ad4ce4706e06f7284f61746503a | unavailable  |           0.00 |    1272.51 |  1272.51
 9a31fd9d697e9670777501f720773fd9 | unavailable  |           0.00 |    1191.50 |  1191.50
 a20244bef3bafb6f4d37e3603539336d | unavailable  |           0.00 |    1173.44 |  1173.44
(25 rows)

 order_items_with_null_category | orders_with_multiple_reviews 
--------------------------------+------------------------------
                           1603 |                          547
(1 row)

```
