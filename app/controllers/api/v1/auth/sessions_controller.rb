module Api
  module V1
    module Auth
      class SessionsController < ApplicationController
        allow_unauthenticated_access only: %i[create]

        # POST /api/v1/auth/login
        def create
          user = User.find_by(email: params[:email]&.strip&.downcase)

          if user&.authenticate(params[:password])
            token = JsonWebToken.encode({ user_id: user.id })
            render json: { token: token }, status: :created
          else
            render json: { error: "Invalid email or password" }, status: :unauthorized
          end
        end

        # DELETE /api/v1/auth/logout
        def destroy
          # Stateless JWT: client discards the token.
          # Add a token denylist here if revocation is needed.
          head :no_content
        end
      end
    end
  end
end
