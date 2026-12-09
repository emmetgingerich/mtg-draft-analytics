-- ================================================
-- ARCHETYPE ANALYSIS
-- FDN Premier Draft - 17lands Public Dataset
-- Analyzes performance of color combinations and archetypes
-- ================================================

						
-- ------------------------------------------------ 
-- 02-01: META SHARE BY COLOR COMBINATION (all possible combinations)
-- Which color combinations (or arhcetypes) are most popular in the FDN set?
-- Here we show which archetypes are played the most to decide which we include in our analysis
SELECT 
	main_colors,
	ROUND(100.0 * COUNT(1) /  (SELECT COUNT(1) FROM games) , 2) AS pct_meta
FROM games
GROUP BY main_colors
ORDER BY pct_meta DESC
/* RESULTS:
main_colors | pct_meta
------------+---------
WB          | 15.6    
UB          | 13.17   
WU          | 11.77   
BR          | 10.0    
WG          | 7.75    
UR          | 7.35    
RG          | 7.3     
WR          | 7.27    
BG          | 5.96    
UG          | 5.48    
G           | 1.71    
W           | 1.09    
B           | 0.85    
U           | 0.83    
UBG         | 0.7     
WUB         | 0.68    
WBR         | 0.35    
WUG         | 0.33    
UBR         | 0.33    
R           | 0.32    
WBG         | 0.25    
WUR         | 0.23    
BRG         | 0.23    
WRG         | 0.21    
URG         | 0.2     
WURG        | 0.01    
WUBR        | 0.01    
WUBG        | 0.01    
WBRG        | 0.01    
WUBRG       | 0.0     
UBRG        | 0.0 
*/
-- ------------------------------------------------


-- ------------------------------------------------
-- 02-02: TOTAL META SHARE BY NUMBER OF COLORS
-- Illustrates how many colors decks have in FDN
SELECT
	LENGTH(main_colors) AS num_colors,
	ROUND(100.0 * COUNT(1) / (SELECT COUNT(1) FROM games), 2) AS total_meta
FROM games
GROUP BY num_colors
ORDER BY num_colors ASC;
/* RESULTS:
num_colors | total_meta
-----------+-----------
1          | 4.8       
2          | 91.65     
3          | 3.51      
4          | 0.04      
5          | 0.0       
*/
-- ------------------------------------------------ 


-- ------------------------------------------------
-- 02-03: TOTAL META SHARE BY NUMBER OF COLORS
-- Illustrates how many colors decks have in FDN
-- Same as query 02, but it combines all decks with 3 or more colors in order to simplify the data visualization
SELECT
	CASE
		WHEN LENGTH(main_colors) = 2 THEN 'Two colors'
		WHEN LENGTH(main_colors) = 1 THEN 'Mono color'
		WHEN LENGTH(main_colors) >= 3 THEN 'Three+ colors'
	END AS deck_type,
	ROUND(100.0 * COUNT(1) / (SELECT COUNT(1) FROM games), 2) AS pct_meta
FROM games
GROUP BY deck_type;
/* RESULTS:
deck_type     | pct_meta
--------------+---------
Mono color    | 4.8     
Three+ colors | 3.55    
Two colors    | 91.65   
*/
-- ------------------------------------------------ 


-- ------------------------------------------------ 
-- 02-04: CONFIDENCE INTERVAL FOR WIN RATE BY COLOR COMBINATION
-- How confident can we be about our predicted win rate?
-- Gives a good reference for looking at the confidence interval
SELECT
	main_colors,
	COUNT(1) AS num_games,
	ROUND(AVG(won), 4) AS win_rate,
	ROUND(1.96 * SQRT(AVG(won)  * (1 - AVG(won))  / COUNT(1)),  4) AS 'CI'
