require "rails_helper"

RSpec.describe "Users", type: :request do
  let(:password) { "password123" }

  let(:superadmin_role) { Role.find_or_create_by!(name: "superadmin") }
  let(:admin_role)      { Role.find_or_create_by!(name: "admin") }
  let(:mechanic_role)   { Role.find_or_create_by!(name: "mechanic") }

  let(:superadmin)   { create(:user).tap { |u| u.roles << superadmin_role } }
  let(:admin)        { create(:user).tap { |u| u.roles << admin_role } }
  let(:mechanic)     { create(:user).tap { |u| u.roles << mechanic_role } }
  let(:regular_user) { create(:user) }

  def auth_headers_for(user)
    post "/auth/login", params: { email: user.email, password: password }
    token = JSON.parse(response.body)["token"]
    { "Authorization" => "Bearer #{token}" }
  end

  describe "GET /users" do
    context "when unauthenticated" do
      it "returns 401" do
        get "/users"
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as a regular user" do
      it "returns 403" do
        get "/users", headers: auth_headers_for(regular_user)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when authenticated as mechanic" do
      it "returns 403" do
        get "/users", headers: auth_headers_for(mechanic)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when authenticated as admin" do
      it "returns 200" do
        get "/users", headers: auth_headers_for(admin)
        expect(response).to have_http_status(:ok)
      end

      it "includes regular users" do
        regular_user
        get "/users", headers: auth_headers_for(admin)
        ids = JSON.parse(response.body).map { |u| u["id"] }
        expect(ids).to include(regular_user.id)
      end

      it "excludes other admin users" do
        another_admin = create(:user).tap { |u| u.roles << admin_role }
        get "/users", headers: auth_headers_for(admin)
        ids = JSON.parse(response.body).map { |u| u["id"] }
        expect(ids).not_to include(another_admin.id)
      end

      it "excludes superadmin users" do
        get "/users", headers: auth_headers_for(admin)
        ids = JSON.parse(response.body).map { |u| u["id"] }
        expect(ids).not_to include(superadmin.id)
      end
    end

    context "when authenticated as superadmin" do
      it "returns 200 with all users" do
        regular_user
        admin
        get "/users", headers: auth_headers_for(superadmin)
        ids = JSON.parse(response.body).map { |u| u["id"] }
        expect(ids).to include(regular_user.id, admin.id, superadmin.id)
      end
    end
  end

  describe "GET /users/:id" do
    context "when unauthenticated" do
      it "returns 401" do
        get "/users/#{regular_user.id}"
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as the requested user" do
      it "returns 200 with the user" do
        get "/users/#{regular_user.id}", headers: auth_headers_for(regular_user)
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)["id"]).to eq(regular_user.id)
      end
    end

    context "when authenticated as admin" do
      it "returns 200 for a regular user" do
        get "/users/#{regular_user.id}", headers: auth_headers_for(admin)
        expect(response).to have_http_status(:ok)
      end
    end

    context "when authenticated as a different regular user" do
      it "returns 403" do
        other_user = create(:user)
        get "/users/#{other_user.id}", headers: auth_headers_for(regular_user)
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "POST /users" do
    let(:valid_params) do
      {
        user: {
          email: "newuser@example.com",
          password: "password123",
          password_confirmation: "password123",
          first_name: "New",
          last_name: "User",
          phone_number: "(11) 412-3456"
        }
      }
    end

    context "when unauthenticated" do
      it "returns 401" do
        post "/users", params: valid_params
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as a regular user" do
      it "returns 403" do
        post "/users", params: valid_params, headers: auth_headers_for(regular_user)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when authenticated as admin" do
      it "creates a user and returns 201" do
        post "/users", params: valid_params, headers: auth_headers_for(admin)
        expect(response).to have_http_status(:created)
      end
    end

    context "when authenticated as mechanic" do
      it "creates a user and returns 201" do
        post "/users", params: valid_params, headers: auth_headers_for(mechanic)
        expect(response).to have_http_status(:created)
      end
    end

    context "with invalid params" do
      it "returns 422" do
        post "/users", params: { user: { email: "not-an-email" } }, headers: auth_headers_for(admin)
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe "PATCH /users/:id" do
    let(:target_user) { create(:user) }

    context "when unauthenticated" do
      it "returns 401" do
        patch "/users/#{target_user.id}", params: { user: { first_name: "Updated" } }
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as the same user" do
      it "updates the user and returns 200" do
        patch "/users/#{regular_user.id}",
              params: { user: { first_name: "Updated" } },
              headers: auth_headers_for(regular_user)
        expect(response).to have_http_status(:ok)
        expect(regular_user.reload.first_name).to eq("Updated")
      end
    end

    context "when authenticated as admin" do
      it "updates a regular user and returns 200" do
        patch "/users/#{target_user.id}",
              params: { user: { first_name: "Updated" } },
              headers: auth_headers_for(admin)
        expect(response).to have_http_status(:ok)
      end

      it "returns 403 when updating another admin" do
        another_admin = create(:user).tap { |u| u.roles << admin_role }
        patch "/users/#{another_admin.id}",
              params: { user: { first_name: "Updated" } },
              headers: auth_headers_for(admin)
        expect(response).to have_http_status(:forbidden)
      end

      it "returns 403 when updating a superadmin" do
        patch "/users/#{superadmin.id}",
              params: { user: { first_name: "Updated" } },
              headers: auth_headers_for(admin)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when authenticated as a different regular user" do
      it "returns 403" do
        patch "/users/#{target_user.id}",
              params: { user: { first_name: "Updated" } },
              headers: auth_headers_for(regular_user)
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "DELETE /users/:id" do
    let(:target_user) { create(:user) }

    context "when unauthenticated" do
      it "returns 401" do
        delete "/users/#{target_user.id}"
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as superadmin" do
      it "deletes the user and returns 200" do
        delete "/users/#{target_user.id}", headers: auth_headers_for(superadmin)
        expect(response).to have_http_status(:ok)
        expect(User.exists?(target_user.id)).to be false
      end
    end

    context "when authenticated as admin" do
      it "deletes a regular user and returns 200" do
        delete "/users/#{target_user.id}", headers: auth_headers_for(admin)
        expect(response).to have_http_status(:ok)
      end

      it "returns 403 when deleting another admin" do
        another_admin = create(:user).tap { |u| u.roles << admin_role }
        delete "/users/#{another_admin.id}", headers: auth_headers_for(admin)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when authenticated as a regular user" do
      it "returns 403" do
        delete "/users/#{target_user.id}", headers: auth_headers_for(regular_user)
        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
