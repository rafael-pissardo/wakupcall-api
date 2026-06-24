# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Auth dev mode", type: :request do
  around do |example|
    original = ENV.fetch("AUTH_DEV_MODE", nil)
    ENV["AUTH_DEV_MODE"] = "true"
    example.run
  ensure
    if original.nil?
      ENV.delete("AUTH_DEV_MODE")
    else
      ENV["AUTH_DEV_MODE"] = original
    end
  end

  describe "POST /api/v1/auth/google" do
    it "accepts dev-google-token without calling Google" do
      expect_any_instance_of(Auth::Providers::Google).not_to receive(:verify!)

      post "/api/v1/auth/google", params: { id_token: "dev-google-token" }

      expect(response).to have_http_status(:created)
      expect(json_response["accessToken"]).to be_present
      expect(json_response["user"]["email"]).to eq("dev.google@wakupcall.test")
    end
  end

  describe "POST /api/v1/auth/facebook" do
    it "accepts dev-facebook-token" do
      post "/api/v1/auth/facebook", params: { access_token: "dev-facebook-token" }

      expect(response).to have_http_status(:created)
      expect(json_response["user"]["email"]).to eq("dev.facebook@wakupcall.test")
    end
  end

  describe "with AUTH_DEV_MODE off" do
    it "rejects dev token via normal provider" do
      ENV["AUTH_DEV_MODE"] = "false"
      allow_any_instance_of(Auth::Providers::Google).to receive(:verify!).and_raise(Auth::Providers::Error, "bad")

      post "/api/v1/auth/google", params: { id_token: "dev-google-token" }

      expect(response).to have_http_status(:unauthorized)
      expect(json_response.dig("errors", 0, "message")).to eq("Invalid credentials")
    end
  end
end
