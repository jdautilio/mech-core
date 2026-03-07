class UsersController < ApplicationController
  before_action :set_user, only: [:show]
  before_action :authorize_action

  def index
    @users = policy_scope(User)

    render json: @users
  end

  def show
    render json: @user
  end

  def create
    @user = Users::CreateUserService.call(user_params)

    if @user.persisted?
      render json: @user, status: :created
    else
      render json: @user.errors, status: :unprocessable_entity
    end
  end

  def update
    if Users::UpdateUserService.call(@user, user_params)
      render json: @user, status: :ok
    else
      render json: @user.errors, status: :unprocessable_entity
    end
  end

  def destroy
    @user.destroy
    render json: { message: "User deleted successfully" }, status: :ok
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def authorize_action
    record = @user.present? ? @user : User

    authorize record
  end
end
