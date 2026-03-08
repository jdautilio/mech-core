require "rails_helper"

RSpec.describe "Api::V1::Users::Roles", type: :request do
  let(:password) { "password123" }

  let(:superadmin_role) { Role.find_or_create_by!(name: "superadmin") { |r| r.code = 1 } }
  let(:admin_role)      { Role.find_or_create_by!(name: "admin")      { |r| r.code = 2 } }
  let(:mechanic_role)   { Role.find_or_create_by!(name: "mechanic")   { |r| r.code = 3 } }

  let(:superadmin)   { create(:user).tap { |u| u.roles << superadmin_role } }
  let(:admin)        { create(:user).tap { |u| u.roles << admin_role } }
  let(:regular_user) { create(:user) }
  let(:target_user)  { create(:user) }

  def auth_headers_for(user)
    post "/api/v1/auth/login", params: { email: user.email, password: password }
    token = JSON.parse(response.body)["token"]
    { "Authorization" => "Bearer #{token}" }
  end

  describe "GET /api/v1/users/:user_id/roles" do
    context "when unauthenticated" do
      it "returns 401" do
        get "/api/v1/users/#{target_user.id}/roles"
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as the target user" do
      it "returns 200 with the user's roles" do
        target_user.roles << mechanic_role
        get "/api/v1/users/#{target_user.id}/roles", headers: auth_headers_for(target_user)
        expect(response).to have_http_status(:ok)
        ids = JSON.parse(response.body).map { |r| r["id"] }
        expect(ids).to include(mechanic_role.id)
      end
    end

    context "when authenticated as admin" do
      it "returns 200 with the user's roles" do
        get "/api/v1/users/#{target_user.id}/roles", headers: auth_headers_for(admin)
        expect(response).to have_http_status(:ok)
      end
    end

    context "when authenticated as superadmin" do
      it "returns 200 with the user's roles" do
        get "/api/v1/users/#{target_user.id}/roles", headers: auth_headers_for(superadmin)
        expect(response).to have_http_status(:ok)
      end
    end

    context "when authenticated as a different regular user" do
      it "returns 403" do
        get "/api/v1/users/#{target_user.id}/roles", headers: auth_headers_for(regular_user)
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "POST /api/v1/users/:user_id/roles" do
    context "when unauthenticated" do
      it "returns 401" do
        post "/api/v1/users/#{target_user.id}/roles", params: { role: { code: mechanic_role.code } }
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as admin" do
      it "returns 403 (only superadmin can assign roles)" do
        post "/api/v1/users/#{target_user.id}/roles",
             params: { role: { code: mechanic_role.code } },
             headers: auth_headers_for(admin)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when authenticated as a regular user" do
      it "returns 403" do
        post "/api/v1/users/#{target_user.id}/roles",
             params: { role: { code: mechanic_role.code } },
             headers: auth_headers_for(regular_user)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when authenticated as superadmin" do
      it "assigns the role and returns 200" do
        post "/api/v1/users/#{target_user.id}/roles",
             params: { role: { code: mechanic_role.code } },
             headers: auth_headers_for(superadmin)
        expect(response).to have_http_status(:ok)
        expect(target_user.reload.roles).to include(mechanic_role)
      end

      it "returns the user's updated roles in the response" do
        post "/api/v1/users/#{target_user.id}/roles",
             params: { role: { code: mechanic_role.code } },
             headers: auth_headers_for(superadmin)
        ids = JSON.parse(response.body).map { |r| r["id"] }
        expect(ids).to include(mechanic_role.id)
      end

      it "is idempotent when role is already assigned" do
        target_user.roles << mechanic_role
        post "/api/v1/users/#{target_user.id}/roles",
             params: { role: { code: mechanic_role.code } },
             headers: auth_headers_for(superadmin)
        expect(response).to have_http_status(:ok)
        expect(target_user.reload.roles.where(code: mechanic_role.code).count).to eq(1)
      end

      it "returns 422 when code is missing" do
        post "/api/v1/users/#{target_user.id}/roles",
             params: { role: { code: "" } },
             headers: auth_headers_for(superadmin)
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "returns 422 when role code does not exist" do
        post "/api/v1/users/#{target_user.id}/roles",
             params: { role: { code: 9999 } },
             headers: auth_headers_for(superadmin)
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe "DELETE /api/v1/users/:user_id/roles/:code" do
    context "when unauthenticated" do
      it "returns 401" do
        delete "/api/v1/users/#{target_user.id}/roles/#{mechanic_role.code}"
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as admin" do
      it "returns 403" do
        target_user.roles << mechanic_role
        delete "/api/v1/users/#{target_user.id}/roles/#{mechanic_role.code}",
               headers: auth_headers_for(admin)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when authenticated as a regular user" do
      it "returns 403" do
        target_user.roles << mechanic_role
        delete "/api/v1/users/#{target_user.id}/roles/#{mechanic_role.code}",
               headers: auth_headers_for(regular_user)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when authenticated as superadmin" do
      it "removes the role and returns 200" do
        target_user.roles << mechanic_role
        delete "/api/v1/users/#{target_user.id}/roles/#{mechanic_role.code}",
               headers: auth_headers_for(superadmin)
        expect(response).to have_http_status(:ok)
        expect(target_user.reload.roles).not_to include(mechanic_role)
      end

      it "returns a success message" do
        target_user.roles << mechanic_role
        delete "/api/v1/users/#{target_user.id}/roles/#{mechanic_role.code}",
               headers: auth_headers_for(superadmin)
        expect(JSON.parse(response.body)).to have_key("message")
      end

      it "returns 404 when the role is not assigned to the user" do
        delete "/api/v1/users/#{target_user.id}/roles/#{mechanic_role.code}",
               headers: auth_headers_for(superadmin)
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
