# frozen_string_literal: true

require "googleauth"

module Fcm
  class Client
    FCM_SCOPE = "https://www.googleapis.com/auth/firebase.messaging"
    SEND_URL = "https://fcm.googleapis.com/v1/projects/%<project_id>s/messages:send"

    def configured?
      service_account_json.present?
    end

    def send_to_tokens(tokens:, title:, body:, data: {})
      return :not_configured unless configured?
      return :no_tokens if tokens.blank?

      string_data = data.stringify_keys.transform_values(&:to_s)
      tokens.each do |token|
        send_to_token(token, title, body, string_data)
      end

      :sent
    end

    private

    def service_account_json
      ENV.fetch("FCM_SERVICE_ACCOUNT_JSON", nil).presence
    end

    def project_id
      @project_id ||= JSON.parse(service_account_json).fetch("project_id")
    end

    def send_to_token(token, title, body, data)
      message = {
        token: token,
        notification: { title: title, body: body }
      }
      message[:data] = data if data.present?

      payload = { message: message }

      response = Faraday.post(format(SEND_URL, project_id: project_id)) do |req|
        req.headers["Authorization"] = "Bearer #{access_token}"
        req.headers["Content-Type"] = "application/json"
        req.body = payload.to_json
      end

      Rails.logger.info("[Fcm::Client] status=#{response.status} token_prefix=#{token.to_s[0, 8]}")
      response
    end

    def access_token
      @access_token ||= begin
        credentials = Google::Auth::ServiceAccountCredentials.make_creds(
          json_key_io: StringIO.new(service_account_json),
          scope: FCM_SCOPE
        )
        credentials.fetch_access_token!
        credentials.access_token
      end
    end
  end
end
