class CompetitionsController < ApplicationController
  def show
    @season = Season
      .includes(entries: :user)
      .includes(gameweeks: { matches: [ :home_team, :away_team ] })
      .order(created_at: :desc)
      .first

    return if @season.blank?

    @current_gameweek = @season.gameweeks.find(&:evaluation_state_pending?) || @season.gameweeks.max_by(&:number)
    @entries = @season.entries.includes(:user).order(created_at: :asc)
    @active_entries = @entries.select { |entry| entry.status_active? || entry.status_winner? }
    @eliminated_entries = @entries.select(&:status_eliminated?)

    @pot_pence = @season.entries.count * @season.entry_fee_pence
    @deadline_at = @current_gameweek&.matches&.select { |match| match.kickoff_at.future? }&.min_by(&:kickoff_at)&.kickoff_at

    @selected_entry = @entries.find { |entry| entry.status_active? } || @entries.first
    @used_team_ids = @selected_entry&.selections&.pluck(:team_id)&.uniq || []
    @available_matches = (@current_gameweek&.matches || []).sort_by(&:kickoff_at)
    @match_options = @available_matches.map do |match|
      {
        id: match.id,
        label: "#{match.home_team.short_name} vs #{match.away_team.short_name}",
        kickoff_at: match.kickoff_at,
        locked: match.kickoff_at <= Time.current,
        teams: [
          { id: match.home_team_id, name: match.home_team.name, short_name: match.home_team.short_name },
          { id: match.away_team_id, name: match.away_team.name, short_name: match.away_team.short_name }
        ]
      }
    end
  end
end
