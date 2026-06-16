# frozen_string_literal: true

require "googleauth"

module Auth
  module Providers
    class Google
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

        ::Google::Auth::IDTokens.verify_oidc(@id_token, aud: client_ids)
      rescue ::Google::Auth::IDTokens::VerificationError => e
        raise Auth::Providers::Error, e.message
      end

      def allowed_client_ids
        ENV.fetch("GOOGLE_CLIENT_ID", "")
          .split(",")
          .map(&:strip)
          .reject(&:empty?)
      end
    end
  end
end
