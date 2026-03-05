class User < ApplicationRecord
  has_secure_password

  validates :email, uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP }

  validates :national_id, uniqueness: true, allow_nil: true

  has_many :role_users, dependent: :destroy
  has_many :roles, through: :role_users
  has_many :vehicles, inverse_of: :owner, dependent: :destroy

  normalizes :email, with: ->(e) { e.strip.downcase }
end
