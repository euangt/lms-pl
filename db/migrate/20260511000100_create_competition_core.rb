class CreateCompetitionCore < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :name, null: false
      t.string :email, null: false

      t.timestamps
    end

    add_index :users, :email, unique: true

    create_table :seasons do |t|
      t.string :name, null: false
      t.integer :entry_fee_pence, null: false, default: 1000
      t.integer :status, null: false, default: 0
      t.date :starts_on
      t.date :ends_on

      t.timestamps
    end

    add_check_constraint :seasons, "entry_fee_pence > 0", name: "chk_seasons_entry_fee_positive"

    create_table :teams do |t|
      t.string :name, null: false
      t.string :short_name, null: false
      t.string :code, null: false

      t.timestamps
    end

    add_index :teams, :code, unique: true

    create_table :gameweeks do |t|
      t.references :season, null: false, foreign_key: true
      t.integer :number, null: false
      t.datetime :starts_at, null: false
      t.datetime :ends_at
      t.integer :evaluation_state, null: false, default: 0
      t.datetime :evaluated_at

      t.timestamps
    end

    add_index :gameweeks, [ :season_id, :number ], unique: true
    add_check_constraint :gameweeks, "number > 0", name: "chk_gameweeks_number_positive"

    create_table :matches do |t|
      t.references :gameweek, null: false, foreign_key: true
      t.references :home_team, null: false, foreign_key: { to_table: :teams }
      t.references :away_team, null: false, foreign_key: { to_table: :teams }
      t.datetime :kickoff_at, null: false
      t.integer :home_score
      t.integer :away_score
      t.integer :result_status, null: false, default: 0

      t.timestamps
    end

    add_check_constraint :matches, "home_team_id <> away_team_id", name: "chk_matches_distinct_teams"
    add_check_constraint :matches, "home_score IS NULL OR home_score >= 0", name: "chk_matches_home_score_non_negative"
    add_check_constraint :matches, "away_score IS NULL OR away_score >= 0", name: "chk_matches_away_score_non_negative"

    create_table :entries do |t|
      t.references :user, null: false, foreign_key: true
      t.references :season, null: false, foreign_key: true
      t.integer :status, null: false, default: 0
      t.datetime :paid_at
      t.datetime :eliminated_at
      t.string :eliminated_reason
      t.references :eliminated_gameweek, foreign_key: { to_table: :gameweeks }

      t.timestamps
    end

    add_index :entries, [ :user_id, :season_id ], unique: true

    create_table :selections do |t|
      t.references :entry, null: false, foreign_key: true
      t.references :gameweek, null: false, foreign_key: true
      t.references :team, null: false, foreign_key: true
      t.references :match, null: false, foreign_key: true
      t.integer :gameweek_number, null: false
      t.integer :outcome, null: false, default: 0
      t.datetime :processed_at

      t.timestamps
    end

    add_index :selections, [ :entry_id, :gameweek_id ], unique: true
    add_check_constraint :selections, "gameweek_number > 0", name: "chk_selections_gameweek_number_positive"

    add_reference :seasons, :winner_entry, foreign_key: { to_table: :entries }
  end
end
