module Api
  module V1
    class ServiceRecordsController < ApplicationController
      before_action :set_service_record, only: [:show, :update, :destroy]
      before_action :authorize_action

      def index
        @service_records = policy_scope(ServiceRecord)
        render json: @service_records
      end

      def show
        render json: @service_record
      end

      def create
        result = ::ServiceRecords::CreateServiceRecordService.call(service_record_params)

        if result.success?
          render json: result.data, status: :created
        else
          render json: { errors: result.errors }, status: :unprocessable_entity
        end
      end

      def update
        result = ::ServiceRecords::UpdateServiceRecordService.call(@service_record, service_record_params)

        if result.success?
          render json: result.data, status: :ok
        else
          render json: { errors: result.errors }, status: :unprocessable_entity
        end
      end

      def destroy
        @service_record.destroy
        render json: { message: "Service record deleted successfully" }, status: :ok
      end

      private

      def set_service_record
        @service_record = ServiceRecord.find(params[:id])
      end

      def authorize_action
        authorize @service_record || ServiceRecord
      end

      def service_record_params
        params.require(:service_record).permit(
          :vehicle_id, :mechanic_id, :milage, :service_type, :service_title, :description,
          :start_date, :finish_date,
          :internal_notes, :customer_notes, :labor_cost, :parts_cost,
          :total_cost, :amount_paid, :paid
        )
      end
    end
  end
end
