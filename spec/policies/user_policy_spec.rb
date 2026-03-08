require "rails_helper"

RSpec.describe UserPolicy, type: :policy do
  let(:superadmin_role) { Role.find_or_create_by!(name: "superadmin") { |r| r.code = 1 } }
  let(:admin_role)      { Role.find_or_create_by!(name: "admin")      { |r| r.code = 2 } }
  let(:mechanic_role)   { Role.find_or_create_by!(name: "mechanic")   { |r| r.code = 3 } }

  let(:superadmin)   { create(:user).tap { |u| u.roles << superadmin_role } }
  let(:admin)        { create(:user).tap { |u| u.roles << admin_role } }
  let(:mechanic)     { create(:user).tap { |u| u.roles << mechanic_role } }
  let(:regular_user) { create(:user) }
  let(:other_user)   { create(:user) }

  def policy(current_user, record)
    described_class.new(current_user, record)
  end

  describe "#index?" do
    it "grants access to superadmin" do
      expect(policy(superadmin, User).index?).to be true
    end

    it "grants access to admin" do
      expect(policy(admin, User).index?).to be true
    end

    it "denies access to mechanic" do
      expect(policy(mechanic, User).index?).to be false
    end

    it "denies access to regular user" do
      expect(policy(regular_user, User).index?).to be false
    end
  end

  describe "#show?" do
    it "grants access to superadmin" do
      expect(policy(superadmin, other_user).show?).to be true
    end

    it "grants access to admin" do
      expect(policy(admin, other_user).show?).to be true
    end

    it "grants access to own record" do
      expect(policy(regular_user, regular_user).show?).to be true
    end

    it "denies access to another regular user's record" do
      expect(policy(regular_user, other_user).show?).to be false
    end
  end

  describe "#create?" do
    it "grants access to superadmin" do
      expect(policy(superadmin, User).create?).to be true
    end

    it "grants access to admin" do
      expect(policy(admin, User).create?).to be true
    end

    it "grants access to mechanic" do
      expect(policy(mechanic, User).create?).to be true
    end

    it "denies access to regular user" do
      expect(policy(regular_user, User).create?).to be false
    end
  end

  describe "#update?" do
    it "grants superadmin access to any user" do
      expect(policy(superadmin, other_user).update?).to be true
    end

    it "grants admin access to a regular user" do
      expect(policy(admin, regular_user).update?).to be true
    end

    it "denies admin from updating another admin" do
      another_admin = create(:user).tap { |u| u.roles << admin_role }
      expect(policy(admin, another_admin).update?).to be false
    end

    it "denies admin from updating a superadmin" do
      expect(policy(admin, superadmin).update?).to be false
    end

    it "grants access to own record" do
      expect(policy(regular_user, regular_user).update?).to be true
    end

    it "denies regular user from updating another user" do
      expect(policy(regular_user, other_user).update?).to be false
    end
  end

  describe "#destroy?" do
    it "delegates to #update?" do
      expect(policy(admin, regular_user).destroy?).to eq(policy(admin, regular_user).update?)
      expect(policy(admin, superadmin).destroy?).to eq(policy(admin, superadmin).update?)
    end

    it "grants superadmin access to any user" do
      expect(policy(superadmin, other_user).destroy?).to be true
    end

    it "grants admin access to a regular user" do
      expect(policy(admin, regular_user).destroy?).to be true
    end

    it "denies admin from destroying another admin" do
      another_admin = create(:user).tap { |u| u.roles << admin_role }
      expect(policy(admin, another_admin).destroy?).to be false
    end

    it "grants a user access to their own record" do
      expect(policy(regular_user, regular_user).destroy?).to be true
    end

    it "denies regular user from destroying another user" do
      expect(policy(regular_user, other_user).destroy?).to be false
    end
  end

  describe "#edit_roles?" do
    it "grants access to superadmin" do
      expect(policy(superadmin, other_user).edit_roles?).to be true
    end

    it "denies access to admin" do
      expect(policy(admin, other_user).edit_roles?).to be false
    end

    it "denies access to mechanic" do
      expect(policy(mechanic, other_user).edit_roles?).to be false
    end

    it "denies access to regular user" do
      expect(policy(regular_user, other_user).edit_roles?).to be false
    end
  end

  describe UserPolicy::Scope do
    subject(:scope) { described_class.new(current_user, User.all).resolve }

    context "when current_user is admin" do
      let(:current_user) { admin }

      it "excludes other admin users" do
        another_admin = create(:user).tap { |u| u.roles << admin_role }
        expect(scope).not_to include(another_admin)
      end

      it "excludes superadmin users" do
        expect(scope).not_to include(superadmin)
      end

      it "includes regular users" do
        expect(scope).to include(regular_user)
      end
    end

    context "when current_user is superadmin" do
      let(:current_user) { superadmin }

      it "includes all users" do
        regular_user
        admin
        expect(scope).to include(regular_user, admin, superadmin)
      end
    end
  end
end
