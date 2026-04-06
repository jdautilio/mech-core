class Vehicle < ApplicationRecord
  validates :license_plate, uniqueness: { case_sensitive: false }, allow_nil: true

  belongs_to :user, class_name: "User", foreign_key: :owner_id, inverse_of: :vehicles

  alias_method :owner, :user
  alias_method :owner=, :user=

  def as_json(options = nil)
    super(options).merge("user_id" => owner_id)
  end
end
