# frozen_string_literal: true

module Auth
  class RefreshSession
    Tokens = Auth::IssueTokens::Tokens

    class InvalidRefreshToken < StandardError; end

    def initialize(refresh_token:, request_meta: {})
      @refresh_token = refresh_token
      @request_meta = request_meta
    end

    def call
      raise InvalidRefreshToken, "Missing refresh token" if @refresh_token.blank?

      digest = TokenDigester.digest(@refresh_token)
      session = Session.active.find_by(refresh_token_digest: digest)
      raise InvalidRefreshToken, "Invalid refresh token" unless session

      session.revoke!
      IssueTokens.new(
        user: session.user,
        user_device: session.user_device,
        request_meta: @request_meta
      ).call
    end
  end
end
