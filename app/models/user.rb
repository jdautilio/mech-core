class User < ApplicationRecord
  has_secure_password

  validates :email, uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP },
                    allow_nil: true

  validates :national_id, uniqueness: true, allow_nil: true

  has_many :role_users, dependent: :destroy
  has_many :roles, through: :role_users
  has_many :vehicles, foreign_key: :owner_id, inverse_of: :user, dependent: :destroy

  normalizes :email, with: ->(e) { e.present? ? e.strip.downcase : e }

  scope :with_role, ->(role_name) {
    joins(:roles).where(roles: { name: role_name })
  }

  scope :with_roles, ->(role_names) {
    joins(:roles).where(roles: { name: role_names }).distinct
  }

  def has_role?(role_name)
    roles.exists?(name: role_name.to_s.downcase)
  end
end
