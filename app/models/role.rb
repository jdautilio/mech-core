class Role < ApplicationRecord
  validates :name, presence: true, uniqueness: { case_sensitive: false }

  has_many :role_users, dependent: :destroy
  has_many :users, through: :role_users
end
