require 'rails_helper'

RSpec.describe RoleUser, type: :model do
  let(:params) do
    {
      role: create(:role),
      user: create(:user)
    }
  end
  describe "validations" do
    it "is valid with valid attributes" do
      role_user = RoleUser.new(params)
      expect(role_user).to be_valid
    end

    it "is not valid without a role" do
      role_user = RoleUser.new(params.except(:role))
      expect(role_user).not_to be_valid
    end

    it "is not valid without a user" do
      role_user = RoleUser.new(params.except(:user))
      expect(role_user).not_to be_valid
    end

    it "is not valid with a duplicate user and role combination" do
      RoleUser.create!(params)
      duplicate_role_user = RoleUser.new(params)
      expect(duplicate_role_user).not_to be_valid
      expect(duplicate_role_user.errors[:user_id]).to include("has already been taken")
    end
  end

  describe "associations" do
    it "belongs to a user" do
      role_user = RoleUser.new(params)
      expect(role_user.user).to be_a(User)
    end

    it "belongs to a role" do
      role_user = RoleUser.new(params)
      expect(role_user.role).to be_a(Role)
    end
  end
end
