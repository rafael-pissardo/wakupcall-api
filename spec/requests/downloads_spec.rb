# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Android APK download", type: :request do
  describe "GET /download/android" do
    it "redirects to the stored APK URL" do
      allow(Landing::AndroidApkStorage).to receive(:call)
        .and_return("https://storage.example.com/releases/wakupcall.apk")

      get android_apk_download_path

      expect(response).to redirect_to("https://storage.example.com/releases/wakupcall.apk")
    end

    it "returns not found when APK storage is unavailable" do
      allow(Landing::AndroidApkStorage).to receive(:call)
        .and_raise(Landing::AndroidApkStorage::Unavailable)

      get android_apk_download_path

      expect(response).to have_http_status(:not_found)
    end
  end
end
