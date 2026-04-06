class Vehicle < ApplicationRecord
  SEARCH_COLUMNS = %w[
    vehicles.license_plate
    vehicles.brand
    vehicles.model
    vehicles.color
    users.first_name
    users.last_name
    users.email
    users.phone_number
    users.national_id
  ].freeze

  validates :license_plate, presence: true,
                           uniqueness: { case_sensitive: false }

  belongs_to :user, class_name: "User", foreign_key: :owner_id, inverse_of: :vehicles
  has_many :service_records, dependent: :destroy

  alias_method :owner, :user
  alias_method :owner=, :user=

  scope :search, ->(query) {
    if query.present?
      normalized_query = "%#{sanitize_sql_like(query.strip)}%"
      left_outer_joins(:user).where(
        SEARCH_COLUMNS.map { |column| "#{column} ILIKE :query" }.join(" OR "),
        query: normalized_query
      )
    else
      all
    end
  }

  scope :ordered_by_last_service, -> {
    left_outer_joins(:service_records)
      .group("vehicles.id")
      .order(Arel.sql("MAX(service_records.updated_at) DESC NULLS LAST, vehicles.created_at DESC"))
  }

  def as_json(options = nil)
    super(options).merge(
      "user_id" => owner_id,
      "user" => user&.slice("id", "first_name", "last_name", "email", "phone_number", "national_id")
    )
  end
end
