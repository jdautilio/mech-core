require 'rails_helper'

RSpec.describe ServiceRecord, type: :model do
  subject { ServiceRecord.new(params) }

  let(:params) do
    {
      vehicle: create(:vehicle),
      mechanic: create(:user),
      labor_cost: 100.0,
      parts_cost: 50.0,
      total_cost: 150.0,
      amount_paid: 150.0
    }
  end

  describe "validations" do
    it "is valid with valid attributes" do
      expect(subject).to be_valid
    end
  end
end
