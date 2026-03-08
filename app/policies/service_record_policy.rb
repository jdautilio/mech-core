class ServiceRecordPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    has_admin_privileges? || assigned_mechanic? || vehicle_owner?
  end

  # Admins, superadmins, and mechanics can create service records.
  def create?
    has_admin_privileges? || user.has_role?(:mechanic)
  end

  # Admins and superadmins can update any record. Mechanics can update their own assigned records.
  def update?
    has_admin_privileges? || assigned_mechanic?
  end

  def destroy?
    has_admin_privileges?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if has_admin_privileges?
        scope.all
      elsif user.has_role?(:mechanic)
        scope.where(mechanic: user)
      else
        scope.joins(:vehicle).where(vehicles: { owner_id: user.id })
      end
    end

    private

    def has_admin_privileges?
      user.has_role?(:admin) || user.has_role?(:superadmin)
    end
  end

  private

  def has_admin_privileges?
    user.has_role?(:admin) || user.has_role?(:superadmin)
  end

  def assigned_mechanic?
    record.is_a?(ServiceRecord) && record.mechanic == user
  end

  def vehicle_owner?
    record.is_a?(ServiceRecord) && record.vehicle.owner == user
  end
end
