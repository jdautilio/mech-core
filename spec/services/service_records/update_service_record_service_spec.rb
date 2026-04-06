require "rails_helper"

RSpec.describe ServiceRecords::UpdateServiceRecordService do
  let(:service_record) { create(:service_record) }

  describe ".call" do
    context "with valid params" do
      it "returns a successful result" do
        result = described_class.call(service_record, { service_title: "Tire Rotation" })
        expect(result).to be_success
      end

      it "updates the service record's attributes" do
        described_class.call(service_record, { service_title: "Tire Rotation" })
        expect(service_record.reload.service_type).to eq("Tire Rotation")
      end

      it "returns the updated record as result.data" do
        result = described_class.call(service_record, { service_title: "Tire Rotation" })
        expect(result.data).to eq(service_record)
        expect(result.data.service_type).to eq("Tire Rotation")
      end

      it "only changes the provided fields" do
        original_description = service_record.description
        described_class.call(service_record, { service_title: "Tire Rotation" })
        expect(service_record.reload.description).to eq(original_description)
      end

      it "updates the optional dates" do
        described_class.call(
          service_record,
          { start_date: "2026-04-10", finish_date: "2026-04-12" }
        )
        expect(service_record.reload.start_date).to eq(Date.new(2026, 4, 10))
        expect(service_record.reload.finish_date).to eq(Date.new(2026, 4, 12))
      end
    end

    context "with invalid params" do
      it "returns a failed result when cost is negative" do
        result = described_class.call(service_record, { labor_cost: -50 })
        expect(result).not_to be_success
      end

      it "returns errors in result.errors" do
        result = described_class.call(service_record, { labor_cost: -50 })
        expect(result.errors).not_to be_empty
      end

      it "returns ApiError instances in errors" do
        result = described_class.call(service_record, { labor_cost: -50 })
        expect(result.errors.first).to be_a(ApiError)
      end

      it "does not update the record" do
        original_cost = service_record.labor_cost
        described_class.call(service_record, { labor_cost: -50 })
        expect(service_record.reload.labor_cost).to eq(original_cost)
      end
    end
  end
end
