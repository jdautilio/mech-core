require 'rails_helper'

RSpec.describe User, type: :model do
  let(:user_params) do
    {
      email: "email@test.com",
      password: "password123",
      password_confirmation: "password123",
      first_name: "John",
      last_name: "Doe",
      national_id: "12345678",
      phone_number: "(11) 412-3456"
    }
  end

  describe "validations" do
    it "is valid with valid attributes" do
      user = User.new(user_params)
      expect(user).to be_valid
    end

    it "is not valid without an email" do
      user = User.new(user_params.except(:email))
      expect(user).not_to be_valid
    end

    it "is not valid with an invalid email format" do
      user = User.new(user_params.merge(email: "invalid_email"))
      expect(user).not_to be_valid
    end

    it "is not valid without a password" do
      user = User.new(user_params.except(:password))
      expect(user).not_to be_valid
    end

    it "is valid without a password confirmation" do
      user = User.new(user_params.except(:password_confirmation))
      expect(user).to be_valid
    end

    it "is not valid if password and password confirmation do not match" do
      user = User.new(user_params.merge(password_confirmation: "different_password"))
      expect(user).not_to be_valid
    end

    it "is not valid with a duplicate email" do
      User.create!(user_params)
      duplicate_user = User.new(user_params)
      expect(duplicate_user).not_to be_valid
      expect(duplicate_user.errors[:email]).to include("has already been taken")
    end

    it "is not valid with a duplicate national_id" do
      User.create!(user_params)
      duplicate_user = User.new(user_params.merge(email: "other@test.com"))
      expect(duplicate_user).not_to be_valid
      expect(duplicate_user.errors[:national_id]).to include("has already been taken")
    end
  end

  describe "validations" do
    it "has many roles" do
      user = User.new(user_params)
      role = create(:role)

      user.roles << role

      expect(user.roles).to match_array([role])
    end
  end
end
