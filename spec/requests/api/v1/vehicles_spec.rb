require "rails_helper"

RSpec.describe "Api::V1::Vehicles", type: :request do
  let(:password) { "password123" }

  let(:superadmin_role) { Role.find_or_create_by!(name: "superadmin") { |r| r.code = 1 } }
  let(:admin_role)      { Role.find_or_create_by!(name: "admin")      { |r| r.code = 2 } }
  let(:mechanic_role)   { Role.find_or_create_by!(name: "mechanic")   { |r| r.code = 3 } }

  let(:superadmin) { create(:user).tap { |u| u.roles << superadmin_role } }
  let(:admin)      { create(:user).tap { |u| u.roles << admin_role } }
  let(:mechanic)   { create(:user).tap { |u| u.roles << mechanic_role } }
  let(:vehicle_user) { create(:user) }
  let(:other_user) { create(:user) }

  let(:vehicle) { create(:vehicle, owner: vehicle_user) }

  def auth_headers_for(user)
    post "/api/v1/auth/login", params: { email: user.email, password: password }
    token = JSON.parse(response.body)["token"]
    { "Authorization" => "Bearer #{token}" }
  end

  describe "GET /api/v1/vehicles" do
    context "when unauthenticated" do
      it "returns 401" do
        get "/api/v1/vehicles"
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as the owner" do
      it "returns 200 with only their own vehicles" do
        vehicle
        create(:vehicle)
        get "/api/v1/vehicles", headers: auth_headers_for(vehicle_user)
        expect(response).to have_http_status(:ok)
        ids = JSON.parse(response.body).map { |v| v["id"] }
        expect(ids).to eq([vehicle.id])
      end
    end

    context "when authenticated as admin" do
      it "returns 200 with all vehicles" do
        vehicle
        other_vehicle = create(:vehicle)
        get "/api/v1/vehicles", headers: auth_headers_for(admin)
        expect(response).to have_http_status(:ok)
        ids = JSON.parse(response.body).map { |v| v["id"] }
        expect(ids).to include(vehicle.id, other_vehicle.id)
      end
    end

    context "when authenticated as superadmin" do
      it "returns 200 with all vehicles" do
        vehicle
        get "/api/v1/vehicles", headers: auth_headers_for(superadmin)
        expect(response).to have_http_status(:ok)
      end
    end

    context "when authenticated as a mechanic" do
      it "returns 200 with all vehicles" do
        vehicle
        other_vehicle = create(:vehicle)
        get "/api/v1/vehicles", headers: auth_headers_for(mechanic)
        expect(response).to have_http_status(:ok)
        ids = JSON.parse(response.body).map { |v| v["id"] }
        expect(ids).to include(vehicle.id, other_vehicle.id)
      end
    end

    context "when filtering by query" do
      let!(:matching_vehicle) do
        create(
          :vehicle,
          brand: "Honda",
          model: "Civic",
          license_plate: "ABC-999",
          owner: create(:user, first_name: "Maria", phone_number: "555-0100", email: "maria@example.com")
        )
      end
      let!(:other_vehicle) { create(:vehicle, brand: "Ford", license_plate: "ZZZ-111") }

      it "matches vehicle attributes" do
        get "/api/v1/vehicles", params: { q: "civic" }, headers: auth_headers_for(admin)
        ids = JSON.parse(response.body).map { |v| v["id"] }
        expect(ids).to eq([matching_vehicle.id])
      end

      it "matches associated user attributes" do
        get "/api/v1/vehicles", params: { q: "555-0100" }, headers: auth_headers_for(admin)
        ids = JSON.parse(response.body).map { |v| v["id"] }
        expect(ids).to eq([matching_vehicle.id])
      end

      it "orders vehicles by latest service date" do
        older_vehicle = create(:vehicle, license_plate: "OLD-001")
        newer_vehicle = create(:vehicle, license_plate: "NEW-001")
        create(:service_record, vehicle: older_vehicle, updated_at: 3.days.ago)
        create(:service_record, vehicle: newer_vehicle, updated_at: 1.day.ago)

        get "/api/v1/vehicles", headers: auth_headers_for(admin)
        ids = JSON.parse(response.body).map { |v| v["id"] }

        expect(ids.index(newer_vehicle.id)).to be < ids.index(older_vehicle.id)
      end
    end
  end

  describe "POST /api/v1/vehicles" do
    let(:valid_params) do
      {
        vehicle: {
          license_plate: "XYZ-999",
          brand: "Honda",
          model: "Civic",
          year: 2022,
          color: "Blue",
          user_attributes: {
            first_name: "Alex",
            last_name: "Driver",
            email: "alex@example.com",
            phone_number: "(11) 412-3456"
          }
        }
      }
    end

    context "when unauthenticated" do
      it "returns 401" do
        post "/api/v1/vehicles", params: valid_params
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as admin" do
      it "creates the vehicle and returns 201" do
        post "/api/v1/vehicles", params: valid_params, headers: auth_headers_for(admin)
        expect(response).to have_http_status(:created)
      end

      it "creates the vehicle for an existing associated user" do
        existing_user = create(:user)
        params = {
          vehicle: valid_params[:vehicle]
            .except(:user_attributes)
            .merge(user_id: existing_user.id)
        }

        post "/api/v1/vehicles", params: params, headers: auth_headers_for(admin)
        expect(response).to have_http_status(:created)

        created_vehicle = Vehicle.find(JSON.parse(response.body)["id"])
        expect(created_vehicle.user).to eq(existing_user)
      end

      it "assigns the vehicle to a created associated user" do
        post "/api/v1/vehicles", params: valid_params, headers: auth_headers_for(admin)
        vehicle_id = JSON.parse(response.body)["id"]
        created_vehicle = Vehicle.find(vehicle_id)
        expect(created_vehicle.user).to be_present
        expect(created_vehicle.user.first_name).to eq("Alex")
      end
    end

    context "when authenticated as superadmin" do
      it "creates the vehicle and returns 201" do
        post "/api/v1/vehicles", params: valid_params, headers: auth_headers_for(superadmin)
        expect(response).to have_http_status(:created)
      end
    end

    context "when authenticated as mechanic" do
      it "creates the vehicle and returns 201" do
        post "/api/v1/vehicles", params: valid_params, headers: auth_headers_for(mechanic)
        expect(response).to have_http_status(:created)
      end
    end

    context "when authenticated as a regular user" do
      it "returns 403" do
        post "/api/v1/vehicles", params: valid_params, headers: auth_headers_for(vehicle_user)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context "with a duplicate license plate" do
      it "returns 422 with errors" do
        create(:vehicle, owner: vehicle_user, license_plate: "XYZ-999")
        post "/api/v1/vehicles", params: valid_params, headers: auth_headers_for(admin)
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)).to have_key("errors")
      end
    end

    context "without a license plate" do
      it "returns 422" do
        params = { vehicle: valid_params[:vehicle].except(:license_plate) }
        post "/api/v1/vehicles", params: params, headers: auth_headers_for(admin)
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    context "without user data" do
      it "creates the vehicle with a placeholder associated user" do
        params = { vehicle: valid_params[:vehicle].except(:user_attributes) }
        post "/api/v1/vehicles", params: params, headers: auth_headers_for(admin)
        expect(response).to have_http_status(:created)

        created_vehicle = Vehicle.find(JSON.parse(response.body)["id"])
        expect(created_vehicle.user).to be_present
      end
    end
  end

  describe "GET /api/v1/vehicles/:id" do
    context "when unauthenticated" do
      it "returns 401" do
        get "/api/v1/vehicles/#{vehicle.id}"
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as the owner" do
      it "returns 200 with the vehicle" do
        get "/api/v1/vehicles/#{vehicle.id}", headers: auth_headers_for(vehicle_user)
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)["id"]).to eq(vehicle.id)
      end
    end

    context "when authenticated as admin" do
      it "returns 200" do
        get "/api/v1/vehicles/#{vehicle.id}", headers: auth_headers_for(admin)
        expect(response).to have_http_status(:ok)
      end
    end

    context "when authenticated as superadmin" do
      it "returns 200" do
        get "/api/v1/vehicles/#{vehicle.id}", headers: auth_headers_for(superadmin)
        expect(response).to have_http_status(:ok)
      end
    end

    context "when authenticated as a different regular user" do
      it "returns 403" do
        get "/api/v1/vehicles/#{vehicle.id}", headers: auth_headers_for(other_user)
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "PATCH /api/v1/vehicles/:id" do
    context "when unauthenticated" do
      it "returns 401" do
        patch "/api/v1/vehicles/#{vehicle.id}", params: { vehicle: { color: "Green" } }
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as the owner" do
      it "updates the vehicle and returns 200" do
        patch "/api/v1/vehicles/#{vehicle.id}",
              params: { vehicle: { color: "Green" } },
              headers: auth_headers_for(vehicle_user)
        expect(response).to have_http_status(:ok)
        expect(vehicle.reload.color).to eq("Green")
      end

      it "only changes the provided fields" do
        original_brand = vehicle.brand
        patch "/api/v1/vehicles/#{vehicle.id}",
              params: { vehicle: { color: "Green" } },
              headers: auth_headers_for(vehicle_user)
        expect(vehicle.reload.brand).to eq(original_brand)
      end

      it "updates the associated user fields" do
        patch "/api/v1/vehicles/#{vehicle.id}",
              params: { vehicle: { user_attributes: { first_name: "Updated" } } },
              headers: auth_headers_for(vehicle_user)
        expect(response).to have_http_status(:ok)
        expect(vehicle.reload.user.first_name).to eq("Updated")
      end
    end

    context "when authenticated as admin" do
      it "updates any vehicle and returns 200" do
        patch "/api/v1/vehicles/#{vehicle.id}",
              params: { vehicle: { color: "Green" } },
              headers: auth_headers_for(admin)
        expect(response).to have_http_status(:ok)
      end
    end

    context "when authenticated as a different regular user" do
      it "returns 403" do
        patch "/api/v1/vehicles/#{vehicle.id}",
              params: { vehicle: { color: "Green" } },
              headers: auth_headers_for(other_user)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context "with a duplicate license plate" do
      it "returns 422 with errors" do
        other_vehicle = create(:vehicle)
        patch "/api/v1/vehicles/#{vehicle.id}",
              params: { vehicle: { license_plate: other_vehicle.license_plate } },
              headers: auth_headers_for(admin)
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)).to have_key("errors")
      end
    end
  end

  describe "DELETE /api/v1/vehicles/:id" do
    context "when unauthenticated" do
      it "returns 401" do
        delete "/api/v1/vehicles/#{vehicle.id}"
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as the owner" do
      it "deletes the vehicle and returns 200" do
        delete "/api/v1/vehicles/#{vehicle.id}", headers: auth_headers_for(vehicle_user)
        expect(response).to have_http_status(:ok)
        expect(Vehicle.exists?(vehicle.id)).to be false
      end

      it "returns a success message" do
        delete "/api/v1/vehicles/#{vehicle.id}", headers: auth_headers_for(vehicle_user)
        expect(JSON.parse(response.body)).to have_key("message")
      end
    end

    context "when authenticated as admin" do
      it "deletes any vehicle and returns 200" do
        delete "/api/v1/vehicles/#{vehicle.id}", headers: auth_headers_for(admin)
        expect(response).to have_http_status(:ok)
      end
    end

    context "when authenticated as superadmin" do
      it "deletes the vehicle and returns 200" do
        delete "/api/v1/vehicles/#{vehicle.id}", headers: auth_headers_for(superadmin)
        expect(response).to have_http_status(:ok)
      end
    end

    context "when authenticated as a different regular user" do
      it "returns 403" do
        delete "/api/v1/vehicles/#{vehicle.id}", headers: auth_headers_for(other_user)
        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
