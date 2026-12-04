-- if they do splash y/n
-- -- pct occurance: how much do people splash (general + by archetype)
-- -- win rate if people splash (general + by archetype)
-- what colors do people splash
-- -- pct occurance: what colors do people splash (general + by archetype)
-- -- win rate by color splashed
-- which colos get splashed the most?


-- ------------------------------------------------
-- SPLASH RATE BY COLOR COMBINATION
-- Which two color combinations splash a third color most often?
-- A splash is when a deck plays a small amount of a third color
-- New concept: comparing two columns to detect splashing
-- ------------------------------------------------
-- do general and for each color combo

-- ------------------------------------------------
-- MOST COMMON SPLASH COLORS
-- When players do splash, which color do they splash most?
-- New concept: LENGTH() and SUBSTR() to extract characters from strings
-- ------------------------------------------------
-- do combined and for each color

-- ------------------------------------------------
-- WIN RATE WITH AND WITHOUT SPLASH
-- Do players who splash perform better or worse than two color decks?
-- New concept: CASE WHEN to categorize rows into groups
-- ------------------------------------------------
-- do general and do a permuation test


-- Win rate for each splash color
-- When an x archetype splashes ___, what is its winrate?

-- ================================================
-- SPLASH ANALYSIS
-- FDN Premier Draft - 17lands Public Dataset
-- A splash is when a drafter plays a small amount of a third color in addition to their two main colors.
-- ================================================

-- When doing general splashing data (not specific csplashed colors) we include multiple colors splashed,
-- but when doing specific splashed color analysis we only consider single colors


-- ------------------------------------------------
-- SPLASH RATE AND WIN RATE IMPACT (overall and by archetype)       -- Do perm test for this one!!
-- How often do players splash, and does it actually help them win?
-- Overall row shows format-wide baseline, followed by each two color archetype
-- wr_diff = wr_splash - wr_no_splash (positive = splashing helps, negative = hurts)
-- Note: includes all splash types (single and double splashes)
-- Only considers two color main decks (LENGTH(main_colors) = 2)
SELECT 
	'overall' AS main_colors,
	ROUND(1.0 * COUNT(splash_colors) / COUNT(1), 4) AS splash_rate,
	ROUND(AVG(CASE WHEN splash_colors IS NULL THEN won END), 4) AS wr_no_splash,
	ROUND(AVG(CASE WHEN splash_colors IS NOT NULL THEN won END), 4) AS wr_splash,
	ROUND(AVG(CASE WHEN splash_colors IS NOT NULL THEN won END) -
	AVG(CASE WHEN splash_colors IS NULL THEN won END), 4) AS wr_diff
FROM games
WHERE LENGTH(main_colors)  = 2
UNION ALL
SELECT
	main_colors,
	ROUND(1.0 * COUNT(splash_colors) / COUNT(1), 4) AS splash_rate,
	ROUND(AVG(CASE WHEN splash_colors IS NULL THEN won END), 4) AS wr_no_splash,
	ROUND(AVG(CASE WHEN splash_colors IS NOT NULL THEN won END), 4) AS wr_splash,
	ROUND(AVG(CASE WHEN splash_colors IS NOT NULL THEN won END) -
	AVG(CASE WHEN splash_colors IS NULL THEN won END), 4) AS wr_diff
FROM games
WHERE LENGTH(main_colors)  = 2
GROUP BY main_colors
ORDER BY splash_rate DESC
/* RESULTS:
main_colors | splash_rate | wr_no_splash | wr_splash | wr_diff
------------+-------------+--------------+-----------+--------
BG          | 0.3603      | 0.529        | 0.4976    | -0.0314
UG          | 0.3057      | 0.5328       | 0.5082    | -0.0246
UB          | 0.2526      | 0.5549       | 0.5293    | -0.0256
WG          | 0.242       | 0.5522       | 0.5129    | -0.0393
RG          | 0.2159      | 0.5689       | 0.5196    | -0.0493
WU          | 0.2142      | 0.5663       | 0.5348    | -0.0315
overall     | 0.2123      | 0.5538       | 0.5204    | -0.0334
UR          | 0.1804      | 0.533        | 0.5126    | -0.0204
WB          | 0.1765      | 0.556        | 0.5302    | -0.0258
BR          | 0.1351      | 0.5573       | 0.513     | -0.0443
WR          | 0.1243      | 0.5596       | 0.533     | -0.0266
*/
-- ------------------------------------------------


-- ------------------------------------------------
-- MOST COMMONLY SPLASHED COLORS (overall)
-- When players splash, which single color do they reach for most?
-- columns: splash_color | num_games | pct_of_splashes
-- New concept: SUBSTR() to extract first character of splash_colors
-- Note: only looks at single color splashes for simplicity
-- ------------------------------------------------


-- ------------------------------------------------
-- WIN RATE BY COLOR SPLASHED (overall)  
-- Does splashing certain colors lead to better outcomes than others?
-- e.g. is splashing black removal better than splashing white removal?
-- columns: splash_color | avg_wr | num_games
-- Hint: same SUBSTR approach as above, add AVG(won)
-- Filter to games with enough data: HAVING COUNT(1) > 1000
-- ------------------------------------------------


-- ------------------------------------------------
-- MOST COMMONLY SPLASHED COLORS BY ARCHETYPE
-- Which color does each two color archetype splash most?
-- e.g. does RW always splash black? does UB always splash green?
-- columns: main_colors | splash_color | num_games | pct_of_archetype_splashes
-- New concept: ROW_NUMBER() window function to find top splash per archetype
-- More complex version of the overall splash color query
-- ------------------------------------------------


-- ------------------------------------------------
-- WIN RATE BY COLOR SPLASHED BY ARCHETYPE
-- Most granular single color splash analysis
-- e.g. does UB splashing white perform better than UB splashing green?
-- columns: main_colors | splash_color | avg_wr | num_games
-- Filter to combinations with enough data: HAVING COUNT(1) > 200
-- New concept: chained CTEs to build complexity in readable steps
-- ------------------------------------------------


-- ------------------------------------------------
-- DOUBLE SPLASH ANALYSIS
-- How often do players splash two colors instead of one?
-- Does double splashing hurt win rate more than single splashing?
-- columns: splash_type | avg_wr | num_games | pct_of_games
-- New concept: LENGTH(splash_colors) to categorize splash depth
-- splash_type: 'no splash' | 'single splash' | 'double splash'
-- ------------------------------------------------


-- ------------------------------------------------
-- DOUBLE SPLASH BY ARCHETYPE
-- Which archetypes double splash most often?
-- Do they get punished more or less than average for it?
-- columns: main_colors | pct_double_splash | wr_double_splash | wr_single_splash | wr_no_splash
-- New concept: combining LENGTH() with conditional AVG
-- Most complex query in this file
-- ------------------------------------------------


-- ------------------------------------------------
-- SPLASH COLOR COMBINATIONS (overall)
-- What are the most common specific splash combinations?
-- e.g. how often does a UB deck splash exactly white?
-- columns: main_colors | splash_colors | num_games | avg_wr
-- Filter: LENGTH(main_colors) = 2 AND LENGTH(splash_colors) > 0
-- Simpler than it sounds - just GROUP BY both columns
-- ------------------------------------------------