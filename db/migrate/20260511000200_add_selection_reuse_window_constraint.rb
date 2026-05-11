class AddSelectionReuseWindowConstraint < ActiveRecord::Migration[8.1]
  def up
    execute "CREATE EXTENSION IF NOT EXISTS btree_gist"

    execute <<~SQL
      ALTER TABLE selections
      ADD COLUMN team_reuse_window int4range
      GENERATED ALWAYS AS (int4range(gameweek_number, gameweek_number + 20, '[)')) STORED
    SQL

    execute <<~SQL
      ALTER TABLE selections
      ADD CONSTRAINT ex_selections_team_reuse_20_weeks
      EXCLUDE USING gist (
        entry_id WITH =,
        team_id WITH =,
        team_reuse_window WITH &&
      )
    SQL
  end

  def down
    execute <<~SQL
      ALTER TABLE selections
      DROP CONSTRAINT IF EXISTS ex_selections_team_reuse_20_weeks
    SQL

    remove_column :selections, :team_reuse_window
  end
end
