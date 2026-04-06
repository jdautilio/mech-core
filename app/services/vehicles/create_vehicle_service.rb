module Vehicles
  class CreateVehicleService
    include Callable
    include ServiceResultable

    def initialize(vehicle_params)
      @vehicle_params = vehicle_params
    end

    def call
      user_result = resolve_user
      return user_result unless user_result.success?

      vehicle = Vehicle.new(vehicle_params.merge(owner_id: user_result.data.id))

      if vehicle.save
        ServiceResult.success(data: vehicle)
      else
        ServiceResult.failure(errors: api_errors_for(vehicle))
      end
    end

    private

    attr_reader :vehicle_params

    def vehicle_params
      @vehicle_params.except(:owner_id, :user_id, :user_attributes)
    end

    def resolve_user
      if user_id.present?
        user = User.find_by(id: user_id)
        return ServiceResult.success(data: user) if user.present?

        return ServiceResult.failure(
          errors: [ApiError.invalid_parameters(detail: "user must exist")]
        )
      end

      password = SecureRandom.hex(16)
      user = User.new(
        sanitized_user_attributes.merge(
          password: password,
          password_confirmation: password
        )
      )

      if user.save
        ServiceResult.success(data: user)
      else
        ServiceResult.failure(errors: api_errors_for(user))
      end
    end

    def user_id
      @user_id ||= @vehicle_params[:user_id] || @vehicle_params[:owner_id]
    end

    def sanitized_user_attributes
      user_attributes = (@vehicle_params[:user_attributes] || {}).to_h

      user_attributes.each_with_object({}) do |(key, value), attributes|
        next unless value.is_a?(String)

        normalized_value = value.strip
        attributes[key] = normalized_value.presence
      end
    end

    def api_errors_for(record)
      record.errors.map do |error|
        ApiError.invalid_parameters(detail: "#{error.attribute} #{error.message}")
      end
    end
  end
end
