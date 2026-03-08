class ApiError
  module Codes
    RECORD_NOT_FOUND   = :record_not_found
    INVALID_PARAMETERS = :invalid_parameters
  end

  def initialize(code, detail: nil)
    @code = code
    @detail = detail
  end

  def to_h
    { code:, message:, detail: }
  end

  def as_json(_options = nil)
    to_h
  end

  def self.record_not_found(detail: nil)
    new(Codes::RECORD_NOT_FOUND, detail:)
  end

  def self.invalid_parameters(detail: nil)
    new(Codes::INVALID_PARAMETERS, detail:)
  end

  private

  attr_reader :code, :detail

  def message
    I18n.t(code, scope: %i[error_codes messages], default: code.to_s.humanize)
  end
end
