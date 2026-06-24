# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1 rate limiting", type: :request do
  around do |example|
    original_cache = Rack::Attack.cache.store
    Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new
    example.run
  ensure
    Rack::Attack.cache.store = original_cache
    Rack::Attack.reset!
  end

  describe "GET /api/v1/users/lookup" do
    it "returns too many requests after the lookup limit" do
      viewer = create(:user)
      recipient = create(:user, email: "lookup-target@example.com")
      headers = auth_headers(viewer)

      30.times do
        get "/api/v1/users/lookup",
            params: { email: recipient.email },
            headers: headers
        expect(response).not_to have_http_status(:too_many_requests)
      end

      get "/api/v1/users/lookup",
          params: { email: recipient.email },
          headers: headers

      expect(response).to have_http_status(:too_many_requests)
      expect(json_response.dig("errors", 0, "code")).to eq("rate_limited")
    end
  end
end
