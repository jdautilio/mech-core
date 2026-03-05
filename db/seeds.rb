ActiveRecord::Base.transaction do
  ROLES = ["Admin", "Mechanic", "Customer"]

  ROLES.each do |role|
    Role.find_or_create_by!(name: role)
  end

  if Rails.env.development?
    User.find_or_create_by!(email: "admin@test.com") do |user|
      user.password   = "dfdfdfdf"
      user.first_name = "admin"
      user.last_name  = "test"
    end
  end
end
