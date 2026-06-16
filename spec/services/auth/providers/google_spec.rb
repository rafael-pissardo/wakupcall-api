# frozen_string_literal: true

require "rails_helper"

RSpec.describe Auth::Providers::Google do
  subject(:provider) { described_class.new("token") }

  describe "#valid_audience?" do
    def valid_audience?(payload, client_ids)
      provider.send(:valid_audience?, payload, client_ids)
    end

    it "accepts a matching string audience" do
      ids = [ "web-client.apps.googleusercontent.com" ]
      expect(valid_audience?({ "aud" => "web-client.apps.googleusercontent.com" }, ids)).to be true
    end

    it "accepts a matching audience inside an array" do
      ids = [ "web-client.apps.googleusercontent.com" ]
      payload = { "aud" => %w[ android-client.apps.googleusercontent.com web-client.apps.googleusercontent.com ] }
      expect(valid_audience?(payload, ids)).to be true
    end

    it "accepts any configured client id" do
      ids = %w[ web-client.apps.googleusercontent.com android-client.apps.googleusercontent.com ]
      expect(valid_audience?({ "aud" => "android-client.apps.googleusercontent.com" }, ids)).to be true
    end

    it "accepts the authorized party client id" do
      ids = [ "android-client.apps.googleusercontent.com" ]
      payload = {
        "aud" => "web-client.apps.googleusercontent.com",
        "azp" => "android-client.apps.googleusercontent.com",
      }
      expect(valid_audience?(payload, ids)).to be true
    end

    it "rejects unknown audiences" do
      ids = [ "web-client.apps.googleusercontent.com" ]
      expect(valid_audience?({ "aud" => "other-client.apps.googleusercontent.com" }, ids)).to be false
    end
  end

  describe "#allowed_client_ids" do
    it "parses comma-separated GOOGLE_CLIENT_ID values" do
      original = ENV.fetch("GOOGLE_CLIENT_ID", nil)
      ENV["GOOGLE_CLIENT_ID"] = " web-id.apps.googleusercontent.com , android-id.apps.googleusercontent.com "
      expect(provider.send(:allowed_client_ids)).to eq(
        %w[ web-id.apps.googleusercontent.com android-id.apps.googleusercontent.com ]
      )
    ensure
      if original.nil?
        ENV.delete("GOOGLE_CLIENT_ID")
      else
        ENV["GOOGLE_CLIENT_ID"] = original
      end
    end
  end
end
