# frozen_string_literal: true

require "rails_helper"

RSpec.describe Auth::Providers::Google do
  subject(:provider) { described_class.new("token") }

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

  describe "#verify!" do
    it "delegates token verification to Google::Auth::IDTokens" do
      original = ENV.fetch("GOOGLE_CLIENT_ID", nil)
      ENV["GOOGLE_CLIENT_ID"] = "web-id.apps.googleusercontent.com"
      payload = {
        "sub" => "google-uid",
        "email" => "user@example.com",
        "name" => "User",
        "picture" => "https://example.com/avatar.png"
      }
      allow(::Google::Auth::IDTokens).to receive(:verify_oidc)
        .with("token", aud: [ "web-id.apps.googleusercontent.com" ])
        .and_return(payload)

      profile = provider.verify!

      expect(profile.provider_uid).to eq("google-uid")
      expect(profile.email).to eq("user@example.com")
    ensure
      if original.nil?
        ENV.delete("GOOGLE_CLIENT_ID")
      else
        ENV["GOOGLE_CLIENT_ID"] = original
      end
    end
  end
end
