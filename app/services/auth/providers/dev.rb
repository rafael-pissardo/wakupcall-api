# frozen_string_literal: true

module Auth
  module Providers
    class Dev
      PROFILES = {
        "dev-google-token" => {
          provider_uid: "dev-google-uid",
          email: "dev.google@wakupcall.test",
          name: "Dev Google User",
          avatar_url: nil
        },
        "dev-facebook-token" => {
          provider_uid: "dev-facebook-uid",
          email: "dev.facebook@wakupcall.test",
          name: "Dev Facebook User",
          avatar_url: nil
        },
        "dev-instagram-token" => {
          provider_uid: "dev-instagram-uid",
          email: "dev.instagram@wakupcall.test",
          name: "Dev Instagram User",
          avatar_url: nil
        }
      }.freeze

      def initialize(token, provider:)
        @token = token.to_s
        @provider = provider.to_s
      end

      def verify!
        unless Auth::DevMode.enabled?
          raise Auth::Providers::Error, "Dev auth is disabled"
        end

        unless Auth::DevMode.dev_token?(@token)
          raise Auth::Providers::Error, "Invalid dev token"
        end

        data = PROFILES[@token]
        raise Auth::Providers::Error, "Unknown dev token" unless data

        Rails.logger.info("[Auth::DevMode] Login via dev token for provider=#{@provider} email=#{data[:email]}")

        Auth::LinkOrMergeIdentity::Profile.new(
          provider_uid: data[:provider_uid],
          email: data[:email],
          name: data[:name],
          avatar_url: data[:avatar_url],
          raw_profile: { "dev" => true, "provider" => @provider, "token" => @token }
        )
      end
    end
  end
end
