require 'rails_helper'

RSpec.describe Role, type: :model do
  let(:role_params) do
    {
      name: "admin",
      code: 1
    }
  end

  describe "validations" do
    it "is valid with valid attributes" do
      role = Role.new(role_params)
      expect(role).to be_valid
    end

    it "is not valid without a name" do
      role = Role.new(role_params.except(:name))
      expect(role).not_to be_valid
    end

    it "is not valid with a duplicate name" do
      Role.create!(role_params)
      duplicate_role = Role.new(role_params)
      expect(duplicate_role).not_to be_valid
      expect(duplicate_role.errors[:name]).to include("has already been taken")
    end

    it "is not valid without a code" do
      role = Role.new(role_params.except(:code))
      expect(role).not_to be_valid
    end

    it "is not valid with a duplicate code" do
      Role.create!(role_params.merge(name: "another_role"))
      duplicate_role = Role.new(role_params)
      expect(duplicate_role).not_to be_valid
      expect(duplicate_role.errors[:code]).to include("has already been taken")
    end
  end

  describe "associations" do
    it "has many role_users" do
      role = Role.new(role_params)
      expect(role.role_users).to be_a(ActiveRecord::Associations::CollectionProxy)
    end

    it "has many users through role_users" do
      role = Role.new(role_params)
      expect(role.users).to be_a(ActiveRecord::Associations::CollectionProxy)
    end
  end
end
