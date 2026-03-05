FactoryBot.define do
  factory :role do
    sequence(:name) { |n| "Role#{n}" }
    sequence(:code) { |n| n }
  end
end
