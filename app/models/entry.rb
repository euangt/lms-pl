class Entry < ApplicationRecord
  enum :status, { active: 0, eliminated: 1, winner: 2 }, prefix: true

  belongs_to :user
  belongs_to :season
  belongs_to :eliminated_gameweek, class_name: "Gameweek", optional: true

  has_many :selections, dependent: :destroy

  validates :user_id, uniqueness: { scope: :season_id }

  scope :currently_active, -> { where(status: statuses[:active]) }
end
