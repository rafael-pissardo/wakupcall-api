# frozen_string_literal: true

module Auth
  class IssueTokens
    Tokens = Data.define(:access_token, :refresh_token, :expires_in, :session)

    def initialize(user:, user_device: nil, request_meta: {})
      @user = user
      @user_device = user_device
      @request_meta = request_meta
    end

    def call
      Auth::SessionUserEligibility.ensure!(@user)

      refresh_token = SecureRandom.urlsafe_base64(32)
      session = Session.create!(
        user: @user,
        user_device: @user_device,
        refresh_token_digest: TokenDigester.digest(refresh_token),
        expires_at: Session::REFRESH_TOKEN_TTL.from_now,
        user_agent: @request_meta[:user_agent],
        ip_address: @request_meta[:ip_address]
      )

      Tokens.new(
        access_token: JwtService.encode(@user),
        refresh_token: refresh_token,
        expires_in: JwtService::ACCESS_TOKEN_TTL.to_i,
        session: session
      )
    end
  end
end
