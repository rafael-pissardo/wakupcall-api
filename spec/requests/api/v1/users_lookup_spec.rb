# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Users lookup", type: :request do
  let(:viewer) { create(:user, email: "viewer@example.com") }
  let!(:recipient) do
    create(:user, email: "friend@example.com", name: "Friend", timezone: "Europe/Lisbon", username: "friend")
  end

  describe "GET /api/v1/users/lookup" do
    it "returns a minimal profile without email" do
      get "/api/v1/users/lookup",
          params: { email: recipient.email },
          headers: auth_headers(viewer)

      expect(response).to have_http_status(:ok)
      body = json_response
      expect(body["id"]).to eq(recipient.id)
      expect(body).not_to have_key("email")
      expect(body["name"]).to eq("Friend")
      expect(body["username"]).to eq("friend")
      expect(body["timezone"]).to eq("Europe/Lisbon")
    end

    it "returns not found for unknown email" do
      get "/api/v1/users/lookup",
          params: { email: "missing@example.com" },
          headers: auth_headers(viewer)

      expect(response).to have_http_status(:not_found)
      expect(json_response.dig("errors", 0, "code")).to eq("not_found")
    end

    it "returns not found when viewer blocked recipient" do
      create(:blocked_user, blocker: viewer, blocked: recipient)

      get "/api/v1/users/lookup",
          params: { email: recipient.email },
          headers: auth_headers(viewer)

      expect(response).to have_http_status(:not_found)
    end

    it "returns not found when recipient blocked viewer" do
      create(:blocked_user, blocker: recipient, blocked: viewer)

      get "/api/v1/users/lookup",
          params: { email: recipient.email },
          headers: auth_headers(viewer)

      expect(response).to have_http_status(:not_found)
    end

    it "requires email parameter" do
      get "/api/v1/users/lookup", headers: auth_headers(viewer)

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "requires authentication" do
      get "/api/v1/users/lookup", params: { email: recipient.email }

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
