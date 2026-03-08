require "rails_helper"

RSpec.describe "Api::V1::ServiceRecords", type: :request do
  let(:password) { "password123" }

  let(:superadmin_role) { Role.find_or_create_by!(name: "superadmin") { |r| r.code = 1 } }
  let(:admin_role)      { Role.find_or_create_by!(name: "admin")      { |r| r.code = 2 } }
  let(:mechanic_role)   { Role.find_or_create_by!(name: "mechanic")   { |r| r.code = 3 } }

  let(:superadmin) { create(:user).tap { |u| u.roles << superadmin_role } }
  let(:admin)      { create(:user).tap { |u| u.roles << admin_role } }
  let(:mechanic)   { create(:user).tap { |u| u.roles << mechanic_role } }
  let(:owner)      { create(:user) }
  let(:other_user) { create(:user) }

  let(:vehicle)        { create(:vehicle, owner: owner) }
  let(:service_record) { create(:service_record, vehicle: vehicle, mechanic: mechanic) }

  def auth_headers_for(user)
    post "/api/v1/auth/login", params: { email: user.email, password: password }
    token = JSON.parse(response.body)["token"]
    { "Authorization" => "Bearer #{token}" }
  end

  describe "GET /api/v1/service_records" do
    context "when unauthenticated" do
      it "returns 401" do
        get "/api/v1/service_records"
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as admin" do
      it "returns 200 with all service records" do
        service_record
        get "/api/v1/service_records", headers: auth_headers_for(admin)
        expect(response).to have_http_status(:ok)
        ids = JSON.parse(response.body).map { |r| r["id"] }
        expect(ids).to include(service_record.id)
      end
    end

    context "when authenticated as superadmin" do
      it "returns 200 with all service records" do
        service_record
        get "/api/v1/service_records", headers: auth_headers_for(superadmin)
        expect(response).to have_http_status(:ok)
      end
    end

    context "when authenticated as mechanic" do
      it "returns 200 with only their assigned records" do
        service_record
        other_record = create(:service_record)
        get "/api/v1/service_records", headers: auth_headers_for(mechanic)
        expect(response).to have_http_status(:ok)
        ids = JSON.parse(response.body).map { |r| r["id"] }
        expect(ids).to include(service_record.id)
        expect(ids).not_to include(other_record.id)
      end
    end

    context "when authenticated as a vehicle owner" do
      it "returns 200 with only records for their vehicles" do
        service_record
        other_record = create(:service_record)
        get "/api/v1/service_records", headers: auth_headers_for(owner)
        expect(response).to have_http_status(:ok)
        ids = JSON.parse(response.body).map { |r| r["id"] }
        expect(ids).to include(service_record.id)
        expect(ids).not_to include(other_record.id)
      end
    end
  end

  describe "GET /api/v1/service_records/:id" do
    context "when unauthenticated" do
      it "returns 401" do
        get "/api/v1/service_records/#{service_record.id}"
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as admin" do
      it "returns 200" do
        get "/api/v1/service_records/#{service_record.id}", headers: auth_headers_for(admin)
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)["id"]).to eq(service_record.id)
      end
    end

    context "when authenticated as the assigned mechanic" do
      it "returns 200" do
        get "/api/v1/service_records/#{service_record.id}", headers: auth_headers_for(mechanic)
        expect(response).to have_http_status(:ok)
      end
    end

    context "when authenticated as the vehicle owner" do
      it "returns 200" do
        get "/api/v1/service_records/#{service_record.id}", headers: auth_headers_for(owner)
        expect(response).to have_http_status(:ok)
      end
    end

    context "when authenticated as an unrelated user" do
      it "returns 403" do
        get "/api/v1/service_records/#{service_record.id}", headers: auth_headers_for(other_user)
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "POST /api/v1/service_records" do
    let(:valid_params) do
      {
        service_record: {
          vehicle_id: vehicle.id,
          mechanic_id: mechanic.id,
          service_type: "Oil Change",
          description: "Changed oil and filter",
          labor_cost: 100.00,
          parts_cost: 50.00,
          total_cost: 150.00,
          amount_paid: 150.00
        }
      }
    end

    context "when unauthenticated" do
      it "returns 401" do
        post "/api/v1/service_records", params: valid_params
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as admin" do
      it "creates the record and returns 201" do
        post "/api/v1/service_records", params: valid_params, headers: auth_headers_for(admin)
        expect(response).to have_http_status(:created)
      end
    end

    context "when authenticated as superadmin" do
      it "creates the record and returns 201" do
        post "/api/v1/service_records", params: valid_params, headers: auth_headers_for(superadmin)
        expect(response).to have_http_status(:created)
      end
    end

    context "when authenticated as mechanic" do
      it "creates the record and returns 201" do
        post "/api/v1/service_records", params: valid_params, headers: auth_headers_for(mechanic)
        expect(response).to have_http_status(:created)
      end
    end

    context "when authenticated as a regular user" do
      it "returns 403" do
        post "/api/v1/service_records", params: valid_params, headers: auth_headers_for(owner)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context "with missing vehicle" do
      it "returns 422 with errors" do
        params = { service_record: valid_params[:service_record].except(:vehicle_id) }
        post "/api/v1/service_records", params: params, headers: auth_headers_for(admin)
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)).to have_key("errors")
      end
    end

    context "with a negative cost" do
      it "returns 422 with errors" do
        params = { service_record: valid_params[:service_record].merge(labor_cost: -10) }
        post "/api/v1/service_records", params: params, headers: auth_headers_for(admin)
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)).to have_key("errors")
      end
    end
  end

  describe "PATCH /api/v1/service_records/:id" do
    context "when unauthenticated" do
      it "returns 401" do
        patch "/api/v1/service_records/#{service_record.id}",
              params: { service_record: { service_type: "Tire Rotation" } }
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as admin" do
      it "updates the record and returns 200" do
        patch "/api/v1/service_records/#{service_record.id}",
              params: { service_record: { service_type: "Tire Rotation" } },
              headers: auth_headers_for(admin)
        expect(response).to have_http_status(:ok)
        expect(service_record.reload.service_type).to eq("Tire Rotation")
      end
    end

    context "when authenticated as the assigned mechanic" do
      it "updates the record and returns 200" do
        patch "/api/v1/service_records/#{service_record.id}",
              params: { service_record: { service_type: "Tire Rotation" } },
              headers: auth_headers_for(mechanic)
        expect(response).to have_http_status(:ok)
      end
    end

    context "when authenticated as the vehicle owner" do
      it "returns 403" do
        patch "/api/v1/service_records/#{service_record.id}",
              params: { service_record: { service_type: "Tire Rotation" } },
              headers: auth_headers_for(owner)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when authenticated as an unrelated user" do
      it "returns 403" do
        patch "/api/v1/service_records/#{service_record.id}",
              params: { service_record: { service_type: "Tire Rotation" } },
              headers: auth_headers_for(other_user)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context "with a negative cost" do
      it "returns 422 with errors" do
        patch "/api/v1/service_records/#{service_record.id}",
              params: { service_record: { labor_cost: -10 } },
              headers: auth_headers_for(admin)
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)).to have_key("errors")
      end
    end
  end

  describe "DELETE /api/v1/service_records/:id" do
    context "when unauthenticated" do
      it "returns 401" do
        delete "/api/v1/service_records/#{service_record.id}"
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as admin" do
      it "deletes the record and returns 200" do
        delete "/api/v1/service_records/#{service_record.id}", headers: auth_headers_for(admin)
        expect(response).to have_http_status(:ok)
        expect(ServiceRecord.exists?(service_record.id)).to be false
      end

      it "returns a success message" do
        delete "/api/v1/service_records/#{service_record.id}", headers: auth_headers_for(admin)
        expect(JSON.parse(response.body)).to have_key("message")
      end
    end

    context "when authenticated as superadmin" do
      it "deletes the record and returns 200" do
        delete "/api/v1/service_records/#{service_record.id}", headers: auth_headers_for(superadmin)
        expect(response).to have_http_status(:ok)
      end
    end

    context "when authenticated as the assigned mechanic" do
      it "returns 403" do
        delete "/api/v1/service_records/#{service_record.id}", headers: auth_headers_for(mechanic)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when authenticated as an unrelated user" do
      it "returns 403" do
        delete "/api/v1/service_records/#{service_record.id}", headers: auth_headers_for(other_user)
        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
