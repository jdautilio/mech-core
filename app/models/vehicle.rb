class Vehicle < ApplicationRecord
  validates :license_plate, uniqueness: { case_sensitive: false }, allow_nil: true

  belongs_to :owner, class_name: "User"
end
