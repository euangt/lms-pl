class Match < ApplicationRecord
  enum :result_status, { pending: 0, finalized: 1 }, prefix: true

  belongs_to :gameweek
  belongs_to :home_team, class_name: "Team", inverse_of: :home_matches
  belongs_to :away_team, class_name: "Team", inverse_of: :away_matches

  has_many :selections, dependent: :restrict_with_error

  validates :kickoff_at, presence: true
  validates :home_team_id, comparison: { other_than: :away_team_id }
  validates :home_score, numericality: { greater_than_or_equal_to: 0, only_integer: true }, allow_nil: true
  validates :away_score, numericality: { greater_than_or_equal_to: 0, only_integer: true }, allow_nil: true

  def includes_team?(team_id)
    [ home_team_id, away_team_id ].include?(team_id)
  end

  def team_result(team_id)
    return :pending unless result_status_finalized?
    return :invalid unless includes_team?(team_id)

    return :draw if home_score == away_score

    winner_is_home = home_score > away_score
    team_is_home = team_id == home_team_id

    winner_is_home == team_is_home ? :win : :loss
  end
end
