# frozen_string_literal: true

module Auth
  module Providers
    class Google
      GOOGLE_CERTS_URL = "https://www.googleapis.com/oauth2/v3/certs"

      def initialize(id_token)
        @id_token = id_token
      end

      def verify!
        payload = decode_token
        raise Auth::Providers::Error, "Invalid Google token" unless payload

        Auth::LinkOrMergeIdentity::Profile.new(
          provider_uid: payload["sub"],
          email: payload["email"],
          name: payload["name"],
          avatar_url: payload["picture"],
          raw_profile: payload
        )
      end

      private

      def decode_token
        client_ids = allowed_client_ids
        raise Auth::Providers::Error, "GOOGLE_CLIENT_ID not configured" if client_ids.empty?

        JWT.decode(@id_token, nil, true, algorithms: %w[RS256]) do |header|
          lookup_jwk(header["kid"])
        end.first.tap do |payload|
          raise Auth::Providers::Error, "Invalid audience" unless valid_audience?(payload, client_ids)
          raise Auth::Providers::Error, "Invalid issuer" unless %w[accounts.google.com https://accounts.google.com].include?(payload["iss"])
        end
      rescue JWT::DecodeError => e
        raise Auth::Providers::Error, e.message
      end

      def lookup_jwk(kid)
        key = jwks[kid]
        return key if key

        @jwks = nil
        jwks[kid]
      end

      def jwks
        @jwks ||= load_jwks
      end

      def load_jwks
        response = Faraday.get(GOOGLE_CERTS_URL)
        raise Auth::Providers::Error, "Failed to fetch Google certificates" unless response.success?

        keys = JSON.parse(response.body)["keys"]
        raise Auth::Providers::Error, "Failed to fetch Google certificates" if keys.blank?

        keys.index_by { |k| k["kid"] }.transform_values do |key|
          JWT::JWK.import(key).public_key
        end
      end

      def allowed_client_ids
        ENV.fetch("GOOGLE_CLIENT_ID", "")
          .split(",")
          .map(&:strip)
          .reject(&:empty?)
      end

      def valid_audience?(payload, client_ids)
        token_client_ids(payload).intersect?(client_ids)
      end

      def token_client_ids(payload)
        ids = Array(payload["aud"]).map(&:to_s)
        azp = payload["azp"].to_s
        ids << azp if azp.present?
        ids.uniq
      end
    end
  end
end
