class Season < ApplicationRecord
  enum :status, { pending: 0, active: 1, finished: 2, wiped_out: 3 }, prefix: true

  belongs_to :winner_entry, class_name: "Entry", optional: true

  has_many :gameweeks, -> { order(:number) }, dependent: :destroy
  has_many :entries, dependent: :destroy
  has_many :users, through: :entries

  validates :name, presence: true
  validates :entry_fee_pence, numericality: { greater_than: 0, only_integer: true }
end
