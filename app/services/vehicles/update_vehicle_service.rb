module Vehicles
  class UpdateVehicleService
    include Callable
    include ServiceResultable

    def initialize(vehicle, vehicle_params)
      @vehicle = vehicle
      @vehicle_params = vehicle_params
    end

    def call
      user_result = resolve_user
      return user_result unless user_result.success?

      if (user_result.data.new_record? || user_result.data.changed?) && !user_result.data.save
        return ServiceResult.failure(errors: api_errors_for(user_result.data))
      end

      if vehicle.update(vehicle_params.merge(owner_id: user_result.data.id))
        ServiceResult.success(data: vehicle)
      else
        ServiceResult.failure(errors: api_errors_for(vehicle))
      end
    end

    private

    attr_reader :vehicle, :vehicle_params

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

      user = vehicle.user || build_placeholder_user
      user.assign_attributes(sanitized_user_attributes)
      ServiceResult.success(data: user)
    end

    def user_id
      @user_id ||= @vehicle_params[:user_id] || @vehicle_params[:owner_id]
    end

    def build_placeholder_user
      password = SecureRandom.hex(16)
      User.new(password: password, password_confirmation: password)
    end

    def sanitized_user_attributes
      user_attributes = (@vehicle_params[:user_attributes] || {}).to_h

      user_attributes.each_with_object({}) do |(key, value), attributes|
        next unless value.is_a?(String)

        attributes[key] = value.strip.presence
      end
    end

    def api_errors_for(record)
      record.errors.map do |error|
        ApiError.invalid_parameters(detail: "#{error.attribute} #{error.message}")
      end
    end
  end
end
