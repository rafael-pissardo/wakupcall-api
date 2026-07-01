# frozen_string_literal: true

module Storage
  module S3ClientOptions
    module_function

    def bucket_name
      ENV.fetch("AWS_S3_BUCKET_NAME", nil).presence || ENV.fetch("AWS_BUCKET", nil).presence
    end

    def configured?
      bucket_name.present? &&
        ENV["AWS_ACCESS_KEY_ID"].present? &&
        ENV["AWS_SECRET_ACCESS_KEY"].present?
    end

    def client
      require "aws-sdk-s3"
      Aws::S3::Client.new(**client_options)
    end

    def client_options
      options = {
        access_key_id: ENV["AWS_ACCESS_KEY_ID"],
        secret_access_key: ENV["AWS_SECRET_ACCESS_KEY"],
        region: ENV.fetch("AWS_DEFAULT_REGION", ENV.fetch("AWS_REGION", "us-east-1"))
      }

      endpoint = ENV["AWS_ENDPOINT_URL"].presence || ENV["AWS_ENDPOINT"].presence
      if endpoint
        options[:endpoint] = endpoint
        options[:force_path_style] = path_style_addressing?(endpoint)
      end

      options
    end

    def path_style_addressing?(endpoint)
      return ENV.fetch("AWS_S3_URL_STYLE", "path") == "path" if ENV["AWS_S3_URL_STYLE"].present?

      endpoint.include?("storageapi.dev") || endpoint.include?("railway.app")
    end
  end
end
