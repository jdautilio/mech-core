require "rails_helper"

RSpec.describe Vehicles::UpdateVehicleService do
  let(:user)    { create(:user) }
  let(:vehicle) { create(:vehicle, owner: user, color: "Red", brand: "Toyota") }

  describe ".call" do
    context "with valid params" do
      it "returns a successful result" do
        result = described_class.call(vehicle, { color: "Blue" })
        expect(result).to be_success
      end

      it "updates the vehicle's attributes" do
        described_class.call(vehicle, { color: "Blue" })
        expect(vehicle.reload.color).to eq("Blue")
      end

      it "returns the updated vehicle as result.data" do
        result = described_class.call(vehicle, { color: "Blue" })
        expect(result.data).to eq(vehicle)
        expect(result.data.color).to eq("Blue")
      end

      it "only changes the provided fields" do
        described_class.call(vehicle, { color: "Blue" })
        expect(vehicle.reload.brand).to eq("Toyota")
      end

      it "updates the associated user when nested user attributes are provided" do
        described_class.call(vehicle, { user_attributes: { first_name: "Updated" } })
        expect(vehicle.reload.user.first_name).to eq("Updated")
      end
    end

    context "with a duplicate license plate" do
      let!(:other_vehicle) { create(:vehicle, license_plate: "DUP-456") }

      it "returns a failed result" do
        result = described_class.call(vehicle, { license_plate: "DUP-456" })
        expect(result).not_to be_success
      end

      it "returns errors in result.errors" do
        result = described_class.call(vehicle, { license_plate: "DUP-456" })
        expect(result.errors).not_to be_empty
      end

      it "returns ApiError instances in errors" do
        result = described_class.call(vehicle, { license_plate: "DUP-456" })
        expect(result.errors.first).to be_a(ApiError)
      end

      it "errors serialize with code, message and detail keys" do
        result = described_class.call(vehicle, { license_plate: "DUP-456" })
        error_hash = result.errors.first.to_h
        expect(error_hash).to include(:code, :message, :detail)
      end

      it "does not update the vehicle" do
        original_plate = vehicle.license_plate
        described_class.call(vehicle, { license_plate: "DUP-456" })
        expect(vehicle.reload.license_plate).to eq(original_plate)
      end
    end
  end
end
