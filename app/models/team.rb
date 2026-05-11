class Team < ApplicationRecord
  has_many :home_matches, class_name: "Match", foreign_key: :home_team_id, inverse_of: :home_team, dependent: :restrict_with_error
  has_many :away_matches, class_name: "Match", foreign_key: :away_team_id, inverse_of: :away_team, dependent: :restrict_with_error
  has_many :selections, dependent: :restrict_with_error

  validates :name, :short_name, :code, presence: true
  validates :code, uniqueness: true
end
