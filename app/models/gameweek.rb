class Gameweek < ApplicationRecord
  enum :evaluation_state, { pending: 0, evaluated: 1 }, prefix: true

  belongs_to :season

  has_many :matches, dependent: :destroy
  has_many :selections, dependent: :destroy

  validates :number, numericality: { greater_than: 0, only_integer: true }, uniqueness: { scope: :season_id }
  validates :starts_at, presence: true
end
