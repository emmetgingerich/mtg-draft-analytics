-- ================================================
-- FORMAT OVERVIEW
-- FDN Premier Draft - 17lands Public Dataset
-- General baseline statistics for the format
-- Dataset snapshot: May 29, 2026
-- Total games: 791,159 | Total drafts: 132,431
-- Number of cards: 281
-- ================================================


-- ------------------------------------------------
-- DATASET SIZE
-- How many total games and unique drafts are in our dataset?
SELECT 
	(SELECT COUNT(*)  FROM games) AS total_games,
	(SELECT COUNT(DISTINCT draft_id) FROM draft_picks) AS total_drafts;
/* RESULTS:
total_games | total_drafts
------------+-------------
791159      | 132431      
*/
-- ------------------------------------------------


-- ------------------------------------------------
-- OVERALL AVERAGE WIN RATE
-- What is the average win rate across all games in the dataset?
-- This is our baseline - everything gets compared to this number
	SELECT 
		ROUND(AVG(won), 4) AS global_avg_wr
	FROM games;
/* RESULTS:
global_avg_wr
-------------
0.5456       
*/
-- ------------------------------------------------


-- ------------------------------------------------
-- CARD COUNT
SELECT
	COUNT(1) AS num_cards
FROM card_stats
num_cards
/* RESULTS:
---------
281      
*/
-- ------------------------------------------------


-- ------------------------------------------------
-- CARD COUNT BY COLOR
-- How many cards exist in each color in the FDN set?
-- Filters to single color cards only (excludes multicolor and colorless)
SELECT
	color,
	COUNT(1) AS num_cards
FROM card_stats
WHERE LENGTH(color) = 1
GROUP BY color;
/* RESULTS:
color | num_cards
------+----------
B     | 44       
G     | 45       
R     | 45       
U     | 46       
W     | 44       
*/
-- ------------------------------------------------


-- ------------------------------------------------
-- CARD COUNT BY RARITY
-- How many cards exist in each rarity tier in the FDN set?
SELECT
	rarity,
	COUNT(1) AS num_cards
FROM card_stats
GROUP BY rarity
/* RESULTS:
rarity | num_cards
-------+----------
C      | 91       
M      | 25       
R      | 61       
U      | 104      
*/
-- ------------------------------------------------


-- ------------------------------------------------
-- CARD COUNT BY COLOR AND RARITY COMBINED
-- How many cards exist in each color and rarity combination?
-- Filters to single color cards only (excludes multicolor and colorless)
WITH color_rarity_num_cards AS (
	SELECT
		color,
		rarity,
		COUNT(1) AS num_cards
	FROM card_stats
	WHERE LENGTH(color) = 1
	GROUP BY color, rarity
)
SELECT -- Used conditional aggregation to pivot rarity rows into columns because resulting table would be far to long
	color,
	MAX(CASE WHEN rarity = 'C' THEN num_cards ELSE NULL END) AS common,
	MAX(CASE WHEN rarity = 'U' THEN num_cards ELSE NULL END) AS uncommon,
	MAX(CASE WHEN rarity = 'R' THEN num_cards ELSE NULL END) AS rare,
	MAX(CASE WHEN rarity = 'M' THEN num_cards ELSE NULL END) AS mythic
FROM color_rarity_num_cards
GROUP BY color
ORDER BY color;
/* RESULTS:
color | common | uncommon | rare | mythic
------+--------+----------+------+-------
B     | 15     | 16       | 9    | 4     
G     | 15     | 17       | 10   | 3     
R     | 16     | 16       | 9    | 4     
U     | 15     | 18       | 9    | 4     
W     | 15     | 17       | 9    | 3     
*/
-- ------------------------------------------------


-- ------------------------------------------------
-- WIN RATE BY COLOR
-- Which color has the highest average GIH win rate?
SELECT 
	RANK() OVER (ORDER BY AVG(gih_wr) DESC) AS "rank",
	color,
	ROUND(AVG(gih_wr), 4) AS avg_wr
FROM card_stats
WHERE LENGTH(color) = 1
GROUP BY color
ORDER BY AVG(gih_wr) DESC;
/* RESULTS:
rank | color | avg_wr
-----+-------+-------
1    | W     | 0.5548
2    | B     | 0.5517
3    | U     | 0.5453
4    | G     | 0.5428
5    | R     | 0.5404
*/ 
-- ------------------------------------------------


-- ------------------------------------------------
-- WIN RATE BY RARITY
-- Do rares actually perform better than commons?
SELECT 
	RANK() OVER (ORDER BY AVG(gih_wr) DESC) AS "rank",
	rarity,
	ROUND(AVG(gih_wr), 4) AS avg_wr
FROM card_stats
GROUP BY rarity
ORDER BY avg_wr DESC;
/* RESULTS:
rank | rarity | avg_wr
-----+--------+-------
1    | M      | 0.5704
2    | R      | 0.5555
3    | C      | 0.5405
4    | U      | 0.5385
*/
-- ------------------------------------------------


