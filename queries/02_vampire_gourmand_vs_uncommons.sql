-- Query 02: Comparing Vampire Gourmand win rate (gih_wr) vs all other uncommons in FDN
-- Vampire Gourmand is a very strong card, one of the best uncommons in the set.
-- Lets quickly see how it ranks vs. other uncommons

SELECT card_name, rarity, color, gih_wr, RANK() OVER (ORDER BY gih_wr DESC) as rank_amoung_uncommons
FROM card_stats
WHERE rarity = 'uncommon'
ORDER BY gih_wr DESC;