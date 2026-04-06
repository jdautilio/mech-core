module ServiceRecords
  class UpdateServiceRecordService
    include Callable
    include ServiceResultable

    def initialize(service_record, service_record_params)
      @service_record = service_record
      @service_record_params = service_record_params
    end

    def call
      if service_record.update(service_record_params)
        ServiceResult.success(data: service_record)
      else
        errors = service_record.errors.map do |error|
          ApiError.invalid_parameters(detail: "#{error.attribute} #{error.message}")
        end
        ServiceResult.failure(errors: errors)
      end
    end

    private

    attr_reader :service_record, :service_record_params

    def service_record_params
      @service_record_params.transform_keys do |key|
        key.to_s == "service_title" ? :service_type : key
      end
    end
  end
end
