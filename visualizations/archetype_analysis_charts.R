# ---- SETUP ----
library(DBI)
library(RSQLite)
library(ggplot2)

# Connect to the database
con <- dbConnect(RSQLite::SQLite(), "mtg_draft.db")

# Check the connection: list every table in the database
dbListTables(con)

# ---- Chart 1: META SHARE BY COLOR COMBINATION (all possible combinations) ----
# -- Query: 02-01 --
archetypes <- dbGetQuery(con, "
SELECT
	main_colors,
	ROUND(100.0 * COUNT(1) / (SELECT COUNT(1) FROM games), 2) AS pct_meta
FROM games
GROUP BY main_colors
ORDER BY pct_meta DESC                         
")

# Construct the chart
archetypes$num_colors <- factor(nchar(archetypes$main_colors))
p1 <- ggplot(archetypes, aes(x = reorder(main_colors, -pct_meta),
                             y = pct_meta,
                             fill = num_colors)) +
  geom_col(width = 0.7) +
  scale_fill_manual(values = c("1" = "#f47230",
                               "2" = "#257de0",
                               "3" = "#00b894",
                               "4" = "#f2a600",
                               "5" = "#ee7fac")) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.05))) +
  labs(
    x = NULL,
    y = "Metagame share (%)",
    fill = "Number of colors"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank(),
    axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1)
  )

p1

ggsave("images/02_archetype_analysis/02-01_meta_share_by_deck_colors.png", p1,
       width = 10, height = 4.5, dpi = 300, bg = "white")

# ---- Chart 2: TOTAL META SHARE BY NUMBER OF COLORS ----
# -- Query: 02-03 --
color_counts <- dbGetQuery(con, "
SELECT
	CASE
		WHEN LENGTH(main_colors) = 2 THEN 'Two colors'
		WHEN LENGTH(main_colors) = 1 THEN 'Mono color'
		WHEN LENGTH(main_colors) >= 3 THEN 'Three+ colors'
	END AS deck_type,
	ROUND(100.0 * COUNT(1) / (SELECT COUNT(1) FROM games), 2) as pct_meta
FROM games
GROUP BY deck_type;                           
")

color_counts$deck_type <- factor(color_counts$deck_type,
                                 levels = c("Two colors", "Mono color", "Three+ colors"))

p2 <- ggplot(color_counts, aes(x = "", y = pct_meta, fill = deck_type)) +
  geom_col(width = 1, color = "white", linewidth = 1) +
  coord_polar(theta = "y") +
  scale_fill_manual(values = c("Two colors"    = "#257de0",
                               "Mono color"    = "#f47230",
                               "Three+ colors" = "#00b894")) +
  labs(fill = NULL) + 
  theme_void(base_size = 12)

p2

ggsave("images/02_archetype_analysis/02-03_colors_per_deck.png", p2,
       width = 6, height = 4, dpi = 300, bg = "white")




# ---- Cleanup ----
dbDisconnect(con)