class Vehicle < ApplicationRecord
  validates :license_plate, presence: true,
                           uniqueness: { case_sensitive: false }

  belongs_to :user, class_name: "User", foreign_key: :owner_id, inverse_of: :vehicles

  alias_method :owner, :user
  alias_method :owner=, :user=

  def as_json(options = nil)
    super(options).merge(
      "user_id" => owner_id,
      "user" => user&.slice("id", "first_name", "last_name", "email", "phone_number", "national_id")
    )
  end
end
