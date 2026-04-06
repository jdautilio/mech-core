require "rails_helper"

RSpec.describe Vehicles::CreateVehicleService do
  let(:user) { create(:user) }

  describe ".call" do
    context "with valid params" do
      let(:params) do
        {
          user_id: user.id,
          brand: "Toyota",
          model: "Corolla",
          year: 2021,
          color: "White",
          license_plate: "ABC-001"
        }
      end

      it "returns a successful result" do
        result = described_class.call(params)
        expect(result).to be_success
      end

      it "persists the vehicle" do
        expect { described_class.call(params) }.to change(Vehicle, :count).by(1)
      end

      it "associates the vehicle with the user" do
        result = described_class.call(params)
        expect(result.data.user).to eq(user)
      end

      it "returns the created vehicle as result.data" do
        result = described_class.call(params)
        expect(result.data).to be_a(Vehicle)
        expect(result.data).to be_persisted
      end

      it "creates a placeholder associated user when no user_id is provided" do
        result = described_class.call(
          params.except(:user_id).merge(
            user_attributes: {
              first_name: "Jane",
              last_name: "Driver",
              phone_number: "12345"
            }
          )
        )

        expect(result).to be_success
        expect(result.data.user).to be_present
        expect(result.data.user.first_name).to eq("Jane")
      end

      it "reuses an existing user when the email already exists" do
        existing_user = create(:user, email: "jane@example.com", national_id: nil)

        result = described_class.call(
          params.except(:user_id).merge(
            user_attributes: {
              first_name: "Jane",
              email: "jane@example.com"
            }
          )
        )

        expect(result).to be_success
        expect(result.data.user).to eq(existing_user)
      end
    end

    context "with a duplicate license plate" do
      let!(:existing) { create(:vehicle, owner: user, license_plate: "DUP-123") }

      it "returns a failed result" do
        result = described_class.call({ user_id: user.id, license_plate: "DUP-123" })
        expect(result).not_to be_success
      end

      it "returns errors in result.errors" do
        result = described_class.call({ user_id: user.id, license_plate: "DUP-123" })
        expect(result.errors).not_to be_empty
      end

      it "returns ApiError instances in errors" do
        result = described_class.call({ user_id: user.id, license_plate: "DUP-123" })
        expect(result.errors.first).to be_a(ApiError)
      end

      it "errors serialize with code, message and detail keys" do
        result = described_class.call({ user_id: user.id, license_plate: "DUP-123" })
        error_hash = result.errors.first.to_h
        expect(error_hash).to include(:code, :message, :detail)
      end

      it "does not persist the vehicle" do
        expect { described_class.call({ user_id: user.id, license_plate: "DUP-123" }) }
          .not_to change(Vehicle, :count)
      end

      it "does not leave behind a created user when vehicle creation fails" do
        params = {
          license_plate: "DUP-123",
          user_attributes: {
            first_name: "Jane",
            email: "jane.driver@example.com"
          }
        }

        expect { described_class.call(params) }.not_to change(User, :count)
      end
    end
  end
end
