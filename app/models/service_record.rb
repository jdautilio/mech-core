class ServiceRecord < ApplicationRecord
  belongs_to :vehicle
  belongs_to :mechanic, class_name: "User", optional: true

  validates :labor_cost, :parts_cost, :total_cost, :amount_paid,
            numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  def as_json(options = nil)
    super(options).merge("service_title" => service_type)
  end
end
