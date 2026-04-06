module Vehicles
  class CreateVehicleService
    include Callable
    include ServiceResultable

    def initialize(vehicle_params)
      @vehicle_params = vehicle_params
    end

    def call
      result = nil

      ActiveRecord::Base.transaction do
        user_result = resolve_user

        unless user_result.success?
          result = user_result
          raise ActiveRecord::Rollback
        end

        vehicle = Vehicle.new(vehicle_params.merge(owner_id: user_result.data.id))

        if vehicle.save
          result = ServiceResult.success(data: vehicle)
        else
          result = ServiceResult.failure(errors: api_errors_for(vehicle))
          raise ActiveRecord::Rollback
        end
      end

      result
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

      existing_user_result = find_existing_user
      return existing_user_result unless existing_user_result.success?

      user = existing_user_result.data || build_placeholder_user
      user.assign_attributes(sanitized_user_attributes)

      if (!user.new_record? && !user.changed?) || user.save
        ServiceResult.success(data: user)
      else
        ServiceResult.failure(errors: api_errors_for(user))
      end
    end

    def user_id
      @user_id ||= @vehicle_params[:user_id] || @vehicle_params[:owner_id]
    end

    def build_placeholder_user
      password = SecureRandom.hex(16)

      User.new(
        password: password,
        password_confirmation: password
      )
    end

    def find_existing_user
      matched_by_email = find_user_by_email
      matched_by_national_id = find_user_by_national_id

      if matched_by_email.present? && matched_by_national_id.present? && matched_by_email != matched_by_national_id
        return ServiceResult.failure(
          errors: [ApiError.invalid_parameters(detail: "email and national_id belong to different users")]
        )
      end

      ServiceResult.success(data: matched_by_email || matched_by_national_id)
    end

    def find_user_by_email
      return if normalized_email.blank?

      User.find_by("LOWER(email) = ?", normalized_email)
    end

    def find_user_by_national_id
      return if sanitized_user_attributes[:national_id].blank?

      User.find_by(national_id: sanitized_user_attributes[:national_id])
    end

    def normalized_email
      @normalized_email ||= sanitized_user_attributes[:email]&.downcase
    end

    def sanitized_user_attributes
      @sanitized_user_attributes ||= begin
        user_attributes = (@vehicle_params[:user_attributes] || {}).to_h

        user_attributes.each_with_object({}) do |(key, value), attributes|
          next unless value.is_a?(String)

          normalized_value = value.strip
          attributes[key] = normalized_value.presence
        end
      end
    end

    def api_errors_for(record)
      record.errors.map do |error|
        ApiError.invalid_parameters(detail: "#{error.attribute} #{error.message}")
      end
    end
  end
end
