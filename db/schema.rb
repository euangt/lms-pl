# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_05_11_000200) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "btree_gist"
  enable_extension "pg_catalog.plpgsql"

  create_table "entries", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "eliminated_at"
    t.bigint "eliminated_gameweek_id"
    t.string "eliminated_reason"
    t.datetime "paid_at"
    t.bigint "season_id", null: false
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["eliminated_gameweek_id"], name: "index_entries_on_eliminated_gameweek_id"
    t.index ["season_id"], name: "index_entries_on_season_id"
    t.index ["user_id", "season_id"], name: "index_entries_on_user_id_and_season_id", unique: true
    t.index ["user_id"], name: "index_entries_on_user_id"
  end

  create_table "gameweeks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "ends_at"
    t.datetime "evaluated_at"
    t.integer "evaluation_state", default: 0, null: false
    t.integer "number", null: false
    t.bigint "season_id", null: false
    t.datetime "starts_at", null: false
    t.datetime "updated_at", null: false
    t.index ["season_id", "number"], name: "index_gameweeks_on_season_id_and_number", unique: true
    t.index ["season_id"], name: "index_gameweeks_on_season_id"
    t.check_constraint "number > 0", name: "chk_gameweeks_number_positive"
  end

  create_table "matches", force: :cascade do |t|
    t.integer "away_score"
    t.bigint "away_team_id", null: false
    t.datetime "created_at", null: false
    t.bigint "gameweek_id", null: false
    t.integer "home_score"
    t.bigint "home_team_id", null: false
    t.datetime "kickoff_at", null: false
    t.integer "result_status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["away_team_id"], name: "index_matches_on_away_team_id"
    t.index ["gameweek_id"], name: "index_matches_on_gameweek_id"
    t.index ["home_team_id"], name: "index_matches_on_home_team_id"
    t.check_constraint "away_score IS NULL OR away_score >= 0", name: "chk_matches_away_score_non_negative"
    t.check_constraint "home_score IS NULL OR home_score >= 0", name: "chk_matches_home_score_non_negative"
    t.check_constraint "home_team_id <> away_team_id", name: "chk_matches_distinct_teams"
  end

  create_table "seasons", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "ends_on"
    t.integer "entry_fee_pence", default: 1000, null: false
    t.string "name", null: false
    t.date "starts_on"
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.bigint "winner_entry_id"
    t.index ["winner_entry_id"], name: "index_seasons_on_winner_entry_id"
    t.check_constraint "entry_fee_pence > 0", name: "chk_seasons_entry_fee_positive"
  end

  create_table "selections", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "entry_id", null: false
    t.bigint "gameweek_id", null: false
    t.integer "gameweek_number", null: false
    t.bigint "match_id", null: false
    t.integer "outcome", default: 0, null: false
    t.datetime "processed_at"
    t.bigint "team_id", null: false
    t.virtual "team_reuse_window", type: :int4range, as: "int4range(gameweek_number, (gameweek_number + 20), '[)'::text)", stored: true
    t.datetime "updated_at", null: false
    t.index ["entry_id", "gameweek_id"], name: "index_selections_on_entry_id_and_gameweek_id", unique: true
    t.index ["entry_id"], name: "index_selections_on_entry_id"
    t.index ["gameweek_id"], name: "index_selections_on_gameweek_id"
    t.index ["match_id"], name: "index_selections_on_match_id"
    t.index ["team_id"], name: "index_selections_on_team_id"
    t.check_constraint "gameweek_number > 0", name: "chk_selections_gameweek_number_positive"
    t.exclusion_constraint "entry_id WITH =, team_id WITH =, team_reuse_window WITH &&", using: :gist, name: "ex_selections_team_reuse_20_weeks"
  end

  create_table "teams", force: :cascade do |t|
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.string "short_name", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_teams_on_code", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "entries", "gameweeks", column: "eliminated_gameweek_id"
  add_foreign_key "entries", "seasons"
  add_foreign_key "entries", "users"
  add_foreign_key "gameweeks", "seasons"
  add_foreign_key "matches", "gameweeks"
  add_foreign_key "matches", "teams", column: "away_team_id"
  add_foreign_key "matches", "teams", column: "home_team_id"
  add_foreign_key "seasons", "entries", column: "winner_entry_id"
  add_foreign_key "selections", "entries"
  add_foreign_key "selections", "gameweeks"
  add_foreign_key "selections", "matches"
  add_foreign_key "selections", "teams"
end
