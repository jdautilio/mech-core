FactoryBot.define do
  factory :service_record do
    vehicle
    mechanic { association :user }

    milage { 50_000 }

    service_type   { "Oil Change" }
    description    { "Changed oil and filter" }
    start_date     { Date.new(2026, 4, 1) }
    finish_date    { Date.new(2026, 4, 2) }
    internal_notes { "Test internal notes" }
    customer_notes { "Test customer notes" }

    labor_cost  { 100.00 }
    parts_cost  { 50.00 }
    total_cost  { labor_cost + parts_cost }
    amount_paid { total_cost }
    paid        { false }
  end
end
