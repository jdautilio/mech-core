module Api
  module V1
    class VehiclesController < ApplicationController
      before_action :set_vehicle, only: [:show, :update, :destroy]
      before_action :authorize_action

      def index
        @vehicles = policy_scope(Vehicle)
          .search(params[:q])
          .ordered_by_last_service
          .preload(:user)

        render json: @vehicles
      end

      def show
        render json: @vehicle
      end

      def create
        result = ::Vehicles::CreateVehicleService.call(vehicle_params)

        if result.success?
          render json: result.data, status: :created
        else
          render json: { errors: result.errors }, status: :unprocessable_entity
        end
      end

      def update
        result = ::Vehicles::UpdateVehicleService.call(@vehicle, vehicle_params)

        if result.success?
          render json: result.data, status: :ok
        else
          render json: { errors: result.errors }, status: :unprocessable_entity
        end
      end

      def destroy
        @vehicle.destroy
        render json: { message: "Vehicle deleted successfully" }, status: :ok
      end

      private

      def set_vehicle
        @vehicle = Vehicle.find(params[:id])
      end

      def authorize_action
        authorize @vehicle || Vehicle
      end

      def vehicle_params
        params.require(:vehicle).permit(
          :owner_id, :user_id, :license_plate, :brand, :model, :year, :color,
          user_attributes: [:first_name, :last_name, :email, :phone_number, :national_id]
        )
      end
    end
  end
end
