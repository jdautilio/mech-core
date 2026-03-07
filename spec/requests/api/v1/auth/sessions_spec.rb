require "rails_helper"

RSpec.describe "Api::V1::Auth::Sessions", type: :request do
  let(:password) { "password123" }
  let(:user) { create(:user, password: password, password_confirmation: password) }

  describe "POST /api/v1/auth/login" do
    context "with valid credentials" do
      it "returns a JWT token" do
        post "/api/v1/auth/login", params: { email: user.email, password: password }

        expect(response).to have_http_status(:created)
        expect(JSON.parse(response.body)).to have_key("token")
      end
    end

    context "with invalid password" do
      it "returns unauthorized" do
        post "/api/v1/auth/login", params: { email: user.email, password: "wrong" }

        expect(response).to have_http_status(:unauthorized)
        expect(JSON.parse(response.body)["error"]).to eq("Invalid email or password")
      end
    end

    context "with unknown email" do
      it "returns unauthorized" do
        post "/api/v1/auth/login", params: { email: "nobody@example.com", password: password }

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "DELETE /api/v1/auth/logout" do
    context "with a valid token" do
      it "returns no content" do
        post "/api/v1/auth/login", params: { email: user.email, password: password }
        token = JSON.parse(response.body)["token"]

        delete "/api/v1/auth/logout", headers: { "Authorization" => "Bearer #{token}" }

        expect(response).to have_http_status(:no_content)
      end
    end

    context "without a token" do
      it "returns unauthorized" do
        delete "/api/v1/auth/logout"

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "authenticated endpoint protection" do
    it "rejects requests without a token" do
      # Any authenticated endpoint should reject missing tokens
      get "/up"  # health check is unauthenticated, so hit logout which requires auth
      delete "/api/v1/auth/logout"
      expect(response).to have_http_status(:unauthorized)
    end

    it "rejects requests with a tampered token" do
      delete "/api/v1/auth/logout", headers: { "Authorization" => "Bearer invalid.token.here" }
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
