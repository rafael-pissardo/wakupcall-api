# frozen_string_literal: true

require "rails_helper"

RSpec.describe Landing::AndroidDownloadUrlResolver do
  describe ".call" do
    it "returns the browser download URL for the latest APK asset" do
      Rails.cache.clear
      stub_request(:get, "https://api.github.com/repos/rafael-pissardo/wakupcall-android/releases/latest")
        .to_return(
          status: 200,
          headers: { "Content-Type" => "application/json" },
          body: {
            tag_name: "v2.10.3",
            assets: [
              {
                name: "wakupcall-v2.10.3.apk",
                browser_download_url: "https://github.com/rafael-pissardo/wakupcall-android/releases/download/v2.10.3/wakupcall-v2.10.3.apk",
              },
            ],
          }.to_json,
        )

      expect(described_class.call).to eq(
        "https://github.com/rafael-pissardo/wakupcall-android/releases/download/v2.10.3/wakupcall-v2.10.3.apk",
      )
    end

    it "prefers wakupcall.apk when both asset names exist" do
      Rails.cache.clear
      stub_request(:get, "https://api.github.com/repos/rafael-pissardo/wakupcall-android/releases/latest")
        .to_return(
          status: 200,
          headers: { "Content-Type" => "application/json" },
          body: {
            tag_name: "v2.11.0",
            assets: [
              {
                name: "wakupcall-v2.11.0.apk",
                browser_download_url: "https://github.com/example/wakupcall-v2.11.0.apk",
              },
              {
                name: "wakupcall.apk",
                browser_download_url: "https://github.com/example/wakupcall.apk",
              },
            ],
          }.to_json,
        )

      expect(described_class.call).to eq("https://github.com/example/wakupcall.apk")
    end

    it "falls back to the static latest URL when GitHub is unavailable" do
      Rails.cache.clear
      stub_request(:get, "https://api.github.com/repos/rafael-pissardo/wakupcall-android/releases/latest")
        .to_return(status: 404)

      expect(described_class.call).to eq(Landing::AndroidDownloadUrlResolver::FALLBACK_URL)
    end
  end
end
