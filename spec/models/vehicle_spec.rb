require 'rails_helper'

RSpec.describe Vehicle, type: :model do
  let(:params) do
    {
      owner: create(:user),
      license_plate: "ABC-1234",
      brand: "Toyota",
      model: "Corolla",
      year: 2020,
      color: "Red"
    }
  end

  describe "validations" do
    subject { Vehicle.new(params) }

    it "is valid with valid attributes" do
      expect(subject).to be_valid
    end

    it "is valid without license_plate" do
      subject.license_plate = nil
      expect(subject).not_to be_valid
    end

    it "is not valid with a duplicate license_plate" do
      Vehicle.create!(params)
      duplicate_vehicle = Vehicle.new(params)
      expect(duplicate_vehicle).not_to be_valid
      expect(duplicate_vehicle.errors[:license_plate]).to include("has already been taken")
    end
  end
end
