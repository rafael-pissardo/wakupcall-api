# frozen_string_literal: true

module Invitations
  class BuildLink
    def initialize(invitation_id:, token:)
      @invitation_id = invitation_id
      @token = token
    end

    def web_url
      "#{web_base}/invite/#{@invitation_id}?token=#{encoded_token}"
    end

    def app_url
      "wakupcall://invite/#{@invitation_id}?token=#{encoded_token}"
    end

    private

    def encoded_token
      CGI.escape(@token)
    end

    def web_base
      ENV.fetch("INVITE_LINK_BASE_URL") do
        host = ENV.fetch("MAILER_DEFAULT_HOST", "localhost:3000")
        protocol = Rails.env.production? ? "https" : "http"
        "#{protocol}://#{host}"
      end.chomp("/")
    end
  end
end
