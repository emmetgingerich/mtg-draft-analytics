import sqlite3
import pandas as pd
import os

# ----------------------------------------
# Configuration
# ----------------------------------------
DB_PATH = "mtg_draft.db"
SCHEMA_PATH = "schema.sql"
DATA_DIR = "data"

CARDS_CSV = os.path.join(DATA_DIR, "cards.csv")
DRAFT_CSV = os.path.join(DATA_DIR, "draft_data_public.FDN.PremierDraft.csv")
GAMES_CSV = os.path.join(DATA_DIR, "game_data_public.FDN.PremierDraft.csv")

# ----------------------------------------
# Step 1: Connect to the database
# ----------------------------------------
print("Connecting to database...")
conn = sqlite3.connect(DB_PATH)
cursor = conn.cursor()
print(f"Connected! Database file: {DB_PATH}")

# ----------------------------------------
# Step 2: Run the schema to create tables
# ----------------------------------------
print("Creating tables from schema.sql...")
with open(SCHEMA_PATH, "r") as f:
    schema = f.read()
cursor.executescript(schema)
conn.commit()
print("Tables created!")

# ----------------------------------------
# Step 3: Load cards.csv
# ----------------------------------------
print("Loading cards.csv...")
cards_df = pd.read_csv(CARDS_CSV)

# Rename is_booster to match our schema (True/False -> 1/0)
cards_df["is_booster"] = cards_df["is_booster"].astype(int)

# Load into database
cards_df.to_sql("cards", conn, if_exists="replace", index=False)
print(f"Loaded {len(cards_df)} cards into the cards table!")

# ----------------------------------------
# Step 4: Load draft picks
# ----------------------------------------
print("Loading draft data... (this may take a minute)")

# These are the only columns we want - everything else is card columns
DRAFT_COLS = [
    "expansion",
    "event_type",
    "draft_id",
    "draft_time",
    "rank",
    "event_match_wins",
    "event_match_losses",
    "pack_number",
    "pick_number",
    "pick",
    "pick_maindeck_rate",
    "pick_sideboard_in_rate",
    "user_n_games_bucket",
    "user_game_win_rate_bucket"
]

draft_df = pd.read_csv(DRAFT_CSV, usecols=DRAFT_COLS)
draft_df.to_sql("draft_picks", conn, if_exists="replace", index=False, chunksize=10000)
print(f"Loaded {len(draft_df)} draft picks into the draft_picks table!")

# ----------------------------------------
# Step 5: Load games
# ----------------------------------------
print("Loading game data... (this may take a few minutes)")

GAMES_COLS = [
    "expansion",
    "event_type",
    "draft_id",
    "draft_time",
    "game_time",
    "build_index",
    "match_number",
    "game_number",
    "rank",
    "opp_rank",
    "main_colors",
    "splash_colors",
    "on_play",
    "num_mulligans",
    "opp_num_mulligans",
    "opp_colors",
    "num_turns",
    "won",
    "user_n_games_bucket",
    "user_game_win_rate_bucket"
]

# Read the full games CSV - we need ALL columns this time
# because we need the card columns to calculate win rates
print("Reading games CSV - loading all columns...")
games_full_df = pd.read_csv(GAMES_CSV)

# Load just the game info columns into the games table
print("Loading game info into games table...")
games_df = games_full_df[GAMES_COLS].copy()
games_df.to_sql("games", conn, if_exists="replace", index=False, chunksize=10000)
print(f"Loaded {len(games_df)} games into the games table!")

# ----------------------------------------
# Step 6: Calculate card stats
# ----------------------------------------
print("Calculating card win rate stats...")

# Get all card names by finding columns that start with "deck_"
deck_cols = [col for col in games_full_df.columns if col.startswith("deck_")]
card_names = [col.replace("deck_", "") for col in deck_cols]
print(f"Found {len(card_names)} cards to calculate stats for...")

card_stats = []

for card in card_names:
     # Build column names for this card
     deck_col = f"deck_{card}"
     oh_col = f"opening_hand_{card}"
     drawn_col = f"drawn_{card}"
     tutored_col = f"tutored_{card}"

     # Filter to only games where this card was in the deck
     played = games_full_df[games_full_df[deck_col] > 0].copy()

     # Skip cards with very few games to avoid misleading stats
     if len(played) < 200:
          continue
     
     # ---- GAME METRICS ----

     # GP: games played
     gp_num = len(played)
     gp_wr = round(played["won"].mean(), 4)

     # OH: opening hand
     oh_games = played[played[oh_col] > 0]
     oh_num = len(oh_games)
     oh_wr = round(oh_games["won"].mean(), 4) if oh_num > 0 else None

     # GD: drawn after opening hand (drawn > 0 but opening hand == 0)
     gd_games = played[(played[drawn_col] > 0) & (played[oh_col] == 0)]
     gd_num = len(gd_games)
     gd_wr = round(gd_games["won"].mean(), 4) if gd_num > 0 else None

     # GIH: ever in hand (opening hand OR drawn)
     gih_games = played[(played[oh_col] + played[drawn_col]) > 0]
     gih_num = len(gih_games)
     gih_wr = round(gih_games["won"].mean(), 4) if gih_num > 0 else None

     # GNS: in deck but never seen (not in opener, not drawn, not tutored)
     gns_games = played[
          (played[oh_col] + played[drawn_col] + played[tutored_col]) == 0]
     gns_num = len(gns_games)
     gns_wr = round(gns_games["won"].mean(), 4) if gns_num > 0 else None

     # IIH: improvement in hand
     iih = round(gih_wr - gns_wr, 4) if (gih_wr and gns_wr) else None

     # ---- DRAFT METRICS ----
     # Get all picks of this card from the draft data
     card_picks = draft_df[draft_df["pick"] == card]

     num_picked = len(card_picks)
     ata = round(card_picks["pick_number"].mean(), 4) if num_picked > 0 else None
     md_rate = round(card_picks[
          "pick_maindeck_rate"].mean(), 4) if num_picked > 0 else None

     # ---- SAVE THIS CARD'S STATS ----
     card_stats.append({
         "card_name": card,
         "num_picked": num_picked,
         "ata": ata,
         "md_rate": md_rate,
         "gp_num": gp_num,
         "gp_wr": gp_wr,
         "oh_num": oh_num,
         "oh_wr": oh_wr,
         "gd_num": gd_num,
         "gd_wr": gd_wr,
         "gih_num": gih_num,
         "gih_wr": gih_wr,
         "gns_num": gns_num,
         "gns_wr": gns_wr,
         "iih": iih
     })

print(f"Calculated stats for {len(card_stats)} cards!")

# ----------------------------------------
# Step 7: Save card stats to database
# ----------------------------------------
print("Saving card stats to database...")
card_stats_df = pd.DataFrame(card_stats)
card_stats_df.to_sql("card_stats", conn, if_exists="replace", index=False)
print(f"Saved stats for {len(card_stats_df)} cards to card_stats table!")

# ----------------------------------------
# Step 8: Close the connection
# ----------------------------------------
conn.close()
print("Done! Database is ready at: " + DB_PATH)

