module Vehicles
  class CreateVehicleService
    include Callable
    include ServiceResultable

    def initialize(vehicle_params)
      @vehicle_params = vehicle_params
    end

    def call
      vehicle = Vehicle.new(vehicle_params)

      if vehicle.save
        ServiceResult.success(data: vehicle)
      else
        errors = vehicle.errors.map do |error|
          ApiError.invalid_parameters(detail: "#{error.attribute} #{error.message}")
        end
        ServiceResult.failure(errors: errors)
      end
    end

    private

    attr_reader :vehicle_params
  end
end
