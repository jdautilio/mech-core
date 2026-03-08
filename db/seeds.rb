ActiveRecord::Base.transaction do
  Role::DEFAULTS.each do |default|
    Role.find_or_create_by!(name: default[:name]) do |r|
      r.code = default[:code]
    end
  end

  if Rails.env.development?
    superadmin = User.find_or_create_by!(email: "superadmin@test.com") do |user|
      user.password   = "dfdfdfdf"
      user.first_name = "Superadmin"
      user.last_name  = "Test"
    end

    superadmin.roles = [Role.find_by(name: "superadmin")]

    admin = User.find_or_create_by!(email: "admin@test.com") do |user|
      user.password   = "dfdfdfdf"
      user.first_name = "Admin"
      user.last_name  = "Test"
    end

    admin.roles = [Role.find_by(name: "admin")]
  end
end
