module Users
  class CreateUserService
    include Callable

    def initialize(user_params)
      @user_params = user_params
    end

    def call
      User.create(user_params)
    end
    private

    attr_reader :user_params
  end
end
