-- Query 01: Top 20 cards by Games In Hand Win Rate (gih_wr)
-- gih_wr is the primary metric used to for card strength in limited (Draft/Sealed)
-- It measures the winrate of all games where the card was in hand at any point (opening hand, drawn, tutored for)
-- Source: card_stats table (calculated from 17lands FDN Premier Draft Data)

SELECT card_name, gih_num, gih_wr, iih
FROM card_stats
ORDER BY gih_wr DESC
LIMIT 20;