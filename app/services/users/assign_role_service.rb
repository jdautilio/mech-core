module Users
  class AssignRoleService
    include Callable
    include ServiceResultable

    def initialize(user, code)
      @user = user
      @code = code
    end

    def call
      role = Role.find_by(code:)

      if role
        user.roles << role unless user.roles.include?(role)
        ServiceResult.success(data: user.roles)
      else
        ServiceResult.failure(errors: [ApiError.record_not_found(detail: "Role with code '#{code}' not found")])
      end
    end

    private

    attr_reader :user, :code
  end
end
