module ServiceResultable
  ServiceResult = Struct.new(:success, :data, :errors, keyword_init: true) do
    alias_method :success?, :success

    def self.success(data: nil)
      new(success: true, data: data, errors: [])
    end

    def self.failure(errors: [])
      new(success: false, data: nil, errors: errors)
    end
  end
end
