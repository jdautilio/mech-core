class Api::V1::Users::RolesController < ApplicationController
  before_action :set_user
  before_action :validate_role_params!, only: [:create]

  def index
    authorize @user, :show?

    @roles = @user.roles

    render json: @roles
  end

  def create
    authorize @user, :edit_roles?

    result = Users::AssignRoleService.call(@user, role_params[:code])

    if result.success?
      render json: @user.roles, status: :ok
    else
      render json: result.errors, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @user, :edit_roles?

    role = @user.roles.find_by(code: params[:code])

    unless role
      render(
        json: { errors: [ ApiError.record_not_found(detail: "Role with code '#{params[:code]}' not found for user") ] },
        status: :not_found
      ) and return
    end

    @user.roles.delete(role)

    render json: { message: "Role '#{role.name}' removed from user successfully" }, status: :ok
  end

  private

  def set_user
    @user = User.find(params[:user_id])
  end

  def role_params
    @role_params ||= params.require(:role).permit(:code)
  end

  def validate_role_params!
    unless role_params[:code].present?
      render json: { errors: [ApiError.invalid_parameters(detail: "Role code is required")] }, status: :unprocessable_entity and return
    end
  end
end
