# frozen_string_literal: true

module Invitations
  class Create
    def initialize(sender:, params:)
      @sender = sender
      @params = params
    end

    def call
      token = SecureRandom.urlsafe_base64(32)
      invitation = @sender.sent_invitations.create!(
        recipient_email: @params[:recipient_email].downcase,
        message: @params[:message],
        token_digest: TokenDigester.digest(token),
        expires_at: 7.days.from_now,
        status: :pending
      )
      [ invitation, token ]
    end
  end
end
