# frozen_string_literal: true

module Landing
  class AndroidApkStorage
    class Unavailable < StandardError; end

    CACHE_TTL = 45.minutes
    PRESIGNED_TTL = 1.hour.to_i

    def self.configured?
      Storage::S3ClientOptions.configured?
    end

    def self.call
      new.call
    end

    def call
      public_url = ENV.fetch("ANDROID_APK_PUBLIC_URL", nil).presence
      return public_url if public_url

      raise Unavailable, "Android APK storage is not configured" unless self.class.configured?

      Rails.cache.fetch(cache_key, expires_in: CACHE_TTL) { presigned_url }
    end

    private

    def object_key
      ENV.fetch("ANDROID_APK_S3_KEY", "releases/wakupcall.apk")
    end

    def cache_key
      "landing/android_apk_presigned/#{object_key}"
    end

    def presigned_url
      signer = Aws::S3::Presigner.new(client: Storage::S3ClientOptions.client)
      signer.presigned_url(
        :get_object,
        bucket: Storage::S3ClientOptions.bucket_name,
        key: object_key,
        expires_in: PRESIGNED_TTL
      )
    end
  end
end
