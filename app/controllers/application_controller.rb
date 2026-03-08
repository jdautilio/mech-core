class ApplicationController < ActionController::API
  include Pundit::Authorization
  include Authentication

  rescue_from Pundit::NotAuthorizedError,        with: :handle_unauthorized
  rescue_from ActionController::ParameterMissing, with: :handle_parameter_missing

  private

  def handle_unauthorized
    render json: { error: "Forbidden" }, status: :forbidden
  end

  def handle_parameter_missing(exception)
    error = ApiError.invalid_parameters(detail: exception.message)
    render json: { errors: [error] }, status: :unprocessable_entity
  end
end
