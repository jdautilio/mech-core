class ApplicationController < ActionController::API
  include Pundit::Authorization
  include Authentication
end
