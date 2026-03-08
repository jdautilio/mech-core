module Vehicles
  class UpdateVehicleService
    include Callable
    include ServiceResultable

    def initialize(vehicle, vehicle_params)
      @vehicle = vehicle
      @vehicle_params = vehicle_params
    end

    def call
      if vehicle.update(vehicle_params)
        ServiceResult.success(data: vehicle)
      else
        errors = vehicle.errors.map do |error|
          ApiError.invalid_parameters(detail: "#{error.attribute} #{error.message}")
        end
        ServiceResult.failure(errors: errors)
      end
    end

    private

    attr_reader :vehicle, :vehicle_params
  end
end
