# frozen_string_literal: true

require "rails_helper"

RSpec.describe Landing::AndroidApkStorage do
  describe ".configured?" do
    it "is true when bucket credentials are present" do
      original = ENV.to_hash.slice("AWS_S3_BUCKET_NAME", "AWS_ACCESS_KEY_ID", "AWS_SECRET_ACCESS_KEY")
      ENV["AWS_S3_BUCKET_NAME"] = "wakupcall"
      ENV["AWS_ACCESS_KEY_ID"] = "key"
      ENV["AWS_SECRET_ACCESS_KEY"] = "secret"

      expect(described_class).to be_configured
    ensure
      original.each { |key, value| value.nil? ? ENV.delete(key) : ENV[key] = value }
    end
  end

  describe ".call" do
    it "returns ANDROID_APK_PUBLIC_URL when set" do
      original = ENV.fetch("ANDROID_APK_PUBLIC_URL", nil)
      ENV["ANDROID_APK_PUBLIC_URL"] = "https://cdn.example.com/wakupcall.apk"

      expect(described_class.call).to eq("https://cdn.example.com/wakupcall.apk")
    ensure
      if original.nil?
        ENV.delete("ANDROID_APK_PUBLIC_URL")
      else
        ENV["ANDROID_APK_PUBLIC_URL"] = original
      end
    end

    it "raises when storage is not configured and no public URL is set" do
      original = ENV.to_hash.slice("AWS_S3_BUCKET_NAME", "AWS_ACCESS_KEY_ID", "AWS_SECRET_ACCESS_KEY", "ANDROID_APK_PUBLIC_URL")
      ENV.delete("ANDROID_APK_PUBLIC_URL")
      ENV.delete("AWS_S3_BUCKET_NAME")
      ENV.delete("AWS_ACCESS_KEY_ID")
      ENV.delete("AWS_SECRET_ACCESS_KEY")

      expect { described_class.call }.to raise_error(Landing::AndroidApkStorage::Unavailable)
    ensure
      original.each { |key, value| value.nil? ? ENV.delete(key) : ENV[key] = value }
    end
  end
end
