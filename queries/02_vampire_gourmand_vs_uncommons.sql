-- Query 02: Comparing Vampire Gourmand win rate (gih_wr) vs all other uncommons in FDN
-- Vampire Gourmand is a very strong card, one of the best uncommons in the set.
-- Lets quickly see how it ranks vs. other uncommons

SELECT 
	cs.card_name,
	cs.gih_wr,
	RANK() OVER (ORDER BY cs.gih_wr DESC)
FROM card_stats cs
JOIN cards c ON cs.card_name = c.name
WHERE c.rarity = 'uncommon'
	AND c.expansion = 'FDN'
ORDER BY cs.gih_wr DESC;