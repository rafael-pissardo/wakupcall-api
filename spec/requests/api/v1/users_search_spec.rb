# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Users search", type: :request do
  let(:viewer) { create(:user, username: "viewer") }
  let!(:maria) do
    create(:user, email: "maria@example.com", username: "maria", name: "Maria", timezone: "Europe/Lisbon")
  end

  describe "GET /api/v1/users/search" do
    it "returns matching users" do
      get "/api/v1/users/search",
          params: { q: "maria" },
          headers: auth_headers(viewer)

      expect(response).to have_http_status(:ok)
      body = json_response
      expect(body["data"].size).to eq(1)
      expect(body.dig("data", 0, "id")).to eq(maria.id)
      expect(body.dig("data", 0, "username")).to eq("maria")
      expect(body.dig("data", 0, "name")).to eq("Maria")
      expect(body.dig("data", 0)).not_to have_key("email")
    end

    it "returns empty data for short queries" do
      get "/api/v1/users/search",
          params: { q: "m" },
          headers: auth_headers(viewer)

      expect(response).to have_http_status(:ok)
      expect(json_response["data"]).to eq([])
    end

    it "requires q parameter" do
      get "/api/v1/users/search", headers: auth_headers(viewer)

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "requires authentication" do
      get "/api/v1/users/search", params: { q: "maria" }

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
