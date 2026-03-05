ActiveRecord::Base.transaction do
  ["Admin", "Mechanic", "Customer"].each do |role|
    Role.find_or_create_by!(name: role)
  end

  if Rails.env.development?
    User.find_or_create_by!(
      email: "admin@test.com",
      password: "dfdfdfdf",
      first_name: "Admin",
      last_name: "Test"
    )
  end
end
