class Season < ApplicationRecord
  enum :status, { pending: 0, active: 1, finished: 2, wiped_out: 3 }, prefix: true

  belongs_to :winner_entry, class_name: "Entry", optional: true

  has_many :gameweeks, -> { order(:number) }, dependent: :destroy
  has_many :entries, dependent: :destroy
  has_many :users, through: :entries

  validates :name, presence: true
  validates :entry_fee_pence, numericality: { greater_than: 0, only_integer: true }

  def broadcast_dashboard_refresh!
    active_entries = entries.includes(:user).where(status: [ Entry.statuses[:active], Entry.statuses[:winner] ]).to_a
    eliminated_entries = entries.includes(:user).where(status: Entry.statuses[:eliminated]).to_a

    current_gameweek = gameweeks.find(&:evaluation_state_pending?) || gameweeks.max_by(&:number)
    deadline_at = current_gameweek&.matches&.select { |match| match.kickoff_at.future? }&.min_by(&:kickoff_at)&.kickoff_at
    pot_pence = entries.count * entry_fee_pence

    broadcast_replace_to(
      "competition_dashboard",
      target: "leaderboard",
      partial: "competitions/leaderboard",
      locals: { active_entries: active_entries, eliminated_entries: eliminated_entries }
    )

    broadcast_replace_to(
      "competition_dashboard",
      target: "prize_pot",
      partial: "competitions/prize_pot",
      locals: { season: self, pot_pence: pot_pence, gameweek: current_gameweek, deadline_at: deadline_at }
    )
  end
end
