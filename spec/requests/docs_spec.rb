require 'rails_helper'

RSpec.describe "Docs", type: :request do
  describe "GET /docs/v1" do
    it "returns http success" do
      get "/docs/v1"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /docs/v1 as yaml" do
    it "returns the v1 OpenAPI document" do
      get "/docs/v1.yaml"

      expect(response).to have_http_status(:success)
      expect(response.media_type).to eq("application/yaml")
      expect(response.body).to include('openapi: "3.0.3"')
    end
  end
end
