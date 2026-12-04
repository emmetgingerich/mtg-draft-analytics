# Magic: The Gathering Draft Data Analysis
In this project, I conduct analysis using performance statistics for cards in the popular fantasy card game Magic: The Gathering (MTG). I am doing this project primarily to learn SQL and other analysis tools, but also, with MTG being one of my passions, to hopefully uncover performance metrics that can be used to improve my own or others gameplay. 

Specifically, I am analyzing cards from the Foundations set in the context of drafting on , using the [17lands](https://www.17lands.com/) public datasets for Foundations Premier Draft. These datasets can be found [here](https://www.17lands.com/public_datasets).

For those who are not familiar with these terms, I will explain briefly to provide context for my project, as well as provide hyperlinks to some more in-depth resources. [Magic: The Gathering](https://magic.wizards.com/en/intro) is a fantasy-themed strategy game, where players duel each other with decks of cards. [MTG Arena](https://magic.wizards.com/en/mtgarena) is just the online equivalent to playing in-person with physical cards. [Draft](https://magic.wizards.com/en/formats/booster-draft) is a way to play MTG where players do not contruct their decks beforehand, but rather, build decks on the fly by selecting (drafting) cards from randomized packs. So there is a card-selection aspect to the strategy in addition to normal game-play. Finally, [Foundations](https://magic.wizards.com/en/products/foundations) is a specific MTG card set, which is a collection of cards released together. In the context of drafting, Foundations is the card pool of [281 total cards](https://magic.wizards.com/en/products/foundations/card-image-gallery) that we could possibly open in packs to build our decks from. This means we have 281 cards that we want to analyze and collect performance metrics for.

## Building the Database
The first thing I needed to do was create a schema involving some massive raw datasets from 17lands. To begin I downloaded the two largest datasets which tracked the drafts and the games, followed by a much smaller csv (cards.csv) that just contains every card in MTG Aena along with some information about them. The draft dataset (draft_data_public.FDN.PremierDraft.csv) has around 5.5 million rows and tracks every pick made during a draft. Each row is a single draft pick with 586 columns, and is related to other picks within a draft by the draft_id column. We will take a closer look at this data later. The games dataset (game_data_public.FDN.PremierDraft.csv) has about 791,000 rows, each one representing a single game. This csv stores it's data in a very wide format, with nearly 1,450 columns per game! The first 18 columns track general information about the game, deck, and opponent. Then, there are 5 columns for *each* card in the set, tracking every possible game state: if a certain card was in the opening hand, drawn at any point, tutored for at any point, included in the maindeck, or included in the sideboard. <!-- ADD PICTURE OF THE WIDE ROWS FOR AN EXAMPLE -->

These files are far too large and arkwardly structured to analyze and query directly, so I designed a database schema, and wrote a python script using pandas to load and restructure the raw data into a clean SQLite database. To store this data in a queryable format, I designed three data tables that correspond to each of the csv files along with an additional table that contains card statistics. Instead of loading the full wide-format csvs into the database (which would result in hundereds of useless columns taking up a large amount of storage space), these tables only contain useful metadata columns. The wide-format card columns from the game and draft CSVs are not stored in the database at all, but rather temprarily read into memory by the Python script and used to calculate card perfomance metrics.

## Card Performance Statistics
The most important data for this project is individual card performance statistics. 17 lands displays these statistics nicely on their website: 

![17lands card stats page](images/card-performance-stats-17lands.png)

But unfortunately 17lands does not include these calculated performace stats in their available downloadable datasets, nor offers any API to query them. Since I have no interest in learning the intricacies of web-scraping (17lands also discourages it), I will need to calculate the statistics from the raw data we do have access to.

As you can see, there are 17 statistics for each card. However the "Color" and "Rarity" columns are simply just data inherent to the card which we pull directly from cards.csv. This means we have 15 statistics that we need to calculate for each card. I ended up calculating only 13 of them, as "# Seen" and "ALSA" require loading rediculous amounts of data that my computer could not handle. (Also, they are not statistics that I use, look at, or think are important.) Here is an explanation of each stat and how I calculated it:

- **Color**: the card's color.
- **Rarity**: the card's rarity (common, uncommon, rare, or mythic).
- **# Seen**: how many times the card appeared in a pack during a draft.
- **ALSA** (Average Last Seen At): measures how late a card tends to stay in a pack. *A higher ALSA means that drafters pass on the card alot.*
- **# Picked**: Number of times this card was drafted. *You might be thinking that every card should end up having a similar # Picked within their rarity, as every card ends up getting drafted from a pack. However not everyone uses 17lands to track their data, so this stat shows how much 17land users pick a card. This number is then relevant only if 17land users are better drafters, which is a seperate discussion.*
- **ATA** (Average Taken At): the average pick number where the card is picked. *A lower ATA implies a card is valuable because it is taken early.*
- **# GP** (Games Played): the number of games where the card was in the maindeck. *Drafters pick a total of 42 cards in a draft. In the typical 40 card decks they construct, only about 23 cards are included from the draft. The other 17 slots lands (Hence the name for 17lands). So about half of their cards see no play because they are weaker or unuseable.*
- **% GP**: how often a drafted card is included in the maindeck.
- **GP WR**: the win rate of games where the card was in the maindeck.
- **# OH** (Opening Hand): the number of games where the card was in the openeing hand. *This stat is mostly random and not effected by how good a card is. Obviously less powerful cards not in your maindeck have zero chance of appearing your hand, however there are better indicators of value. This stat is mostly used to calculate others.*
- **OH WR**: the win rate when the card is in th opening hand. *This stat is great indicator of a card's power, however it favors low mana cost cards. You have a much higher chance to win if the cards in your opening hand are useful in the first few turns, and a powerful but high mana cost card cannot do anything until much later. So it is a useless card taking up a spot in your hand, which can cost you games and will lower your winrate. So OH WR is a good indicator for strong early-game cards, but undervalues late-game cards.*
- **# GD** (Game Drawn): the number of games where the card was drawn at any point. *Much like # OH, this stat is completely random and pretty much is only used for calculating other stats. Note that a card can be considered drawn only if it does not appear in the opening hand.*
- **GD WR**: the win rate when the card is drawn at any point. *This is also a good indicator of a card's power, however it has the opposite bias to OH WR. This statistic favors higher cost cards and undervalues lower cost cards.*
- **# GIH** (Games In Hand): the number of games where the card was either in the opening hand or drawn at any point. *Combines # OH and # GD. This does not include any other ways cards are put into your hand such as by tutoring.*
- **GIH WR**: the win rate when a card is in the opening hand or drawn at any point. *This is considered the single best measure of a card's strength. This stat combines OH WR and GD WR, so the biases from each pretty much cancel each other out. It is important because it counts only games where the card was available to play.*
- **# GNS** (Games Not Seen): the number of games where the card was included in the maindeck but not in the opening hand, not drawn, and not tutored for.
- **GNS WR**: the win rate when it is included in a deck but is not seen.
- **IIH** (Improvement In Hand): how much the winrate improves when the card is actually in your hand versus not seen at all. GIH WR minus GNS WR. *A high IIH means having the card available to play makes a huge difference, while a low IIH implies the deck does fine without it. It shows how much a card actually changes the outcome of a game opposed to GIH WR which shows you simply how powerful a card is. A bad card included in a good deck can have a high GIH WR simply because the deck wins alot anyway. IIH compares the same deck when the card was in hand and when it was not, so the power of the deck cancels out, isolating the card's effect.*

To see details on how I calculated each stat, refer to [`load_data.py`](load_data.py). Also it is worth noting that any winrate calculated based on data from less than 500 games is set to NULL. This matches 17lands' calculations and is general good practice in order to ensure all statistics come from a large enough sample size to make them significant.


> **Update:** As you may have noticed from the screenshot above, there is an "Export data" button just above the card stats table on [17lands](https://www.17lands.com/card_data?expansion=FDN&format=PremierDraft&time_period=ALL_TIME). Amazingly, I completely missed this through all of my use of their website. I guess it must have became background noise from so many hours of scouring the website for my own drafting. I noticed it only after building my own stats table using the draft and games data. Since these are the official numbers the drafting community uses, all analysis in the project uses the 17lands stats.
> My `card_stats_calculated` table stays in the project as a learning
> exercise.

<!--
Talk about: ### Minimum Sample Size Threshold 
Cards with fewer than 500 games played are excluded from win rate 
analysis. This matches the threshold used by 17lands and prevents 
low-frequency cards like Omniscience and Grim Tutor from distorting 
aggregate statistics. These cards appear so rarely in drafts that their 
win rates reflect unusual circumstances rather than typical draft performance.
^
^ This is AI tho
-->


<!-- This is a single-line comment -->


## Format Overview
<!--
Things to talk about:
- WIN RATE BY PLAYER RANK
higher ranked players face tougher opponents so their win rates are lower.
- MULLIGAN IMPACT
- Add a graph of the performance of colors
-->

## Archetype Analysis
<!--
- Talk about how the 2 color pairs make up like 95% of the meta so that is what we will be filtering
  for only.
-->
<div align="center">

# IN PROGRESS

<sub>Last updated 05-06-2026</sub>

</div>










