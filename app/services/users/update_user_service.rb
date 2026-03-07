module Users
  class UpdateUserService
    include Callable

    def initialize(user, user_params)
      @user = user
      @user_params = user_params
    end

    def call
      user.update(user_params)
    end

    private

    attr_reader :user, :user_params
  end
end
