class UserPolicy < ApplicationPolicy
  def index?
    has_admin_privileges? || user.has_role?(:mechanic)
  end

  def show?
    has_admin_privileges? || record == user
  end

  def create?
      has_admin_privileges? || user.has_role?(:mechanic)
  end

  def update?
    if user.has_role?(:admin)
      return !record.has_role?(:admin) && !record.has_role?(:superadmin)
    end

    has_admin_privileges? || record == user
  end

  def edit_roles?
    user.has_role?(:superadmin)
  end

  def destroy?
    update?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.has_role?(:admin)
        scope.where.not(id: User.with_roles(%w[admin superadmin]).select(:id))
      elsif user.has_role?(:mechanic)
        scope.where.not(id: User.with_roles(%w[admin superadmin]).select(:id))
      elsif user.has_role?(:superadmin)
        scope.all
      end
    end
  end

  private

  def has_admin_privileges?
    user.has_role?(:admin) || user.has_role?(:superadmin)
  end
end