FROM games
WHERE LENGTH(main_colors) <= 3
GROUP BY main_colors
ORDER BY CI
/* RESULTS:
main_colors | num_games | win_rate | CI    
------------+-----------+----------+-------
WB          | 123391    | 0.5514   | 0.0028
UB          | 104183    | 0.5484   | 0.003 
WU          | 93093     | 0.5595   | 0.0032
BR          | 79140     | 0.5513   | 0.0035
WG          | 61345     | 0.5427   | 0.0039
RG          | 57787     | 0.5582   | 0.004 
UR          | 58148     | 0.5293   | 0.0041
WR          | 57482     | 0.5563   | 0.0041
BG          | 47161     | 0.5177   | 0.0045
UG          | 43341     | 0.5252   | 0.0047
G           | 13504     | 0.5653   | 0.0084
W           | 8639      | 0.5972   | 0.0103
B           | 6693      | 0.5645   | 0.0119
U           | 6604      | 0.5238   | 0.012 
UBG         | 5537      | 0.4804   | 0.0132
WUB         | 5377      | 0.5109   | 0.0134
WBR         | 2745      | 0.4933   | 0.0187
WUG         | 2635      | 0.4983   | 0.0191
R           | 2548      | 0.5628   | 0.0193
UBR         | 2575      | 0.5064   | 0.0193
WBG         | 1984      | 0.442    | 0.0219
BRG         | 1831      | 0.4855   | 0.0229
WUR         | 1830      | 0.5005   | 0.0229
WRG         | 1692      | 0.4835   | 0.0238
URG         | 1590      | 0.4899   | 0.0246
*/
-- ------------------------------------------------ 


-- ------------------------------------------------
-- COLOR COMBINATION META SHARE AND WIN RATE
-- How popular is each color combination and how does it perform?
-- In order of percent of meta: most popular archetypes first
SELECT
	main_colors,
	ROUND(100.0 * COUNT(1) / (SELECT COUNT(1) FROM games), 2) AS pct_meta,
	ROUND(AVG(won), 4) as avg_wr
FROM games
WHERE LENGTH(main_colors)  = 2
GROUP BY main_colors
ORDER BY pct_meta DESC;
/* RESULTS:
main_colors | pct_meta | avg_wr
------------+----------+-------
WB          | 15.6     | 0.5514
UB          | 13.17    | 0.5484
WU          | 11.77    | 0.5595
BR          | 10.0     | 0.5513
WG          | 7.75     | 0.5427
UR          | 7.35     | 0.5293
RG          | 7.3      | 0.5582
WR          | 7.27     | 0.5563
BG          | 5.96     | 0.5177
UG          | 5.48     | 0.5252
*/
-- ------------------------------------------------


-- ------------------------------------------------
-- AVERAGE GAME LENGTH BY COLOR COMBINATION
-- Do control archetypes (UB, UW) play longer games than aggro (RW, RG)?
-- New concept: nothing new but interesting analysis
-- ------------------------------------------------


-- ------------------------------------------------
-- WIN RATE BY NUMBER OF TURNS (game length buckets)
-- Do certain archetypes dominate short games vs long games?
-- New concept: bucketing continuous data with CASE WHEN
-- e.g. 1-5 turns = very short, 6-10 = short, 11-15 = medium, 16+ = long
-- ------------------------------------------------


-- ------------------------------------------------
-- COLOR COMBINATION WIN RATE ON PLAY VS DRAW
-- Does going first matter more for aggressive color combinations?
-- New concept: multiple GROUP BY columns with conditional aggregation
-- ------------------------------------------------


-- ------------------------------------------------
-- WIN RATE BY OPPONENT COLOR
-- Which colors are hardest to beat?
-- Which color combination has the best matchup spread?
-- New concept: self referencing the games table in different ways
-- ------------------------------------------------


-- ------------------------------------------------
-- MOST SUCCESSFUL ARCHETYPES BY PLAYER RANK
-- Do high ranked players gravitate toward different archetypes?
-- Does an archetype that works for bronze players work for mythic?
-- New concept: GROUP BY three columns at once
-- ------------------------------------------------


-- ------------------------------------------------
-- ARCHETYPE PERFORMANCE OVER GAME LENGTH
-- Which archetypes win more in long games vs short games?
-- Identifies true control vs aggro vs midrange archetypes
-- New concept: CTEs combined with conditional aggregation
-- This is the most complex query in this file
-- ------------------------------------------------