class CompetitionsController < ApplicationController
  def show
    @season = Season
      .includes(entries: :user)
      .includes(gameweeks: { matches: [:home_team, :away_team] })
      .order(created_at: :desc)
      .first

    return if @season.blank?

    @current_gameweek = @season.gameweeks.find(&:evaluation_state_pending?) || @season.gameweeks.max_by(&:number)
    @entries = @season.entries.includes(:user).order(created_at: :asc)
    @active_entries = @entries.select { |entry| entry.status_active? || entry.status_winner? }
    @eliminated_entries = @entries.select(&:status_eliminated?)

    @pot_pence = @season.entries.count * @season.entry_fee_pence
    @deadline_at = @current_gameweek&.matches&.select { |match| match.kickoff_at.future? }&.min_by(&:kickoff_at)&.kickoff_at
  end
end