-- ------------------------------------------------
-- WIN RATE BY COLOR AND RARITY COMBINED (ranked)
-- Which color/rarity combination performs best?
SELECT
	RANK() OVER (ORDER BY AVG(gih_wr) DESC) AS "rank",
	color,
	rarity,
	ROUND(AVG(gih_wr), 4) AS avg_wr
FROM card_stats
WHERE LENGTH(color) = 1
GROUP BY color, rarity
ORDER BY AVG(gih_wr) DESC
/* RESULTS:
rank | color | rarity | avg_wr
-----+-------+--------+-------
1    | B     | M      | 0.5997
2    | R     | M      | 0.5948
3    | W     | M      | 0.576 
4    | U     | M      | 0.5693
5    | W     | R      | 0.5691
6    | G     | R      | 0.5639
7    | W     | C      | 0.5555
8    | B     | R      | 0.5507
9    | R     | R      | 0.5505
10   | U     | R      | 0.55  
11   | B     | C      | 0.5492
12   | B     | U      | 0.5457
13   | U     | U      | 0.5436
14   | W     | U      | 0.5428
15   | U     | C      | 0.5397
16   | G     | U      | 0.5396
17   | G     | C      | 0.5363
18   | R     | U      | 0.5349
19   | R     | C      | 0.5272
20   | G     | M      | 0.5227
*/
-- ------------------------------------------------


-- ------------------------------------------------
-- WIN RATE BY COLOR AND RARITY COMBINED (pivoted)
-- Good for comparing perfomance across colors or rarities
WITH color_rarity_avg_wr AS (
	SELECT
		color,
		rarity,
		ROUND(AVG(gih_wr), 4) AS avg_wr
	FROM card_stats
	WHERE LENGTH(color) = 1
	GROUP BY color, rarity
)
SELECT
	color,
	MAX(CASE WHEN rarity = 'C' THEN avg_wr ELSE NULL END) AS common,
	MAX(CASE WHEN rarity = 'U' THEN avg_wr ELSE NULL END) as uncommon,
	MAX(CASE WHEN rarity = 'R' THEN avg_wr ELSE NULL END) as rare,
	MAX(CASE WHEN rarity = 'M' THEN avg_wr ELSE NULL END) as mythic
FROM color_rarity_avg_wr
GROUP BY color
ORDER BY color
/* RESULTS:
color | common | uncommon | rare   | mythic
------+--------+----------+--------+-------
B     | 0.5492 | 0.5457   | 0.5507 | 0.5997
G     | 0.5363 | 0.5396   | 0.5639 | 0.5227
R     | 0.5272 | 0.5349   | 0.5505 | 0.5948
U     | 0.5397 | 0.5436   | 0.55   | 0.5693
W     | 0.5555 | 0.5428   | 0.5691 | 0.576 
*/
-- ------------------------------------------------


-- ------------------------------------------------
-- WIN RATE BY PLAYER RANK
-- Shows average win rate broken down by player rank
SELECT
	RANK() OVER(ORDER BY AVG(won) DESC) AS  "rank",
	COALESCE("rank", 'unrecorded') AS player_rank,
	ROUND(AVG(won), 4) as avg_wr
FROM games
GROUP BY "rank"
ORDER BY "rank"
/* RESULTS:
rank | player_rank | avg_wr
-----+-------------+-------
1    | bronze      | 0.5939
2    | silver      | 0.578 
3    | gold        | 0.5466
4    | mythic      | 0.5466
5    | platinum    | 0.5384
6    | unrecorded  | 0.5357
7    | diamond     | 0.5324
*/
-- ------------------------------------------------


-- ------------------------------------------------
-- MULLIGAN IMPACT
-- How much does taking a mulligan hurt your win rate?
-- Compares win rate at 0 mulligans vs 1 vs 2+
SELECT
	num_mulligans,
	ROUND(AVG(won), 4) AS avg_wr,
	COUNT(1) AS occurances,
	ROUND(100.0 * COUNT(1) / (SELECT COUNT(1) FROM games),  2) AS pct_of_games
FROM games
GROUP BY num_mulligans
ORDER BY num_mulligans
/* RESULTS:
num_mulligans | avg_wr | occurances | pct_of_games
--------------+--------+------------+-------------
0             | 0.5651 | 695954     | 87.97       
1             | 0.4099 | 90840      | 11.48       
2             | 0.2572 | 4250       | 0.54        
3             | 0.0762 | 105        | 0.01        
4             | 0.0    | 10         | 0.0         
*/  
-- ------------------------------------------------


-- ------------------------------------------------
-- GOING FIRST VS SECOND
-- Does going first (on the play) give a significant advantage over going second (on the draw)?
-- What is the chance of going first or second?
SELECT
	CASE WHEN on_play = 1 THEN 'on play' ELSE 'on draw' END AS play_or_draw,
	ROUND(AVG(won), 4) as avg_wr,
	ROUND(100.0 * COUNT(1) / (SELECT COUNT(1) FROM games), 2) AS pct_of_games
FROM games
GROUP BY on_play
ORDER BY play_or_draw DESC
/* RESULTS:
play_or_draw | avg_wr | pct_of_games
-------------+--------+-------------
on play      | 0.5562 | 49.95       
on draw      | 0.535  | 50.05       
*/
-- ------------------------------------------------
