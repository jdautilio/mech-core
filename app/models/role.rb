class Role < ApplicationRecord
  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :code, presence: true, uniqueness: true

  has_many :role_users, dependent: :destroy
  has_many :users, through: :role_users

  DEFAULTS = [
    { name: "superadmin", code: 1 },
    { name: "admin",      code: 2 },
    { name: "mechanic",   code: 3 },
    { name: "customer",   code: 4 }
  ].freeze
end
