# 01-Basics-and-Aggregations — Execution Results

- Engine: PostgreSQL 19.0
- Database: `mastering_sql_01`
- Loaded Rows (`nyc_listings`): 48,895
- Schema Load Time: 1152.54 ms
- Queries Total Wall Time: 1259.21 ms

```text
 total_listings | distinct_hosts | borough_count | neighbourhood_count | room_type_count | earliest_review_date | latest_review_date 
----------------+----------------+---------------+---------------------+-----------------+----------------------+--------------------
          48895 |          37457 |             5 |                 221 |               3 | 2011-03-28           | 2019-07-08
(1 row)

 null_listing_names | null_host_names | null_last_reviews | null_reviews_per_month 
--------------------+-----------------+-------------------+------------------------
                  0 |              21 |             10052 |                  10052
(1 row)

 min_price | avg_price | median_price | p95_price | max_price 
-----------+-----------+--------------+-----------+-----------
         0 |    152.72 |          106 |       355 |     10000
(1 row)

 neighbourhood_group |    room_type    
---------------------+-----------------
 Bronx               | Entire home/apt
 Bronx               | Private room
 Bronx               | Shared room
 Brooklyn            | Entire home/apt
 Brooklyn            | Private room
 Brooklyn            | Shared room
 Manhattan           | Entire home/apt
 Manhattan           | Private room
 Manhattan           | Shared room
 Queens              | Entire home/apt
 Queens              | Private room
 Queens              | Shared room
 Staten Island       | Entire home/apt
 Staten Island       | Private room
 Staten Island       | Shared room
(15 rows)

 listing_id |                    listing_name                    | neighbourhood_group |   neighbourhood   |    room_type    | price | minimum_nights | number_of_reviews 
------------+----------------------------------------------------+---------------------+-------------------+-----------------+-------+----------------+-------------------
   13894339 | Luxury 1 bedroom apt. -stunning Manhattan views    | Brooklyn            | Greenpoint        | Entire home/apt | 10000 |              5 |                 5
    7003697 | Furnished room in Astoria apartment                | Queens              | Astoria           | Private room    | 10000 |            100 |                 2
   22436899 | 1-BR Lincoln Center                                | Manhattan           | Upper West Side   | Entire home/apt | 10000 |             30 |                 0
    9528920 | Quiet, Clean, Lit @ LES & Chinatown                | Manhattan           | Lower East Side   | Private room    |  9999 |             99 |                 6
    4737930 | Spanish Harlem Apt                                 | Manhattan           | East Harlem       | Entire home/apt |  9999 |              5 |                 1
   31340283 | 2br - The Heart of NYC: Manhattans Lower East Side | Manhattan           | Lower East Side   | Entire home/apt |  9999 |             30 |                 0
   23377410 | Beautiful/Spacious 1 bed luxury flat-TriBeCa/Soho  | Manhattan           | Tribeca           | Entire home/apt |  8500 |             30 |                 2
    2953058 | Film Location                                      | Brooklyn            | Clinton Hill      | Entire home/apt |  8000 |              1 |                 1
   22779726 | East 72nd Townhouse by (Hidden by Airbnb)          | Manhattan           | Upper East Side   | Entire home/apt |  7703 |              1 |                 0
   34895693 | Gem of east Flatbush                               | Brooklyn            | East Flatbush     | Private room    |  7500 |              1 |                 8
   33007610 | 70' Luxury MotorYacht on the Hudson                | Manhattan           | Battery Park City | Entire home/apt |  7500 |              1 |                 0
   33998396 | 3000 sq ft daylight photo studio                   | Manhattan           | Chelsea           | Entire home/apt |  6800 |              1 |                 0
    2271504 | SUPER BOWL Brooklyn Duplex Apt!!                   | Brooklyn            | Clinton Hill      | Entire home/apt |  6500 |              1 |                 0
   29547314 | Apartment New York                                +| Manhattan           | Upper West Side   | Private room    |  6500 |             30 |                 0
            | Hell’s Kitchens                                    |                     |                   |                 |       |                | 
   36056808 | Luxury TriBeCa Apartment at an amazing price       | Manhattan           | Tribeca           | Entire home/apt |  6500 |            180 |                 0
(15 rows)

 listing_id |                    listing_name                    |  neighbourhood  | price | minimum_nights | availability_365 | number_of_reviews 
------------+----------------------------------------------------+-----------------+-------+----------------+------------------+-------------------
     126443 | ☆Massive DUPLEX☆ 2BR & 2BTH East Village 9+ Guests | East Village    |   189 |              2 |              201 |               403
     593292 | Penthouse Studio East 50s Terrace                  | Murray Hill     |   165 |              1 |              185 |               321
    1399448 | ★HUGE beautiful E. Villager 2nd Av★                | East Village    |   260 |              1 |              253 |               320
     260765 | NewYork Modern Pre-War LoftStudio                  | Upper East Side |   189 |              2 |              206 |               314
    3799598 | ★Unique two bedroom on 2nd Avenue★                 | East Village    |   260 |              1 |              232 |               299
     328693 | Spacious Manhattan Apartment near Central Park     | Upper West Side |   179 |              3 |              205 |               297
    9594995 | Beautiful private 1BR apt in Harlem                | Harlem          |   150 |              1 |              198 |               287
      75635 | Bright Cozy Chinatown Studio Apt.                  | Lower East Side |   150 |              3 |              191 |               286
    8615062 | WEST VILLAGE CHARM - BEST LOCATION!                | West Village    |   239 |              1 |              305 |               272
    9737840 | 2 Bedrooms & 2 Bathrooms Apt in Hell's Kitchen     | Hell's Kitchen  |   300 |              1 |              261 |               268
     347865 | ARTY 2 BED EAST VILLAGE GEM                        | East Village    |   189 |              3 |              355 |               265
    1937325 | 2Br East Village VERY Spacious Apt.                | East Village    |   295 |              1 |              245 |               261
    1793091 | Private  Studio Museum Block UWS                   | Upper West Side |   175 |              3 |              235 |               258
    2255549 | New Studio in Heart of Chelsea                     | Chelsea         |   221 |              2 |              256 |               252
     411336 | "Simple Perfect Soho"                              | Nolita          |   225 |              2 |              252 |               244
    4598265 | Hamilton Hts Beauty, Manhattan 1 BR                | Harlem          |   155 |              1 |              238 |               242
     246938 | Scandinavian-apt for up to 5. LES                  | Lower East Side |   154 |              1 |              246 |               238
     470090 | Studio Apt. Lower East - Manhattan                 | Lower East Side |   210 |              1 |              319 |               230
     161996 | Manhattan Penthouse-Max.12 guests                  | Harlem          |   295 |              3 |              247 |               227
      57874 | The Brownstone-Luxury 1 Bd Apt/NYC                 | Harlem          |   155 |              3 |              232 |               222
    1954450 | Spacious Sunny Designer 1 Bedroom in East Village  | East Village    |   150 |              2 |              215 |               221
     746088 | Little Italy gem Center of it all!                 | Little Italy    |   199 |              3 |              212 |               219
     568743 | ☆ 2BR East Village ☆ Sleeps 5 | BEST LOCATION ☆    | East Village    |   151 |              2 |              256 |               214
    5300082 | CLEAN AND STYLISH EAST VILLAGE PAD                 | East Village    |   160 |              1 |              265 |               210
     941642 | HELL'S KITCHEN STUDIO for 2 or 3                   | Hell's Kitchen  |   179 |              3 |              202 |               209
(25 rows)

 listing_id |                         listing_name                          | neighbourhood_group |       neighbourhood       |    room_type    | price | number_of_reviews 
------------+---------------------------------------------------------------+---------------------+---------------------------+-----------------+-------+-------------------
    3474320 | Private brownstone studio Brooklyn                            | Brooklyn            | Park Slope                | Entire home/apt |   160 |               488
    4241028 | Private Studio Apartment                                      | Queens              | Jamaica                   | Entire home/apt |    89 |               352
     322037 | Luxury Williamsburg, Brooklyn LOFT                            | Brooklyn            | Williamsburg              | Entire home/apt |   325 |               320
     769448 | Bedford Loft, Williamsburg Prime                              | Brooklyn            | Williamsburg              | Entire home/apt |   312 |               302
     690553 | Modern Lofted Williamsburg 3bd                                | Brooklyn            | Williamsburg              | Entire home/apt |   198 |               294
      64107 | BROOKLYN  STUDIO APARTMENT                                    | Brooklyn            | Crown Heights             | Private room    |   100 |               279
     742795 | Spacious Heart of Ft. Greene Studio                           | Brooklyn            | Fort Greene               | Entire home/apt |   100 |               273
     404502 | ARTIST LOFT+OFFICE in PRIME WILLIAMSBURG!                     | Brooklyn            | Williamsburg              | Private room    |   123 |               269
   21366188 | Studio apartment near JFK airport /Free parking               | Queens              | Jamaica                   | Entire home/apt |    96 |               259
    3869779 | Loft in Bushwick/East Williamsburg                            | Brooklyn            | Bushwick                  | Entire home/apt |   150 |               254
    5735314 | Large, sunny, private studio Apt 2R                           | Brooklyn            | Greenpoint                | Entire home/apt |   135 |               249
    5892693 | Large, sunny, private studio Apt 2F                           | Brooklyn            | Greenpoint                | Entire home/apt |   110 |               248
     251262 | Prime Williamsburg Loft off Bedford                           | Brooklyn            | Williamsburg              | Private room    |   129 |               241
     173151 | spacious studio                                               | Brooklyn            | Greenpoint                | Private room    |    91 |               241
     286662 | Charming Brooklyn Studio                                      | Brooklyn            | Crown Heights             | Entire home/apt |   110 |               238
    5715049 | Park Block Studio                                             | Brooklyn            | Park Slope                | Entire home/apt |   181 |               238
    6796530 | Stay in our wonderful loft!                                   | Brooklyn            | Gowanus                   | Private room    |    98 |               238
    2148025 | Bed & Bagel~a charming 3 bedroom loft                         | Brooklyn            | Bushwick                  | Entire home/apt |   225 |               233
    7929441 | Beautiful Loft w/ Waterfront View!                            | Brooklyn            | Williamsburg              | Private room    |   105 |               232
    5736925 | Park Slope center Garden Studio                               | Brooklyn            | Park Slope                | Entire home/apt |   140 |               232
      83243 | Brooklyn Cove Studio Apt w/ Garden!!                          | Brooklyn            | Bushwick                  | Entire home/apt |    65 |               228
     211078 | Greenpoint Waterfront Loft                                    | Brooklyn            | Greenpoint                | Entire home/apt |   185 |               228
    6717053 | Lovely Studio in Flushing/kew Garde                           | Queens              | Flushing                  | Private room    |    68 |               222
    8907184 | Williamsburg 3 Bedroom Loft                                   | Brooklyn            | Williamsburg              | Entire home/apt |   259 |               222
    4957358 | A Romantic Loft plus terrace  Heart of Brooklyn               | Brooklyn            | Bedford-Stuyvesant        | Entire home/apt |   145 |               222
    1403129 | Penthouse Designer Loft Brooklyn                              | Brooklyn            | Sunset Park               | Entire home/apt |   195 |               220
   16619241 | Cozy Studio Apartment in Queens, NY                           | Queens              | Springfield Gardens       | Private room    |    89 |               220
    1865336 | Private bedroom in awesome loft apt                           | Brooklyn            | Williamsburg              | Private room    |    88 |               220
      89621 | WONDERFUL, COMFORTABLE STUDIO                                 | Brooklyn            | Bedford-Stuyvesant        | Entire home/apt |    90 |               218
     256369 | Alchemy BnB - room in artist loft                             | Brooklyn            | Cobble Hill               | Private room    |    98 |               216
    3325617 | LEGAL studio in Queens                                        | Queens              | Woodside                  | Entire home/apt |   105 |               216
   17255880 | Modern Rooftop Loft W/ Private Ensuite & Cityviews            | Brooklyn            | Crown Heights             | Private room    |    75 |               213
    6438456 | Private! entire studio, own entrance, private bath            | Brooklyn            | Bushwick                  | Entire home/apt |    85 |               208
    9740010 | PRIVATE STUDIO: L TRAIN WATERFRONT                            | Brooklyn            | Williamsburg              | Entire home/apt |   146 |               208
     419373 | Stylish Loft w/Lovely Backyard                                | Brooklyn            | Bedford-Stuyvesant        | Entire home/apt |    90 |               206
    2310594 | Studio Apt. in East Williamsburg                              | Brooklyn            | Williamsburg              | Entire home/apt |    95 |               204
    4137979 | Williamsburg/Greenpoint Studio                                | Brooklyn            | Greenpoint                | Entire home/apt |   125 |               204
    3811639 | Beautiful sun-filled Loft BROOKLYN                            | Brooklyn            | Bushwick                  | Entire home/apt |   150 |               203
   11227558 | Amazing Two-Floor Artist Loft!                                | Brooklyn            | Williamsburg              | Entire home/apt |   171 |               201
    5397157 | Private studio by McCarren Park!                              | Brooklyn            | Greenpoint                | Private room    |    94 |               199
   11737524 | Sunny studio in Greenpoint                                    | Brooklyn            | Greenpoint                | Private room    |    89 |               199
      74680 | One Bedroom Mini studio - Free WIFI                           | Queens              | Astoria                   | Entire home/apt |   115 |               198
       9782 | Loft in Williamsburg Area w/ Roof                             | Brooklyn            | Greenpoint                | Private room    |    55 |               197
    4225569 | Lovely Astoria Studio-close to NYC!                           | Queens              | Astoria                   | Entire home/apt |    96 |               196
    1494527 | Huge Loft In South Williamsburg                               | Brooklyn            | Williamsburg              | Entire home/apt |   275 |               195
   15481609 | Huge Loft Size Room with Private Bath in Hip Area!            | Brooklyn            | Bedford-Stuyvesant        | Private room    |    65 |               194
      30031 | NYC artists’ loft with roof deck                              | Brooklyn            | Greenpoint                | Private room    |    50 |               193
      44161 | Light+Open+Airy+Rustic+Modern Loft                            | Brooklyn            | Williamsburg              | Entire home/apt |   150 |               193
    4430808 | Studio-Private Entrance /Bath/Kitchen Near JFK                | Queens              | Jamaica Estates           | Entire home/apt |    64 |               192
   14594441 | Excellent Studio Space                                        | Brooklyn            | Williamsburg              | Entire home/apt |    99 |               187
     187566 | Historic Brooklyn Studio Apartment                            | Brooklyn            | Bedford-Stuyvesant        | Entire home/apt |    99 |               187
    9152795 | Studio Bedroom Apt in Williamsburg                            | Brooklyn            | Williamsburg              | Entire home/apt |   120 |               184
    6764316 | GIANT LOFT IN DUMBO -- BY BROOKLYN BRIDGE PARK                | Brooklyn            | DUMBO                     | Private room    |   125 |               181
     635282 | Huge factory loft, prime location                             | Brooklyn            | Williamsburg              | Entire home/apt |   165 |               179
    6457367 | Studio Apt With Backyard                                      | Brooklyn            | Clinton Hill              | Entire home/apt |   110 |               179
   17294950 | A Room with a View at The Funky Loft                          | Brooklyn            | Bushwick                  | Private room    |    80 |               179
   16224040 | Romantic Rooftop Studio with 360 Brooklyn views!              | Brooklyn            | Gowanus                   | Entire home/apt |   150 |               179
    1948494 | Amazing 550 Sq Ft Studio Apartment.                           | Brooklyn            | East Flatbush             | Entire home/apt |    97 |               177
   12173205 | Private Room in Gorgeous Loft!  (no cleaning fee)             | Queens              | Ridgewood                 | Private room    |    80 |               177
    3369100 | Park Slope Studio Apartment                                   | Brooklyn            | Park Slope                | Entire home/apt |   175 |               176
    7158408 | Warehouse loft apartment                                      | Brooklyn            | Bedford-Stuyvesant        | Entire home/apt |   135 |               174
   17311213 | Backpackers Dream for 1 at The Funky Loft                     | Brooklyn            | Bushwick                  | Private room    |    70 |               174
   17941851 | Tropical Getaway in Brooklyn at The Funky Loft                | Brooklyn            | Bushwick                  | Private room    |    80 |               172
    8033609 | Studio Apartment with King Bed                                | Brooklyn            | Gowanus                   | Private room    |   119 |               171
   10725897 | Sunny, Arty East Williamsburg Loft                            | Brooklyn            | Williamsburg              | Private room    |    45 |               169
   13192097 | Fab Studio Apt Nr Barclays Centre Off Road Parking            | Brooklyn            | Prospect Heights          | Entire home/apt |   136 |               169
     850338 | Authentic Luxury Designed Loft                                | Brooklyn            | Williamsburg              | Entire home/apt |   145 |               166
   14372031 | Williamsburg Loft w Large Private Bedroom & Bath              | Brooklyn            | Williamsburg              | Private room    |    80 |               166
    1981590 | Loft 15 - 20 minutes to Manhattan                             | Brooklyn            | Bushwick                  | Entire home/apt |   135 |               164
    1073832 | Designer Studio Apt in Red Hook                               | Brooklyn            | Red Hook                  | Entire home/apt |   125 |               162
    2136293 | Studio Apartment Near Express Subway to Manhattan             | Queens              | Richmond Hill             | Entire home/apt |    65 |               162
   12210448 | 2 Bed Private Room + Private Bath in Lovely Loft!             | Queens              | Ridgewood                 | Private room    |   120 |               162
   14967994 | Seaview Studio in  Brooklyn New york.                         | Brooklyn            | Canarsie                  | Entire home/apt |   100 |               161
     322604 | Artist Loft-McCarren Park-Williamsburg-BrooklynNYC            | Brooklyn            | Williamsburg              | Private room    |    95 |               160
     521672 | Luxury Loft in Creative & Fun Apt                             | Brooklyn            | Williamsburg              | Private room    |    89 |               160
    3324203 | Spacious Studio in my new smart house                         | Queens              | Middle Village            | Entire home/apt |    99 |               160
    7563493 | Small Studio Private Suite by the Park近公園新小套房,鬧中取靜 | Queens              | Flushing                  | Private room    |    65 |               158
   14713599 | Williamsburg Dream Loft                                       | Brooklyn            | Williamsburg              | Private room    |   120 |               157
   15024645 | Huge Historic Brooklyn Loft Minutes From Manhattan            | Brooklyn            | Williamsburg              | Entire home/apt |   259 |               157
      36133 | Classic Artist Loft Williamsburg                              | Brooklyn            | Williamsburg              | Private room    |   125 |               155
     449034 | Spacious Loft 5 min to Union Square                           | Brooklyn            | Williamsburg              | Private room    |    90 |               155
     470709 | Spacious sunny LOFT - best location                           | Brooklyn            | Williamsburg              | Entire home/apt |   165 |               154
    7204443 | Peaceful Room in Dumbo Art Loft                               | Brooklyn            | DUMBO                     | Private room    |   125 |               152
    3248671 | Private Room in Artist's Loft                                 | Brooklyn            | Williamsburg              | Private room    |    65 |               152
   14234561 | Newly renovated studio in hip Bushwick near subway            | Brooklyn            | Bushwick                  | Entire home/apt |   100 |               152
     747344 | Stunning views! 3 separate bedrooms, L train Loft             | Brooklyn            | Williamsburg              | Entire home/apt |   220 |               151
    8843995 | Charming and Artsy Studio Apartment                           | Brooklyn            | Bedford-Stuyvesant        | Entire home/apt |   100 |               151
    8045552 | A Gem Studio Apartment                                       +| Queens              | Astoria                   | Entire home/apt |    87 |               151
            | Astoria,NYC                                                   |                     |                           |                 |       | 
    6836485 | Lovely and quiet garden studio                                | Brooklyn            | Flatbush                  | Entire home/apt |    70 |               150
    4956293 | South Slope Pied-A-Terre Studio                               | Brooklyn            | South Slope               | Entire home/apt |   120 |               149
       6848 | Only 2 stops to Manhattan studio                              | Brooklyn            | Williamsburg              | Entire home/apt |   140 |               148
      16595 | *HAVEN LOFT - Entire Floor - Six Windows - Bricks*            | Brooklyn            | Williamsburg              | Entire home/apt |   275 |               148
   18565752 | "WELCOME TO BROOKLYN" PARK SIDE VIEW STUDIO APT               | Brooklyn            | Bedford-Stuyvesant        | Entire home/apt |   109 |               148
    1245479 | Private Room In a Modern Loft                                 | Brooklyn            | Williamsburg              | Private room    |    99 |               148
    1479731 | Master Bedroom in Modern Loft Apt.                            | Brooklyn            | Crown Heights             | Private room    |    89 |               147
    8173434 | LOFT2bdrm apt near metro20min to Manhattan/wall st            | Brooklyn            | Bedford-Stuyvesant        | Entire home/apt |   239 |               147
   13077370 | Modern Private Studio -20 min to Manhattan                    | Queens              | Elmhurst                  | Entire home/apt |    89 |               146
   20968166 | Shay's Place #2 ( Studio Apt. ) 5 mins from JFK               | Queens              | Springfield Gardens       | Entire home/apt |    90 |               146
   15772447 | Big Sunny Room in Huge DUMBO Loft                             | Brooklyn            | DUMBO                     | Private room    |   105 |               146
   18625919 | Cozy Studio Apartment with Spacious Backyard!                 | Brooklyn            | East New York             | Entire home/apt |    99 |               145
    1351217 | English Basement Studio Apartment / private entry             | Brooklyn            | Bedford-Stuyvesant        | Entire home/apt |    98 |               144
   14707648 | Surfside Studio                                               | Queens              | Rockaway Beach            | Entire home/apt |   150 |               144
    5934255 | Artist loft in prime WILLIAMSBURG, art everywhere!            | Brooklyn            | Williamsburg              | Private room    |   132 |               143
   13952319 | Cosy Studio with a backyard in Forest Hills                   | Queens              | Forest Hills              | Entire home/apt |    99 |               143
    1624665 | Bushwick Biodome Loft, Fun & Unique, Great View!              | Brooklyn            | Williamsburg              | Private room    |    65 |               142
    1782667 | Bushwick Artist Loft - Cozy Room                              | Brooklyn            | Bushwick                  | Private room    |    69 |               142
    3760029 | Charming studio for rent in Astoria                           | Queens              | Astoria                   | Entire home/apt |   100 |               141
    6269517 | Tailored Studio in Williamsburg BK                            | Brooklyn            | Williamsburg              | Entire home/apt |   150 |               139
      15338 | Room in Greenpoint Loft w/ Roof                               | Brooklyn            | Greenpoint                | Private room    |    49 |               138
   12233692 | Modern Room in a Duplex Loft                                  | Brooklyn            | Crown Heights             | Private room    |    60 |               136
   12422277 | Spacious Studio w/ Patio- Ft Greene                           | Brooklyn            | Fort Greene               | Entire home/apt |   169 |               136
    1851926 | Studio in the Family Brownstone                               | Brooklyn            | Bedford-Stuyvesant        | Entire home/apt |    95 |               134
   10573225 | Charming Spacious Park Slope Studio                           | Brooklyn            | South Slope               | Entire home/apt |   135 |               134
   14030375 | Vanilla Tea - Cozy Studio Hideaway in Bed Stuy #5             | Brooklyn            | Bedford-Stuyvesant        | Private room    |    68 |               134
   18079072 | Huge, Sunny Loft in Williamsburg, Near Waterfront             | Brooklyn            | Williamsburg              | Entire home/apt |   175 |               134
    3495854 | Studio loft - Williamsburg/Bushwick                           | Brooklyn            | Williamsburg              | Entire home/apt |   140 |               133
   15083823 | Artists rustic 2 Room studio  in Red Hook                     | Brooklyn            | Red Hook                  | Entire home/apt |    85 |               132
    2135489 | Charming Studio in Brooklyn                                   | Brooklyn            | Carroll Gardens           | Entire home/apt |   170 |               131
    4134035 | Sunny Studio in Brooklyn                                      | Brooklyn            | Downtown Brooklyn         | Entire home/apt |   140 |               131
   13114237 | Charming Sunny Designer Loft 1 stop to Manhattan              | Brooklyn            | Greenpoint                | Private room    |    81 |               131
   19590061 | Artist's X-Large 2 Bedroom Loft w/King Bed.                   | Brooklyn            | Williamsburg              | Entire home/apt |   264 |               130
    2071446 | Inspiring spacious loft space                                 | Brooklyn            | Williamsburg              | Private room    |    94 |               129
   11020841 | Sage - Charming 2 Room Studio #7                              | Brooklyn            | Bedford-Stuyvesant        | Private room    |    75 |               129
    4240861 | Small Private Studio!                                         | Brooklyn            | Bushwick                  | Private room    |    80 |               129
   21201777 | Stunning factory loft in the heart of Williamsburg            | Brooklyn            | Williamsburg              | Entire home/apt |   380 |               128
   15802947 | Boerum Hill Charming Studio                                   | Brooklyn            | Boerum Hill               | Entire home/apt |   160 |               127
    9555648 | 15 Minutes from Central Park - Studio apartment               | Queens              | Ditmars Steinway          | Entire home/apt |   103 |               126
   13101855 | Garden level studio w/backyard                                | Brooklyn            | Flatlands                 | Entire home/apt |    90 |               125
     250259 | Pre-War Williamsburg Loft                                     | Brooklyn            | Williamsburg              | Entire home/apt |   295 |               125
    1560408 | Airy Designer Loft in Williamsburg                            | Brooklyn            | Williamsburg              | Entire home/apt |   280 |               124
   10538353 | Beautiful designer studio on 1st                              | Brooklyn            | Park Slope                | Entire home/apt |   154 |               123
    2134047 | Artistic Studio Apartment                                     | Brooklyn            | Bedford-Stuyvesant        | Entire home/apt |    85 |               122
   15833471 | Huge Brooklyn Backyard Studio w/ King size bed                | Brooklyn            | Bedford-Stuyvesant        | Entire home/apt |   142 |               122
   16731782 | Private, Windsor Terrace Studio                               | Brooklyn            | Windsor Terrace           | Entire home/apt |    98 |               122
    9271742 | Spacious Private Ground Floor Studio Apt.                     | Brooklyn            | Bedford-Stuyvesant        | Entire home/apt |   110 |               122
    7851219 | - A - Cozy Secure Private Room  in a Shared Loft              | Brooklyn            | Williamsburg              | Private room    |    60 |               121
    9578325 | Lovely, Cozy Loft Carroll Gardens                             | Brooklyn            | Gowanus                   | Entire home/apt |   129 |               120
    3143596 | Open Loft in Historic Townhome - Near Metro & Food            | Brooklyn            | Bedford-Stuyvesant        | Entire home/apt |   145 |               119
    5051597 | Restored 1910 Brooklyn Loft Suite                             | Brooklyn            | Bushwick                  | Entire home/apt |   150 |               119
    6179073 | Mini Studio in NY city safest area                            | Brooklyn            | Manhattan Beach           | Private room    |    45 |               118
     944755 | STUDIO APT 1. IN PROSPECT LEFFERTS GARDENS                    | Brooklyn            | Prospect-Lefferts Gardens | Entire home/apt |   100 |               117
   17014341 | Spacious Studio in E Flatbush                                 | Brooklyn            | East Flatbush             | Entire home/apt |    91 |               117
   13175725 | Big Studio apt- Legal NY rental                               | Brooklyn            | East Flatbush             | Entire home/apt |    85 |               117
    1098863 | Great Bushwick Studio Apartment                               | Brooklyn            | Bushwick                  | Entire home/apt |   125 |               116
   17339881 | Brownstone Studio                                             | Brooklyn            | Bedford-Stuyvesant        | Entire home/apt |   110 |               116
    1330056 | Spacious Loft 5 min to Union Square                           | Brooklyn            | Williamsburg              | Private room    |    90 |               115
   20566445 | Amazing Backyard Studio (Williamsburg)                        | Brooklyn            | Williamsburg              | Entire home/apt |   139 |               115
    6576336 | Large Private Studio Newly Renevated                          | Queens              | Ozone Park                | Private room    |    70 |               114
   14028586 | Perfect Luxury Studio in DUMBO                                | Brooklyn            | Vinegar Hill              | Entire home/apt |   175 |               114
   20224936 | Super Cute Studio in Heart of Greenpoint                      | Brooklyn            | Greenpoint                | Entire home/apt |    99 |               114
    8635762 | Studio Close To LIJ, JFK.Private Entry,欢迎中国朋友来住       | Queens              | Queens Village            | Entire home/apt |    59 |               113
   14611399 | Lovely studio                                                 | Brooklyn            | Bedford-Stuyvesant        | Entire home/apt |    85 |               113
   18148158 | Spacious Bright and Modern Studio                             | Brooklyn            | Bushwick                  | Entire home/apt |    95 |               113
   13757434 | PRIVATE LARGE STUDIO FOR YOU, PLUS!                           | Brooklyn            | Bedford-Stuyvesant        | Entire home/apt |    90 |               113
   17778366 | Shang Ri La Studio                                            | Queens              | Rockaway Beach            | Entire home/apt |   120 |               113
   20271739 | Charming Luxury Loft near Barclay & Green Building            | Brooklyn            | Gowanus                   | Entire home/apt |   225 |               113
   14394217 | Beautiful studio apartment in Sunnyside                       | Queens              | Sunnyside                 | Entire home/apt |   130 |               111
   29489893 | Beautiful furnished private studio with backyard              | Queens              | Jamaica                   | Entire home/apt |    20 |               111
   18729143 | Private Bedroom in Trendy Williamsburg Loft                   | Brooklyn            | Williamsburg              | Private room    |    52 |               111
   10279086 | The Mahogany Suite(Private Studio Apartment)                  | Brooklyn            | Crown Heights             | Entire home/apt |    99 |               110
   22214395 | Spacious Studio In Queens                                     | Queens              | Rego Park                 | Entire home/apt |    59 |               110
   17141413 | Cozy studio close to train and shopping avenue!!!             | Queens              | Ridgewood                 | Entire home/apt |    90 |               109
    2249464 | Full of Light Studio Apartment close to Subway                | Brooklyn            | Prospect-Lefferts Gardens | Entire home/apt |    80 |               109
     543792 | Studio Apartment Bushwick/Ridgewood                           | Queens              | Ridgewood                 | Entire home/apt |   110 |               107
    4775547 | Private Studio On Roof, Private bath + Deck                   | Brooklyn            | Bushwick                  | Private room    |    90 |               107
    7873655 | - G - Cozy Secure Private Room in a Shared Loft               | Brooklyn            | Williamsburg              | Private room    |    60 |               107
      68765 | Designer 2.5 BR Loft in Carroll Gardens by Subway             | Brooklyn            | Carroll Gardens           | Entire home/apt |   250 |               106
     434792 | 1 br. studio duplex,  Park Slope/Gowanus, Brooklyn            | Brooklyn            | Gowanus                   | Entire home/apt |   138 |               106
    8192443 | - J - Cozy Secure Private Room in a Shared Loft               | Brooklyn            | Williamsburg              | Private room    |    60 |               106
   10637554 | Private Studio: Landmark Dt (Smart TV/Wifi/Cable)             | Brooklyn            | Flatbush                  | Entire home/apt |    98 |               106
   17986678 | NYC Penthouse Open Loft Bedroom & Patio w/ Skyline            | Brooklyn            | Crown Heights             | Private room    |    85 |               106
    4178851 | Lofty Living: Heart of Williamsburg                           | Brooklyn            | Williamsburg              | Entire home/apt |   380 |               105
   19802994 | Entire Loft with Private Bath in Queens                       | Queens              | Flushing                  | Entire home/apt |    89 |               105
    2664975 | Cute Studio in Bushwick BK, NYC                               | Brooklyn            | Bushwick                  | Entire home/apt |   100 |               104
    5978999 | Clean Loft Bed 17min from Manhattan                           | Brooklyn            | Bedford-Stuyvesant        | Private room    |    57 |               104
   17669480 | Sunny Brownstone Studio in BedStuy Brooklyn                   | Brooklyn            | Bedford-Stuyvesant        | Entire home/apt |   125 |               104
     153405 | Greenpoint Spacious Loft                                      | Brooklyn            | Greenpoint                | Entire home/apt |   125 |               104
     918239 | Cozy bedroom in Artist Loft                                   | Brooklyn            | Williamsburg              | Private room    |    56 |               103
    4453484 | Prime Artist Loft &  Exposed Brick                            | Brooklyn            | Williamsburg              | Entire home/apt |   250 |               103
   14176286 | Unique Cozy Designer Loft 1 stop to Manhattan                 | Brooklyn            | Greenpoint                | Private room    |    67 |               103
   16599323 | Studio loft, Cosy and charming with rooftop view              | Brooklyn            | Bushwick                  | Entire home/apt |   125 |               103
   20794628 | Williamsburg-Greenpoint Loft                                  | Brooklyn            | Greenpoint                | Entire home/apt |   210 |               103
   15356673 | WILLIAMSBURG AUTHENTIC ARTIST LOFT                            | Brooklyn            | Williamsburg              | Private room    |   110 |               102
    6104187 | Cute Studio close to subway for monthly rental                | Brooklyn            | Crown Heights             | Entire home/apt |    75 |               101
   21203987 | Beautiful & Spacious Private Brooklyn Loft                    | Brooklyn            | Bedford-Stuyvesant        | Entire home/apt |   133 |               101
   13514115 | Bushwick Artist Loft - Zen Tree House Room                    | Brooklyn            | Bushwick                  | Private room    |    65 |               101
    8662518 | Beautiful Brooklyn Basement Studio                            | Brooklyn            | Bay Ridge                 | Entire home/apt |    89 |               101
    2019755 | Front Studio in Loft Apartment - Steiner Studios              | Brooklyn            | Clinton Hill              | Entire home/apt |   100 |               100
(188 rows)

 neighbourhood_group | unreviewed_listings 
---------------------+---------------------
 Manhattan           |                5029
 Brooklyn            |                3657
 Queens              |                1092
 Bronx               |                 215
 Staten Island       |                  59
(5 rows)

 neighbourhood_group | total_listings | avg_price | median_price | min_price | max_price | total_reviews | avg_availability_days 
---------------------+----------------+-----------+--------------+-----------+-----------+---------------+-----------------------
 Manhattan           |          21661 |    196.88 |          150 |         0 |     10000 |        454569 |                 112.0
 Brooklyn            |          20104 |    124.38 |           90 |         0 |     10000 |        486574 |                 100.2
 Queens              |           5666 |     99.52 |           75 |        10 |     10000 |        156950 |                 144.5
 Bronx               |           1091 |     87.50 |           65 |         0 |      2500 |         28371 |                 165.8
 Staten Island       |            373 |    114.81 |           75 |        13 |      5000 |         11541 |                 199.7
(5 rows)

 neighbourhood_group |    room_type    | listing_count | avg_price | avg_min_nights | avg_reviews_per_month 
---------------------+-----------------+---------------+-----------+----------------+-----------------------
 Bronx               | Private room    |           652 |     66.79 |            3.9 |                  1.64
 Bronx               | Entire home/apt |           379 |    127.51 |            6.0 |                  2.24
 Bronx               | Shared room     |            60 |     59.80 |            3.4 |                  1.35
 Brooklyn            | Private room    |         10132 |     76.50 |            5.5 |                  1.26
 Brooklyn            | Entire home/apt |          9559 |    178.33 |            6.5 |                  1.32
 Brooklyn            | Shared room     |           413 |     50.53 |            7.8 |                  1.07
 Manhattan           | Entire home/apt |         13199 |    249.24 |           10.5 |                  1.14
 Manhattan           | Private room    |          7982 |    116.78 |            5.4 |                  1.45
 Manhattan           | Shared room     |           480 |     88.98 |            6.8 |                  1.79
 Queens              | Private room    |          3372 |     71.76 |            5.1 |                  1.95
 Queens              | Entire home/apt |          2096 |    147.05 |            5.4 |                  1.97
 Queens              | Shared room     |           198 |     69.02 |            4.2 |                  1.52
 Staten Island       | Private room    |           188 |     62.29 |            3.6 |                  1.70
 Staten Island       | Entire home/apt |           176 |    173.85 |            6.2 |                  2.07
 Staten Island       | Shared room     |             9 |     57.44 |            2.3 |                  1.33
(15 rows)

 neighbourhood_group |   neighbourhood    | listing_count | avg_price | median_price 
---------------------+--------------------+---------------+-----------+--------------
 Manhattan           | SoHo               |           358 |    287.10 |          199
 Manhattan           | Midtown            |          1545 |    282.72 |          210
 Manhattan           | West Village       |           768 |    267.68 |          200
 Manhattan           | Greenwich Village  |           392 |    263.41 |        197.5
 Manhattan           | Chelsea            |          1113 |    249.74 |          199
 Manhattan           | Theater District   |           288 |    248.01 |          190
 Manhattan           | Nolita             |           253 |    230.14 |          179
 Manhattan           | Financial District |           744 |    225.49 |          200
 Manhattan           | Gramercy           |           338 |    222.75 |          165
 Manhattan           | Murray Hill        |           485 |    220.96 |          190
 Manhattan           | Upper West Side    |          1971 |    210.92 |          150
 Manhattan           | Hell's Kitchen     |          1958 |    204.79 |          168
 Manhattan           | Kips Bay           |           470 |    202.41 |          152
 Manhattan           | Upper East Side    |          1798 |    188.95 |          149
 Manhattan           | Lower East Side    |           911 |    186.31 |          139
 Manhattan           | East Village       |          1853 |    186.08 |          150
 Brooklyn            | Clinton Hill       |           572 |    181.89 |          120
 Brooklyn            | Park Slope         |           506 |    176.31 |          145
 Brooklyn            | Carroll Gardens    |           233 |    175.91 |          150
 Brooklyn            | Prospect Heights   |           357 |    173.37 |          124
 Manhattan           | Chinatown          |           368 |    161.50 |          129
 Brooklyn            | Gowanus            |           247 |    158.80 |          129
 Brooklyn            | Fort Greene        |           489 |    151.37 |          130
(23 rows)

  host_id  |           host_name            | listing_count | avg_price | total_reviews | avg_reviews_per_month 
-----------+--------------------------------+---------------+-----------+---------------+-----------------------
 219517861 | Sonder (NYC)                   |           327 |    253.20 |          1281 |                  1.92
 119669058 | Melissa                        |            34 |     52.56 |           498 |                  1.33
 238321374 | Eyal                           |            32 |     59.94 |            11 |                  1.01
 224414117 | Gabriel                        |            30 |    213.13 |           403 |                  2.11
 252604696 | Erin                           |            20 |    173.00 |            17 |                  1.13
 159091490 | Melissa                        |            17 |    130.76 |           382 |                  1.20
 201015598 | Anchor                         |            17 |     30.59 |           311 |                  2.02
   6885157 | Randy                          |            15 |     56.73 |          1346 |                  1.68
 260639745 | Manhattan At Times Square      |            15 |    126.67 |            14 |                  2.80
 260425153 | Park Lane                      |            14 |    410.71 |             8 |                  1.49
    344035 | Brooklyn&   Breakfast    -Len- |            13 |     74.62 |          2205 |                  4.31
 211549023 | Studioplus                     |            13 |    256.92 |           131 |                  1.77
 244817841 | Aminul                         |            13 |     37.46 |            60 |                  1.71
  16677326 | Alex And Zeena                 |            12 |     85.00 |          1355 |                  3.29
  17555570 | Yan                            |            12 |     57.50 |           828 |                  3.41
  65809485 | Shirley                        |            12 |     47.92 |           752 |                  1.72
 137274917 | David                          |            12 |    110.00 |           607 |                  5.24
 100238132 | Michael                        |            12 |    321.50 |           224 |                  1.33
 175730239 | Baboucarr                      |            12 |     37.33 |            12 |                  1.71
  35524316 | Yasu & Akiko                   |            11 |    186.82 |          1971 |                  3.67
  14898658 | Chadanut                       |            11 |     43.91 |           622 |                  1.80
 220229838 | Chamber Hotel                  |            11 |    404.00 |             6 |                  2.00
   7831209 | Bobi                           |            10 |     52.90 |           970 |                  2.56
  22384027 | Shahana                        |            10 |     39.00 |           902 |                  1.93
 120767920 | Jimmy &Cindy                   |            10 |     62.00 |           694 |                  2.91
  23878336 | Armando                        |            10 |     91.60 |           362 |                  3.12
 154258141 | Elsie                          |            10 |     60.50 |           318 |                  2.04
 192951036 | Jasmine                        |            10 |    184.50 |           214 |                  2.33
 259796664 | Santi                          |            10 |    171.00 |            77 |                  4.51
 226339724 | David And Annette              |            10 |     45.50 |            46 |                  1.59
 263053182 | Fmny                           |            10 |     70.70 |            12 |                  1.91
 245314318 | Arthouse Hotel                 |            10 |    267.40 |            10 |                  1.22
(32 rows)

 neighbourhood_group | total_listings | budget_count | midrange_count | luxury_count | luxury_pct 
---------------------+----------------+--------------+----------------+--------------+------------
 Manhattan           |          21661 |         6036 |          11234 |         4391 |      20.27
 Brooklyn            |          20104 |        10904 |           7677 |         1523 |       7.58
 Staten Island       |            373 |          249 |            104 |           20 |       5.36
 Queens              |           5666 |         3865 |           1548 |          253 |       4.47
 Bronx               |           1091 |          823 |            229 |           39 |       3.57
(5 rows)

 zero_price_listings | extreme_price_listings | over_year_min_stay | unavailable_but_reviewed | zero_reviews_with_date 
---------------------+------------------------+--------------------+--------------------------+------------------------
                  11 |                    298 |                 14 |                    12688 |                      0
(1 row)

 listing_id |                    listing_name                    |  host_id  | neighbourhood_group |   neighbourhood    |    room_type    | price | number_of_reviews 
------------+----------------------------------------------------+-----------+---------------------+--------------------+-----------------+-------+-------------------
   20333471 | ★Hostel Style Room | Ideal Traveling Buddies★      | 131697576 | Bronx               | East Morrisania    | Private room    |     0 |                55
   18750597 | Huge Brooklyn Brownstone Living, Close to it all.  |   8993084 | Brooklyn            | Bedford-Stuyvesant | Private room    |     0 |                 1
   20523843 | MARTIAL LOFT 3: REDEMPTION (upstairs, 2nd room)    |  15787004 | Brooklyn            | Bushwick           | Private room    |     0 |                16
   20608117 | Sunny, Quiet Room in Greenpoint                    |   1641537 | Brooklyn            | Greenpoint         | Private room    |     0 |                12
   20624541 | Modern apartment in the heart of Williamsburg      |  10132166 | Brooklyn            | Williamsburg       | Entire home/apt |     0 |                 3
   20639628 | Spacious comfortable master bedroom with nice view |  86327101 | Brooklyn            | Bedford-Stuyvesant | Private room    |     0 |                93
   20639792 | Contemporary bedroom in brownstone with nice view  |  86327101 | Brooklyn            | Bedford-Stuyvesant | Private room    |     0 |                95
   20639914 | Cozy yet spacious private brownstone bedroom       |  86327101 | Brooklyn            | Bedford-Stuyvesant | Private room    |     0 |                95
   21291569 | Coliving in Brooklyn! Modern design / Shared room  | 101970559 | Brooklyn            | Bushwick           | Shared room     |     0 |                 2
   21304320 | Best Coliving space ever! Shared room.             | 101970559 | Brooklyn            | Bushwick           | Shared room     |     0 |                 5
   20933849 | the best you can find                              |  13709292 | Manhattan           | Murray Hill        | Entire home/apt |     0 |                 0
(11 rows)

```
