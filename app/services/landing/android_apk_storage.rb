# frozen_string_literal: true

module Landing
  class AndroidApkStorage
    class Unavailable < StandardError; end

    DEFAULT_OBJECT_KEY = "releases/wakupcall.apk"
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

      key = resolve_object_key
      unless key
        bucket = Storage::S3ClientOptions.bucket_name
        raise Unavailable,
              "APK not found in s3://#{bucket}/#{object_key_candidates.join(' or s3://' + bucket + '/')}. " \
              "Run 📦 Sync APK to bucket on GitHub Actions."
      end

      Rails.cache.fetch(cache_key(key), expires_in: CACHE_TTL) { presigned_url(key) }
    end

    private

    def object_key_candidates
      [
        ENV.fetch("ANDROID_APK_S3_KEY", nil).presence,
        DEFAULT_OBJECT_KEY
      ].uniq
    end

    def resolve_object_key
      object_key_candidates.find { |key| object_exists?(key) }
    end

    def object_exists?(key)
      Storage::S3ClientOptions.client.head_object(
        bucket: Storage::S3ClientOptions.bucket_name,
        key: key
      )
      true
    rescue Aws::S3::Errors::NotFound, Aws::S3::Errors::NoSuchKey
      false
    end

    def cache_key(key)
      "landing/android_apk_presigned/#{key}"
    end

    def presigned_url(key)
      signer = Aws::S3::Presigner.new(client: Storage::S3ClientOptions.client)
      signer.presigned_url(
        :get_object,
        bucket: Storage::S3ClientOptions.bucket_name,
        key: key,
        expires_in: PRESIGNED_TTL
      )
    end
  end
end
