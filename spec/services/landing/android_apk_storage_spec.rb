# frozen_string_literal: true

require "rails_helper"

RSpec.describe Landing::AndroidApkStorage do
  describe ".configured?" do
    it "is true when bucket credentials are present" do
      keys = %w[AWS_S3_BUCKET_NAME AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY]
      original = ENV.to_hash.slice(*keys)
      ENV["AWS_S3_BUCKET_NAME"] = "wakupcall"
      ENV["AWS_ACCESS_KEY_ID"] = "key"
      ENV["AWS_SECRET_ACCESS_KEY"] = "secret"

      expect(described_class).to be_configured
    ensure
      keys.each do |key|
        if original.key?(key)
          original[key].nil? ? ENV.delete(key) : ENV[key] = original[key]
        else
          ENV.delete(key)
        end
      end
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
      keys = %w[AWS_S3_BUCKET_NAME AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY ANDROID_APK_PUBLIC_URL]
      original = ENV.to_hash.slice(*keys)
      keys.each { |key| ENV.delete(key) }

      expect { described_class.call }.to raise_error(Landing::AndroidApkStorage::Unavailable)
    ensure
      keys.each do |key|
        if original.key?(key)
          original[key].nil? ? ENV.delete(key) : ENV[key] = original[key]
        else
          ENV.delete(key)
        end
      end
    end
  end
end
