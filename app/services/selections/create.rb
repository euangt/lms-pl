module Selections
  class Create
    class LateSelectionError < StandardError; end
    class ForbiddenSelectionError < StandardError; end

    def initialize(entry:, gameweek:, team:, match:, now: Time.current)
      @entry = entry
      @gameweek = gameweek
      @team = team
      @match = match
      @now = now
    end

    def call
      raise ForbiddenSelectionError, "entry is not active" unless entry.status_active?
      raise ForbiddenSelectionError, "entry does not belong to this season" unless entry.season_id == gameweek.season_id
      raise LateSelectionError, "selection window is closed for this match" if match.kickoff_at <= now

      Selection.create!(
        entry: entry,
        gameweek: gameweek,
        team: team,
        match: match
      )
    end

    private

    attr_reader :entry, :gameweek, :team, :match, :now
  end
end
