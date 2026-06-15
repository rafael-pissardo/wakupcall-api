# frozen_string_literal: true

require "rails_helper"

RSpec.describe Fcm::Client do
  let(:service_account_json) do
    {
      type: "service_account",
      project_id: "wakupcall-test",
      client_email: "test@wakupcall-test.iam.gserviceaccount.com"
    }.to_json
  end

  describe "#send_to_tokens" do
    it "returns not_configured when credentials are missing" do
      result = described_class.new.send_to_tokens(tokens: [ "token" ], title: "Hi", body: "There")

      expect(result).to eq(:not_configured)
    end

    it "sends one FCM v1 request per device token" do
      credentials = instance_double(Google::Auth::ServiceAccountCredentials, access_token: "fake-token")
      allow(Google::Auth::ServiceAccountCredentials).to receive(:make_creds).and_return(credentials)
      allow(credentials).to receive(:fetch_access_token!)

      stub_request(:post, "https://fcm.googleapis.com/v1/projects/wakupcall-test/messages:send")
        .with { |request|
          body = JSON.parse(request.body)
          body.dig("message", "token") == "device-a" &&
            body.dig("message", "notification", "title") == "Wake up" &&
            body.dig("message", "data", "type") == "delivery_pending"
        }
        .to_return(status: 200, body: { name: "projects/wakupcall-test/messages/1" }.to_json)

      previous = ENV["FCM_SERVICE_ACCOUNT_JSON"]
      ENV["FCM_SERVICE_ACCOUNT_JSON"] = service_account_json
      begin
        described_class.new.send_to_tokens(
          tokens: [ "device-a" ],
          title: "Wake up",
          body: "Someone is calling",
          data: { type: "delivery_pending" }
        )
      ensure
        ENV["FCM_SERVICE_ACCOUNT_JSON"] = previous
      end

      expect(WebMock).to have_requested(:post, "https://fcm.googleapis.com/v1/projects/wakupcall-test/messages:send").once
    end
  end
end
