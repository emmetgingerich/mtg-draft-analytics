# Magic: The Gathering Draft Data Analysis
**Note that this project is not complete or in it's final form. There may be spelling, grammar, or other mistakes. I am still in the process of adding new content and revising the current report.**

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
In the intro to each section explain and give backround to someone unfamiliar, provide many links for further reading, but then get detailed and explain as if they are a high level drafter in your analysis.
-->




## Format Overview

<!--
Things to talk about:
- WIN RATE BY PLAYER RANK
higher ranked players face tougher opponents so their win rates are lower.
- MULLIGAN IMPACT
- Add a graph of the performance of colors
-->



# IN PROGRESS

## Archetype Analysis
Deck archetypes are an extremely important concept in limited. Not only for your own play and deckbuilding, but also for predicting your opponent and metagame analysis. But what exactly is an archetype in the context of limited? 
<!--
More generally, a deck archetype in MTG is defined as a common strategy or reoccuring theme that decks have. For example *aggro* decks are an archetype focused on early aggression and winning the game within the first few turn, while *control* decks are much slower, look to disrupt their opponents gameplan, and take time accumulating an advantage in order to win.
-->
Archetypes in limited are defined primarily by the ten two-color combinations. Every MTG set is intentionally built to support a common theme within each color pair. For example in Foundations, White-Blue is built around creatures with flying, while White-Black is built around gaining life. Drafters almost always try to settle into a two-color combination over the course of a draft. They make descisions on drafting, deck building, and game play based on this two-color-archetype.

This makes two-color archetypes a good way to break down and understand the FDN format. As a drafter, having extensive knowledge on every archetype is key. Much of this knowledge can and should be gained from experience, intuition, and anecdotal evidence. But statistical analysis can reveal or confirm extremely important facts that cannot be confidently determined through regular play. With 17lands data aggregated into 2-color FDN archetypes, we can do analysis on which color pairs work the best, which cards make them work, and how they perform against each other. In this section of my analysis I will attempt to answer those questions and many more. Hopefully we can find some interesting if not valuable insights along the way.

In this analysis we will be primarily focusing on the two-color archetypes as they make up 92% of the metagame. Obviously, a drafter has freedom in what colors they draft and archetypes consisting of one, three, four, or even five colors can often emerge within a format's metagame (see chart below). The chart below shows every color combination's share of the metagame.

![Meta share by deck colors](images/02_archetype_analysis/02-01_meta_share_by_deck_colors.png)

Here we see that some mono-colored and three-colored decks are played, however they make up such a small portion of the meta that they are not relevant to include in the bulk of our analysis. Mono-green and maybe mono-white will be looked at, but everything beyond that no.

>**Note on splashing:** A deck is considered [splashing](#splash-analysis) a color if it contains 1 to 3 cards of a color outside of its main colors. We therefore group decks that are splashing by their main colors. So a white-blue deck splashing black is counted as a two-color deck in our groupings.

![Total percentage of meta by number of colors](images/02_archetype_analysis/02-03_colors_per_deck.png)


Because of the quantity of games, every two-color deck is able to be measured to within $\pm 0.5$ points of precision in a 95% confidence interval. While mono or three-color decks are only predicted with 95% confidence on intervals that are 2–9 times larger. This difference in precision is simply due to the sample size of games. Ultimately, we choose to focus on 2-color decks because they dominate the format, analyzing them provides the most valuable insights for the average player.

![Confidence intervals for winrates](images/02_archetype_analysis/02-04_win_rate_confidence_intervals.png)

Naturally an interesting statistic we see right of the bat is that mono-white decks have the highest winrate at 59.7% $\pm$ 1.0%. Other color combinations don't even come close to mono white, and it's gap between the other color combos is too large to be atributed to luck. I hypothesize that the mono color decks' stand-out statistics are not because those decks are inherently better, but rather caused by uncommon draft circumstances. Drafters usually end up playing mono color when that color is wide open during the draft. This causes them to get an unusually high amount of powerful cards, since no other drafter is taking them. So we can hypothesize that mono-color decks are good because the draft went well, not because they are inherently powerful. Meaning that they should have an unusually high amount of powerful cards. <!-- Insert link to when we look at this.--> We will expolore mono-white and mono-green in more depth later, but for now we are going to leave them out of our analysis because we want to provide insight on common draft circumstances, I.E. two-color decks.

<!--
- Talk about how the 2 color pairs make up like 95% of the meta so that is what we will be filtering
  for only.
-->

<!--
For this query "META SHARE BY COLOR COMBINATION (all possible combinations)"
- As you can see, 2 color decks make up the majority of the meta. We will be focusing on these
- Too low of a percent meta share means that the analysis is of little relevance to players since they are more than likely not going to play those colors and further that the analysis would be not statistically relevant since their are too few examples.
- Important note: doing analysis on games data is looking at games that are played with decks rather than archetypes drafted. So decks that win more will have a disproportionate share of the meta just because they have more games?
- Make sure to mention how splashing works with like 2 vs 3 color decks. 2 color decks that splash are included under dual color. According to 17lands: "Decks are considered to be splashing a color if they have 1-3 cards in a given color. Any more than that, and it's considered a "main" color."
-->
## Splash Analysis


<div align="center">

# IN PROGRESS

<sub>Last updated 12-06-2026 </sub>

</div>










