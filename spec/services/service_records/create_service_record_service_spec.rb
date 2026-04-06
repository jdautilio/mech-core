require "rails_helper"

RSpec.describe ServiceRecords::CreateServiceRecordService do
  let(:vehicle)  { create(:vehicle) }
  let(:mechanic) { create(:user) }

  describe ".call" do
    context "with valid params" do
      let(:params) do
        {
          vehicle_id: vehicle.id,
          mechanic_id: mechanic.id,
          service_title: "Oil Change",
          description: "Changed oil and filter",
          start_date: "2026-04-01",
          finish_date: "2026-04-02",
          labor_cost: 100.00,
          parts_cost: 50.00,
          total_cost: 150.00,
          amount_paid: 150.00
        }
      end

      it "returns a successful result" do
        result = described_class.call(params)
        expect(result).to be_success
      end

      it "persists the service record" do
        expect { described_class.call(params) }.to change(ServiceRecord, :count).by(1)
      end

      it "associates the record with the vehicle" do
        result = described_class.call(params)
        expect(result.data.vehicle).to eq(vehicle)
      end

      it "associates the record with the mechanic" do
        result = described_class.call(params)
        expect(result.data.mechanic).to eq(mechanic)
      end

      it "returns the created record as result.data" do
        result = described_class.call(params)
        expect(result.data).to be_a(ServiceRecord)
        expect(result.data).to be_persisted
      end

      it "allows creation without a mechanic" do
        result = described_class.call(params.except(:mechanic_id))
        expect(result).to be_success
      end

      it "persists the optional start and finish dates" do
        result = described_class.call(params)
        expect(result.data.start_date).to eq(Date.new(2026, 4, 1))
        expect(result.data.finish_date).to eq(Date.new(2026, 4, 2))
      end
    end

    context "with invalid params" do
      it "returns a failed result when vehicle is missing" do
        result = described_class.call({ service_title: "Oil Change" })
        expect(result).not_to be_success
      end

      it "returns errors in result.errors" do
        result = described_class.call({ service_title: "Oil Change" })
        expect(result.errors).not_to be_empty
      end

      it "returns ApiError instances in errors" do
        result = described_class.call({ service_title: "Oil Change" })
        expect(result.errors.first).to be_a(ApiError)
      end

      it "does not persist the record" do
        expect { described_class.call({ service_title: "Oil Change" }) }
          .not_to change(ServiceRecord, :count)
      end

      it "returns a failed result when cost is negative" do
        result = described_class.call({ vehicle_id: vehicle.id, labor_cost: -10 })
        expect(result).not_to be_success
      end
    end
  end
end
