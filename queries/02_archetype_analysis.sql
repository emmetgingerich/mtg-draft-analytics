SELECT
	main_colors,
	ROUND(100.0 * COUNT(1) / (SELECT COUNT(1) FROM games), 2) AS pct_meta,
	ROUND(AVG(won), 4) as avg_wr,
	ROUND(100.0 * COUNT(splash_colors) / COUNT(1), 2) AS pct_splash,
	ROUND(AVG(num_turns), 2) AS avg_turn_length
FROM games
WHERE LENGTH(main_colors)  <= 2
GROUP BY main_colors
ORDER BY pct_meta DESC
-- ================================================
-- ARCHETYPE ANALYSIS
-- FDN Premier Draft - 17lands Public Dataset
-- Analyzes performance of color combinations and archetypes
-- ================================================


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
ORDER BY pct_meta DESC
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