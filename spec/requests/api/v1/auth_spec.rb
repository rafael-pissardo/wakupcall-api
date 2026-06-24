# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Auth", type: :request do
  describe "POST /api/v1/auth/google" do
    let(:profile) do
      Auth::LinkOrMergeIdentity::Profile.new(
        provider_uid: "google-123",
        email: "alice@example.com",
        name: "Alice",
        avatar_url: "https://example.com/a.png",
        raw_profile: { "sub" => "google-123" }
      )
    end

    before do
      allow_any_instance_of(Auth::Providers::Google).to receive(:verify!).and_return(profile)
    end

    it "creates a user and returns tokens" do
      post "/api/v1/auth/google", params: { id_token: "valid-token" }

      expect(response).to have_http_status(:created)
      body = json_response
      expect(body["accessToken"]).to be_present
      expect(body["refreshToken"]).to be_present
      expect(body["user"]["email"]).to eq("alice@example.com")
      expect(body["user"]).not_to have_key("rawProfile")
    end
  end

  describe "POST /api/v1/auth/refresh" do
    it "rotates refresh token" do
      user = create(:user)
      refresh_token = SecureRandom.urlsafe_base64(32)
      create(:session, user: user, refresh_token_digest: TokenDigester.digest(refresh_token))

      post "/api/v1/auth/refresh", params: { refresh_token: refresh_token }

      expect(response).to have_http_status(:ok)
      expect(json_response["accessToken"]).to be_present
      expect(json_response["refreshToken"]).not_to eq(refresh_token)
    end

    it "rejects refresh for suspended users" do
      user = create(:user, status: :suspended)
      refresh_token = SecureRandom.urlsafe_base64(32)
      create(:session, user: user, refresh_token_digest: TokenDigester.digest(refresh_token))

      post "/api/v1/auth/refresh", params: { refresh_token: refresh_token }

      expect(response).to have_http_status(:unauthorized)
      expect(json_response.dig("errors", 0, "code")).to eq("invalid_refresh_token")
    end
  end

  describe "POST /api/v1/auth/instagram" do
    it "returns forbidden when disabled" do
      post "/api/v1/auth/instagram", params: { access_token: "x" }

      expect(response).to have_http_status(:forbidden)
    end
  end
end
