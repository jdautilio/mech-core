class VehiclePolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    has_admin_privileges? || owns_vehicle?
  end

  # Admins, superadmins, and mechanics can register vehicles for any user.
  # Owners can also register their own vehicles.
  def create?
    has_admin_privileges? || user.has_role?(:mechanic) || owns_vehicle?
  end

  def update?
    has_admin_privileges? || owns_vehicle?
  end

  def destroy?
    update?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if has_admin_privileges? || user.has_role?(:mechanic)
        scope.all
      else
        scope.where(owner_id: user.id)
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

  def owns_vehicle?
    record.is_a?(Vehicle) && record.user == user
  end
end
