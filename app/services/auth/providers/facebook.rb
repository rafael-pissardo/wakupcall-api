# frozen_string_literal: true

module Auth
  module Providers
    class Facebook
      GRAPH_URL = "https://graph.facebook.com"

      def initialize(access_token)
        @access_token = access_token
      end

      def verify!
        app_id = ENV.fetch("FACEBOOK_APP_ID", nil)
        app_secret = ENV.fetch("FACEBOOK_APP_SECRET", nil)
        raise Error, "Facebook credentials not configured" unless app_id && app_secret

        debug_response = graph_get("/debug_token", input_token: @access_token, access_token: "#{app_id}|#{app_secret}")
        data = debug_response["data"]
        raise Error, "Invalid Facebook token" unless data && data["is_valid"] && data["app_id"] == app_id

        profile = graph_get("/me", fields: "id,name,email,picture", access_token: @access_token)

        Auth::LinkOrMergeIdentity::Profile.new(
          provider_uid: profile["id"],
          email: profile["email"],
          name: profile["name"],
          avatar_url: profile.dig("picture", "data", "url"),
          raw_profile: profile
        )
      end

      private

      def graph_get(path, params)
        response = Faraday.get("#{GRAPH_URL}#{path}", params)
        JSON.parse(response.body).tap do |body|
          raise Error, body.dig("error", "message") || "Facebook API error" if body["error"]
        end
      end
    end
  end
end
