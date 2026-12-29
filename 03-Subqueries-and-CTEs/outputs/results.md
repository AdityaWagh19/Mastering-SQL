# 03-Subqueries-and-CTEs - Execution Results

- Engine: PostgreSQL 19.0
- Database: `mastering_sql_03`
- Schema Load Time: 1456.2 ms
- Queries Total Wall Time: 7536.65 ms

```text
 total_airports | total_airlines | total_airplanes | total_routes | routes_null_source_id | routes_null_dest_id 
----------------+----------------+-----------------+--------------+-----------------------+---------------------
           7698 |           6162 |             246 |        67663 |                   220 |                 221
(1 row)

 active_flag | airline_count | country_count 
-------------+---------------+---------------
 N           |          4906 |           249
 Y           |          1255 |           196
 n           |             1 |             1
(3 rows)

 airport_id | iata |                   airport_name                   |       city        |       country        | route_count 
------------+------+--------------------------------------------------+-------------------+----------------------+-------------
       3682 | ATL  | Hartsfield Jackson Atlanta International Airport | Atlanta           | United States        |         915
       3830 | ORD  | Chicago O'Hare International Airport             | Chicago           | United States        |         558
       3364 | PEK  | Beijing Capital International Airport            | Beijing           | China                |         535
        507 | LHR  | London Heathrow Airport                          | London            | United Kingdom       |         527
       1382 | CDG  | Charles de Gaulle International Airport          | Paris             | France               |         524
        340 | FRA  | Frankfurt am Main Airport                        | Frankfurt         | Germany              |         497
       3484 | LAX  | Los Angeles International Airport                | Los Angeles       | United States        |         492
       3670 | DFW  | Dallas Fort Worth International Airport          | Dallas-Fort Worth | United States        |         469
       3797 | JFK  | John F Kennedy International Airport             | New York          | United States        |         456
        580 | AMS  | Amsterdam Airport Schiphol                       | Amsterdam         | Netherlands          |         453
       3406 | PVG  | Shanghai Pudong International Airport            | Shanghai          | China                |         411
       3316 | SIN  | Singapore Changi Airport                         | Singapore         | Singapore            |         408
       1218 | BCN  | Barcelona International Airport                  | Barcelona         | Spain                |         391
       3930 | ICN  | Incheon International Airport                    | Seoul             | South Korea          |         370
        346 | MUC  | Munich Airport                                   | Munich            | Germany              |         368
       3576 | MIA  | Miami International Airport                      | Miami             | United States        |         368
       3751 | DEN  | Denver International Airport                     | Denver            | United States        |         361
       1701 | ISL  | Atatürk International Airport                    | Istanbul          | Turkey               |         358
        502 | LGW  | London Gatwick Airport                           | London            | United Kingdom       |         356
       2188 | DXB  | Dubai International Airport                      | Dubai             | United Arab Emirates |         356
       3077 | HKG  | Hong Kong International Airport                  | Hong Kong         | Hong Kong            |         355
       3370 | CAN  | Guangzhou Baiyun International Airport           | Guangzhou         | China                |         338
       1555 | FCO  | Leonardo da Vinci–Fiumicino Airport              | Rome              | Italy                |         331
       1229 | MAD  | Adolfo Suárez Madrid–Barajas Airport             | Madrid            | Spain                |         330
       3885 | BKK  | Suvarnabhumi Airport                             | Bangkok           | Thailand             |         326
(25 rows)

 airport_id | iata |              airport_name              |    city     |  country  | altitude_ft 
------------+------+----------------------------------------+-------------+-----------+-------------
       9310 | DCY  | Daocheng Yading Airport                | Daocheng    | China     |       14472
       6396 | BPX  | Qamdo Bangda Airport                   | Bangda      | China     |       14219
       8921 | KGT  | Kangding Airport                       | Kangding    | China     |       14042
       7932 | NGQ  | Ngari Gunsa Airport                    | Shiquanhe   | China     |       14022
       2762 | LPB  | El Alto International Airport          | La Paz      | Bolivia   |       13355
       2764 | POI  | Capitan Nicolas Rojas Airport          | Potosi      | Bolivia   |       12913
       7894 | YUS  | Yushu Batang Airport                   | Yushu       | China     |       12816
       8969 |      | Copacabana Airport                     | Copacabana  | Bolivia   |       12591
       2792 | JUL  | Inca Manco Capac International Airport | Juliaca     | Peru      |       12552
      13483 | GMQ  | Golog Maqin Airport                    | Golog       | China     |       12426
       7766 | SYH  | Syangboche Airport                     | Syangboche  | Nepal     |       12400
       2763 | ORU  | Juan Mendoza Airport                   | Oruro       | Bolivia   |       12152
       4097 | LXA  | Lhasa Gonggar Airport                  | Lhasa       | China     |       11713
      10943 | AHJ  | Hongyuan Airport                       | Ngawa       | China     |       11600
       2464 |      | La Quiaca Airport                      | Laboulaye   | Argentina |       11414
       4301 | JZH  | Jiuzhai Huanglong Airport              | Jiuzhaigou  | China     |       11327
       2787 | ANS  | Andahuaylas Airport                    | Andahuaylas | Peru      |       11300
       7313 | UYU  | Uyuni Airport                          | Uyuni       | Bolivia   |       11136
       2791 | JAU  | Francisco Carle Airport                | Jauja       | Peru      |       11034
       4174 | NGX  | Manang Airport                         | Manang      | Nepal     |       11001
(20 rows)

   country   | iata |                 airport_name                 | outbound_routes | country_avg_routes 
-------------+------+----------------------------------------------+-----------------+--------------------
 Afghanistan | KBL  | Hamid Karzai International Airport           |              28 |               10.8
 Algeria     | ALG  | Houari Boumediene Airport                    |              88 |                8.4
 Algeria     | ORN  | Es Senia Airport                             |              34 |                8.4
 Algeria     | CZL  | Mohamed Boudiaf International Airport        |              16 |                8.4
 Algeria     | AAE  | Rabah Bitat Airport                          |               9 |                8.4
 Angola      | LAD  | Quatro de Fevereiro Airport                  |              46 |                5.6
 Angola      | VPE  | Ngjiva Pereira Airport                       |               6 |                5.6
 Argentina   | EZE  | Ministro Pistarini International Airport     |              75 |                7.1
 Argentina   | AEP  | Jorge Newbery Airpark                        |              65 |                7.1
 Argentina   | COR  | Ingeniero Ambrosio Taravella Airport         |              13 |                7.1
 Argentina   | MDZ  | El Plumerillo Airport                        |              10 |                7.1
 Armenia     | EVN  | Zvartnots International Airport              |              45 |               23.0
 Australia   | SYD  | Sydney Kingsford Smith International Airport |             208 |                9.8
 Australia   | BNE  | Brisbane International Airport               |             152 |                9.8
 Australia   | MEL  | Melbourne International Airport              |             137 |                9.8
 Australia   | PER  | Perth International Airport                  |              92 |                9.8
 Australia   | CNS  | Cairns International Airport                 |              56 |                9.8
 Australia   | ADL  | Adelaide International Airport               |              51 |                9.8
 Australia   | DRW  | Darwin International Airport                 |              46 |                9.8
 Australia   | OOL  | Gold Coast Airport                           |              28 |                9.8
 Australia   | TSV  | Townsville Airport                           |              16 |                9.8
 Australia   | ISA  | Mount Isa Airport                            |              13 |                9.8
 Australia   | CBR  | Canberra International Airport               |              13 |                9.8
 Australia   | BME  | Broome International Airport                 |              12 |                9.8
 Australia   | ASP  | Alice Springs Airport                        |              11 |                9.8
 Austria     | VIE  | Vienna International Airport                 |             308 |               64.7
 Azerbaijan  | GYD  | Heydar Aliyev International Airport          |              64 |               14.4
 Bahamas     | NAS  | Lynden Pindling International Airport        |              67 |                8.4
 Bahamas     | FPO  | Grand Bahama International Airport           |              15 |                8.4
 Bahamas     | MHH  | Leonard M Thompson International Airport     |              14 |                8.4
(30 rows)

 airline_id |       airline_name        | iata |   country   
------------+---------------------------+------+-------------
       1406 | Balkan Bulgarian Airlines | LZ   | 
          1 | Private flight            | -    | 
        411 | Aires                     | 4C   |  S.A.
      18672 | East Horizon              |      | Afghanistan
         72 | Ada Air                   | ZY   | Albania
       4414 | Sahara Airlines           |      | Algeria
      11798 | Air 26                    |      | Angola
      19970 | All America AR            | 2R   | Argentina
      19803 | All Argentina             | L1   | Argentina
      19928 | All Argentina Express     | Z0   | Argentina
        510 | Austral Lineas Aereas     | AU   | Argentina
      20224 | Global Airlines           | 0G   | Argentina
      20599 | INAVIA Internacional      | Z5   | Argentina
      16363 | Norte Lineas Aereas       | N0   | Argentina
      11751 | Sol Lineas Aereas         |      | Argentina
      16130 | SUR Lineas Aereas         |      | Argentina
      20769 | VIA Líneas Aéreas         | V1   | Argentina
       1216 | Armavia                   | U8   | Armenia
      20994 | Aruba Airlines            |      | Aruba
       1143 | Aeropelican Air Services  | OT   | Australia
      19830 | All Australia             | 88   | Australia
        120 | Alliance Airlines         | QQ   | Australia
         13 | Ansett Australia          | AN   | Australia
       2125 | Eastland Air              | DK   | Australia
      18076 | Flying kangaroo Airline   |      | Australia
       2782 | Horizon Airlines          | BN   | Australia
      13394 | Jayrow                    | \\'  | Australia
      21268 | Jetgo Australia           | JG   | Australia
       3122 | Kendell Airlines          |      | Australia
       3363 | Macair Airlines           | CC   | Australia
(30 rows)

 airline_id |        airline_name        | iata |       country        
------------+----------------------------+------+----------------------
       4550 | Southern Winds Airlines    | A4   | Argentina
       4178 | Regional Express           | ZL   | Australia
      10675 | Sharp Airlines             | SH   | Australia
       4937 | Tiger Airways Australia    | TT   | Australia
        543 | Air Bangladesh             | B9   | Bangladesh
       5333 | Virgin Express             | TV   | Belgium
       3437 | Maya Island Air            | MW   | Belize
       1392 | Benin Golf Air             | A8   | Benin
         43 | Abaet                      |      | Brazil
      13983 | Azul                       | AD   | Brazil
       3574 | NHT Lineas Aereas          |      | Brazil
       3764 | Oceanair                   | O6   | Brazil
       5368 | VRG Linhas Aereas          | RG   | Brazil
       5399 | WebJet Linhas A            | WJ   | Brazil
       5813 | Air Mandalay               | 6T   | Burma
        341 | Air North Charter - Canada | 4N   | Canada
       1434 | Bearskin Lake Air Service  | JV   | Canada
       9829 | Canadian National Airways  | CN   | Canada
       1623 | Canadian North             | 5T   | Canada
       2354 | First Air                  | 7F   | Canada
       2692 | Hawkair                    | BH   | Canada
       2731 | Helijet                    | JB   | Canada
       3734 | Northwestern Air           | J3   | Canada
       3856 | Pacific Coastal Airline    | 8P   | Canada
       4496 | Skyservice Airlines        | 5G   | Canada
         68 | Air Tindi                  | 8T   | Canadian Territories
      10650 | Pal airlines               | 5P   | Chile
       1729 | Changan Airlines           | 2Z   | China
      10741 | China United               | KN   | China
      15837 | Huaxia                     | G5   | China
(30 rows)

       country        | registered_airports | active_airports | total_outbound_routes | international_routes | international_route_pct 
----------------------+---------------------+-----------------+-----------------------+----------------------+-------------------------
 United States        |                1512 |             542 |                 13021 |                 2503 |                   19.22
 China                |                 241 |             173 |                  8174 |                 1198 |                   14.66
 United Kingdom       |                 167 |              52 |                  2661 |                 2352 |                   88.39
 Spain                |                  64 |              40 |                  2530 |                 1951 |                   77.11
 Germany              |                 249 |              32 |                  2352 |                 2140 |                   90.99
 France               |                 217 |              55 |                  1925 |                 1442 |                   74.91
 Canada               |                 430 |             206 |                  1836 |                  685 |                   37.31
 Russia               |                 264 |             103 |                  1806 |                  870 |                   48.17
 Italy                |                  83 |              36 |                  1776 |                 1351 |                   76.07
 Brazil               |                 264 |             119 |                  1386 |                  200 |                   14.43
 India                |                 148 |              68 |                  1381 |                  426 |                   30.85
 Japan                |                 123 |              62 |                  1281 |                  658 |                   51.37
 Australia            |                 334 |             113 |                  1112 |                  336 |                   30.22
 Mexico               |                  84 |              56 |                  1059 |                  484 |                   45.70
 Turkey               |                  76 |              43 |                   972 |                  670 |                   68.93
 Indonesia            |                 145 |              63 |                   829 |                  220 |                   26.54
 Greece               |                  55 |              38 |                   787 |                  552 |                   70.14
 United Arab Emirates |                  17 |               8 |                   740 |                  731 |                   98.78
 Norway               |                  63 |              49 |                   643 |                  341 |                   53.03
 Thailand             |                  50 |              32 |                   604 |                  402 |                   66.56
(20 rows)

 destination_iata | min_legs | itinerary_count 
------------------+----------+-----------------
 FRA              |        1 |             132
 CDG              |        1 |             122
 AMS              |        1 |             120
 FCO              |        1 |             104
 ISL              |        1 |             101
 MUC              |        1 |              97
 DXB              |        1 |              92
 BCN              |        1 |              83
 ZRH              |        1 |              82
 MAD              |        1 |              82
 JFK              |        1 |              80
 BRU              |        1 |              79
 MXP              |        1 |              75
 MAN              |        1 |              74
 DOH              |        1 |              74
 VIE              |        1 |              73
 CPH              |        1 |              71
 EWR              |        1 |              67
 YYZ              |        1 |              67
 GVA              |        1 |              65
 SVO              |        1 |              65
 DUB              |        1 |              64
 DUS              |        1 |              63
 LIS              |        1 |              62
 PEK              |        1 |              60
 ARN              |        1 |              59
 ORD              |        1 |              59
 TXL              |        1 |              59
 AGP              |        1 |              58
 AUH              |        1 |              57
(30 rows)

 legs |        itinerary         
------+--------------------------
    2 | BOM -> AMM -> JFK
    2 | BOM -> AMS -> JFK
    2 | BOM -> AUH -> JFK
    2 | BOM -> BRU -> JFK
    2 | BOM -> CAI -> JFK
    2 | BOM -> CDG -> JFK
    2 | BOM -> DEL -> JFK
    2 | BOM -> DOH -> JFK
    2 | BOM -> DXB -> JFK
    2 | BOM -> FRA -> JFK
    2 | BOM -> HKG -> JFK
    2 | BOM -> ICN -> JFK
    2 | BOM -> ISL -> JFK
    2 | BOM -> JED -> JFK
    2 | BOM -> JNB -> JFK
    2 | BOM -> KWI -> JFK
    2 | BOM -> LHR -> JFK
    2 | BOM -> MUC -> JFK
    2 | BOM -> NRT -> JFK
    2 | BOM -> RUH -> JFK
    2 | BOM -> TLV -> JFK
    2 | BOM -> ZRH -> JFK
    3 | BOM -> ADD -> ACC -> JFK
    3 | BOM -> ADD -> CAI -> JFK
    3 | BOM -> ADD -> CDG -> JFK
(25 rows)

                                                         QUERY PLAN                                                          
-----------------------------------------------------------------------------------------------------------------------------
 Hash Right Anti Join  (cost=135.80..1243.43 rows=1240 width=36) (actual time=56.513..59.173 rows=5615.00 loops=1)
   Hash Cond: (r.airline_id = al.airline_id)
   Buffers: shared hit=728
   ->  Seq Scan on routes r  (cost=0.00..900.72 rows=25272 width=4) (actual time=0.049..13.692 rows=67663.00 loops=1)
         Buffers: shared hit=648
   ->  Hash  (cost=104.80..104.80 rows=2480 width=36) (actual time=4.758..4.761 rows=6162.00 loops=1)
         Buckets: 8192 (originally 4096)  Batches: 1 (originally 1)  Memory Usage: 390kB
         Buffers: shared hit=80
         ->  Seq Scan on airlines al  (cost=0.00..104.80 rows=2480 width=36) (actual time=0.018..1.920 rows=6162.00 loops=1)
               Buffers: shared hit=80
 Planning Time: 0.275 ms
 Execution Time: 59.948 ms
(12 rows)

 self_loop_routes | orphan_source_routes | orphan_dest_routes 
------------------+----------------------+--------------------
                1 |                  483 |                488
(1 row)

```
