class User < ApplicationRecord
  has_many :entries, dependent: :destroy
  has_many :seasons, through: :entries

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
end
