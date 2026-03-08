require "rails_helper"

RSpec.describe Vehicles::CreateVehicleService do
  let(:owner) { create(:user) }

  describe ".call" do
    context "with valid params" do
      let(:params) { { owner_id: owner.id, brand: "Toyota", model: "Corolla", year: 2021, color: "White", license_plate: "ABC-001" } }

      it "returns a successful result" do
        result = described_class.call(params)
        expect(result).to be_success
      end

      it "persists the vehicle" do
        expect { described_class.call(params) }.to change(Vehicle, :count).by(1)
      end

      it "associates the vehicle with the owner" do
        result = described_class.call(params)
        expect(result.data.owner).to eq(owner)
      end

      it "returns the created vehicle as result.data" do
        result = described_class.call(params)
        expect(result.data).to be_a(Vehicle)
        expect(result.data).to be_persisted
      end

      it "allows creation without a license plate" do
        result = described_class.call(params.except(:license_plate))
        expect(result).to be_success
      end
    end

    context "with a duplicate license plate" do
      let!(:existing) { create(:vehicle, owner: owner, license_plate: "DUP-123") }

      it "returns a failed result" do
        result = described_class.call({ owner_id: owner.id, license_plate: "DUP-123" })
        expect(result).not_to be_success
      end

      it "returns errors in result.errors" do
        result = described_class.call({ owner_id: owner.id, license_plate: "DUP-123" })
        expect(result.errors).not_to be_empty
      end

      it "returns ApiError instances in errors" do
        result = described_class.call({ owner_id: owner.id, license_plate: "DUP-123" })
        expect(result.errors.first).to be_a(ApiError)
      end

      it "errors serialize with code, message and detail keys" do
        result = described_class.call({ owner_id: owner.id, license_plate: "DUP-123" })
        error_hash = result.errors.first.to_h
        expect(error_hash).to include(:code, :message, :detail)
      end

      it "does not persist the vehicle" do
        expect { described_class.call({ owner_id: owner.id, license_plate: "DUP-123" }) }
          .not_to change(Vehicle, :count)
      end
    end
  end
end
