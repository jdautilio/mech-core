FactoryBot.define do
  factory :user do
    sequence(:email)       { |n| "user#{n}@example.com" }
    password               { "password123" }
    password_confirmation  { "password123" }

    sequence(:first_name)  { |n| "John#{n}" }
    last_name              { "Test" }
    sequence(:national_id) { |n| "1234567#{n}" }

    phone_number { "(11) 412-3456" }
  end
end
