-- Data Source: 17lands public datasets

-- Table 1: All cards in MTG Arena
-- Source: cards.csv
CREATE TABLE IF NOT EXISTS cards (
    id INTEGER PRIMARY KEY,
    expansion TEXT,
    name TEXT,
    rarity TEXT,
    color_identity TEXT,
    mana_value TEXT,
    types TEXT,
    is_booster INTEGER
);

-- Table 2: Draft pick data
-- Source: draft_data_public.FDN.PremierDraft.csv
-- Each row is a single pick. They are held together through draft id
CREATE TABLE IF NOT EXISTS draft_picks (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    expansion TEXT,
    event_type TEXT,
    draft_id TEXT,
    draft_time TEXT,
    rank TEXT,
    event_match_wins INTEGER,
    event_match_losses INTEGER,
    pack_number INTEGER,
    pick_number INTEGER,
    pick TEXT,
    pick_maindeck_rate REAL,
    pick_sideboard_in_rate REAL,
    user_n_games_bucket INTEGER,
    user_win_rate_bucket REAL
);

-- Table 3: Game data
-- Source: game_data_public.FDN.PremierDraft.csv
-- Each row is a game played
CREATE TABLE IF NOT EXISTS games (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    expansion TEXT,
    event_type TEXT,
    draft_id TEXT,
    draft_time TEXT,
    game_time TEXT,
    build_index INTEGER,
    match_number INTEGER,
    game_number INTEGER,
    rank TEXT,
    opp_rank TEXT,
    main_colors TEXT,
    splash_colors TEXT,
    on_play INTEGER,
    num_mulligans INTEGER,
    opp_num_mulligans INTEGER,
    opp_colors TEXT,
    num_turns INTEGER,
    won INTEGER,
    user_n_games INTEGER,
    user_win_rate REAL
);

-- Table 4: Card performance statistics
-- Mirrors exactly what is shown on 17lands
-- Built primarily from the game data
-- One row per card in FDN set
CREATE TABLE IF NOT EXISTS card_stats (
    card_name TEXT PRIMARY KEY,
    -- Draft metrics (from draft_picks table)
    num_picked INTEGER, -- # Picked: times card was drafted
    ata REAL, -- Average Taken At
    md_rate REAL, -- % How often it makes the maindeck
    -- Game metrics (from games table)
    gp_num INTEGER, -- # GP: games where card was in deck
    gp_wr REAL, -- GP WR: win rate when in deck
    oh_num INTEGER, -- # OH: games where card was in opening hand
    oh_wr REAL, -- OH WR: win rate in opening hand
    gd_num INTEGER, -- # GD: games where card was drawn after opener
    gd_wr REAL, -- GD WR: win rate when drawn after opener
    gih_num INTEGER, -- # GIH: games where card was ever in hand
    gih_wr REAL, -- GIH WR: win rate when ever in hand (main metric)
    gns_num INTEGER, -- # GNS: games where card was in deck but never seen
    gns_wr REAL, -- GNS WR: win rate when never drawn
    iih REAL -- IIH: GIH WR minus GNS WR (improvement in hand)
);