# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Me", type: :request do
  let(:user) { create(:user, timezone: "UTC") }

  describe "PATCH /api/v1/me" do
    it "updates timezone and returns the user" do
      patch "/api/v1/me",
            params: { timezone: "America/Sao_Paulo" },
            headers: auth_headers(user)

      expect(response).to have_http_status(:ok)
      expect(json_response["timezone"]).to eq("America/Sao_Paulo")
      expect(user.reload.timezone).to eq("America/Sao_Paulo")
    end

    it "returns validation errors for invalid timezone" do
      patch "/api/v1/me",
            params: { timezone: "Not/A/Timezone" },
            headers: auth_headers(user)

      expect(response).to have_http_status(:unprocessable_entity)
      expect(json_response["errors"]).to be_present
    end

    it "requires authentication" do
      patch "/api/v1/me", params: { timezone: "America/Sao_Paulo" }

      expect(response).to have_http_status(:unauthorized)
    end

    it "updates username and returns the user" do
      patch "/api/v1/me",
            params: { username: "Maria_S" },
            headers: auth_headers(user)

      expect(response).to have_http_status(:ok)
      expect(json_response["username"]).to eq("maria_s")
      expect(user.reload.username).to eq("maria_s")
    end

    it "returns validation errors for duplicate username" do
      create(:user, username: "taken")

      patch "/api/v1/me",
            params: { username: "taken" },
            headers: auth_headers(user)

      expect(response).to have_http_status(:unprocessable_entity)
      expect(json_response["errors"]).to be_present
    end

    it "returns validation errors for invalid username" do
      patch "/api/v1/me",
            params: { username: "ab" },
            headers: auth_headers(user)

      expect(response).to have_http_status(:unprocessable_entity)
      expect(json_response["errors"]).to be_present
    end
  end
end
