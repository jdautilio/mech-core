FactoryBot.define do
  factory :vehicle do
    owner

    sequence(:license_plate) { |n| "ABC-#{n}" }

    brand { "Toyota" }
    model { "Corolla" }
    year  { 2020 }
    color { "Red" }
  end
end
