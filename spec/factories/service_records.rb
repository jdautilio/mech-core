FactoryBot.define do
  factory :service_record do
    vehicle
    mechanic { association :user }

    milage { 50_000 }

    service_type { "Oil Change" }
    description { "Changed oil and filter" }
    internal_notes { "Test internal notes" }
    customer_notes { "Test customer notes" }

    labor_cost  { 100.00 }
    parts_cost  { 50.00 }
    total_cost  { labor_cost + parts_cost }
    amount_paid { [0.00, upper_bound * 0.5, upper_bound].sample.round(2) }
  end
end

def upper_bound(labor_cost, parts_cost, total_cost)
  if total_cost.present?
    total_cost
  elsif labor_cost.present? || parts_cost.present?
    [labor_cost, parts_cost].compact.sum
  else
    100.00
  end
end
