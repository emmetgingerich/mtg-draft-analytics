# Magic: The Gathering Draft Data Analysis
In this project, I conduct analysis using performance statistics for cards in the popular fantasy card game Magic: The Gathering (MTG). I am doing this project primarily to learn SQL and other analysis tools, but also, with MTG being one of my passions, to hopefully uncover performance metrics that can be used to improve my own or others gameplay. 

Specifically, I am analyzing cards from the Foundations set in the context of drafting on , using the [17lands](https://www.17lands.com/) public datasets for Foundations Premier Draft. These datasets can be found [here](https://www.17lands.com/public_datasets).


For those who are not familiar with these terms, I will explain briefly to provide context for my project, as well as provide hyperlinks to some more in-depth resources. [Magic: The Gathering](https://magic.wizards.com/en/intro) is a fantasy-themed strategy game, where players duel each other with decks of cards. [MTG Arena](https://magic.wizards.com/en/mtgarena) is just the online equivalent to playing in-person with physical cards. [Draft](https://magic.wizards.com/en/formats/booster-draft) is a way to play MTG where players do not contruct their decks beforehand, but rather, build decks on the fly by selecting (drafting) cards from randomized packs. So there is a card-selection aspect to the strategy in addition to normal game-play. Finally, [Foundations](https://magic.wizards.com/en/products/foundations) is a specific MTG card set, which is a collection of cards released together. In the context of drafting, Foundations is the card pool of [281 total cards](https://magic.wizards.com/en/products/foundations/card-image-gallery) that we could possibly open in packs to build our decks from. This means we have 281 cards that we want to analyze and collect performance metrics for.

## Building the Database
The first thing I needed to do was create a schema involving some massive raw datasets from 17lands. To begin I downloaded the two largest datasets which tracked the drafts and the games, followed by a much smaller csv (cards.csv) that just contains every card in MTG Aena along with some information about them. The draft dataset (draft_data_public.FDN.PremierDraft.csv) has around 5.5 million rows and tracks every pick made during a draft. Each row is a single draft pick with 586 columns, and is related to other picks within a draft by the draft_id column. We will take a closer look at this data later. The games dataset (game_data_public.FDN.PremierDraft.csv) has about 791,000 rows, each one representing a single game. This csv stores it's data in a very wide format, with nearly 1,450 columns per game! The first 18 columns track general information about the game, deck, and opponent. Then, there are 5 columns for *each* card in the set, tracking every possible game state: if a certain card was in the opening hand, drawn at any point, tutored for at any point, included in the maindeck, or included in the sideboard. 

These files are far too large and arkwardly structured to analyze and query directly, so I designed a database schema, and wrote a python script using pandas to load and restructure the raw data into a clean SQLite database. To store this data in a queryable format, I designed three data tables that correspond to each of the csv files along with an additional table that contains card statistics. Instead of loading the full wide-format csvs into the database (which would result in hundereds of useless columns taking up a large amount of storage space), these tables only contain useful metadata columns. The wide-format card columns from the game and draft CSVs are not stored in the database at all, but rather temprarily read into memory by the Python script and used to calculate card perfomance metrics.


More importantly though, I needed individual card performence statistics. 17 lands displays these statistics nicely on their website, ![17lands card stats page](images/card-performance-stats-17lands.png) but unfortunately does not include these calculated performace stats in their available downloadable datasets, nor offers any API to query them. Since I have no interest in learning the intricacies of web-scraping (17lands also discourages it), I will need to calculate the statistics from the raw data we do have access to. 

The statistcs that I will be calculating are exactly the ones that are displayed on the 17lands card performance page. I will list each stat shown above along with an explanation about what it is, as well as how I will be calculating it.

***Color*** This is simply the color of the card. This data will not be included in our card stats table.

<div align="center">

# IN PROGRESS

<sub>Last updated 05-06-2026</sub>

</div>










