require "rails_helper"

RSpec.describe Users::AssignRoleService do
  let(:user) { create(:user) }
  let(:role) { create(:role) }

  describe ".call" do
    context "when the role code exists" do
      it "returns a successful result" do
        result = described_class.call(user, role.code)
        expect(result).to be_success
      end

      it "assigns the role to the user" do
        described_class.call(user, role.code)
        expect(user.reload.roles).to include(role)
      end

      it "returns the user's roles as data" do
        result = described_class.call(user, role.code)
        expect(result.data).to include(role)
      end

      it "does not duplicate the role if already assigned" do
        user.roles << role
        described_class.call(user, role.code)
        expect(user.reload.roles.where(id: role.id).count).to eq(1)
      end

      it "returns success even when the role is already assigned" do
        user.roles << role
        result = described_class.call(user, role.code)
        expect(result).to be_success
      end
    end

    context "when the role code does not exist" do
      it "returns a failed result" do
        result = described_class.call(user, 9999)
        expect(result).not_to be_success
      end

      it "returns errors in the result" do
        result = described_class.call(user, 9999)
        expect(result.errors).not_to be_empty
      end

      it "does not modify the user's roles" do
        expect { described_class.call(user, 9999) }
          .not_to change { user.reload.roles.count }
      end
    end
  end
end
