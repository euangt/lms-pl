class Selection < ApplicationRecord
  class LateSelectionError < StandardError; end

  enum :outcome, { pending: 0, progressed: 1, eliminated: 2 }, prefix: true

  belongs_to :entry
  belongs_to :gameweek
  belongs_to :team
  belongs_to :match

  validates :entry_id, uniqueness: { scope: :gameweek_id }
  validates :gameweek_number, numericality: { greater_than: 0, only_integer: true }
  validate :match_belongs_to_gameweek
  validate :team_in_match
  validate :team_not_reused_in_20_week_window

  before_validation :assign_gameweek_number, if: -> { gameweek.present? && gameweek_number.blank? }
  after_commit :broadcast_dashboard_refresh

  def kickoff_closed?(current_time = Time.current)
    match.kickoff_at <= current_time
  end

  private

  def assign_gameweek_number
    self.gameweek_number = gameweek.number
  end

  def match_belongs_to_gameweek
    return if match.blank? || gameweek.blank?
    return if match.gameweek_id == gameweek_id

    errors.add(:match_id, "must belong to selected gameweek")
  end

  def team_in_match
    return if match.blank? || team.blank?
    return if match.includes_team?(team_id)

    errors.add(:team_id, "must be one of the teams in the selected match")
  end

  def team_not_reused_in_20_week_window
    return if entry_id.blank? || team_id.blank? || gameweek_number.blank?

    window_start = gameweek_number - 19
    exists = self.class
      .where(entry_id: entry_id, team_id: team_id)
      .where(gameweek_number: window_start..gameweek_number)
      .where.not(id: id)
      .exists?

    return unless exists

    errors.add(:team_id, "cannot be reused within a 20-gameweek window")
  end

  def broadcast_dashboard_refresh
    entry.season.broadcast_dashboard_refresh!
  end
end
