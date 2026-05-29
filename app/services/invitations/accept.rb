# frozen_string_literal: true

module Invitations
  class Accept
    def initialize(user:, invitation:, token:)
      @user = user
      @invitation = invitation
      @token = token
    end

    def call
      raise ArgumentError, "Invalid token" unless TokenDigester.digest(@token) == @invitation.token_digest
      raise ArgumentError, "Email mismatch" unless @user.email.downcase == @invitation.recipient_email.downcase
      raise ArgumentError, "Invitation expired" if @invitation.expired?

      @invitation.update!(status: :accepted, recipient: @user)
      @invitation
    end
  end
end
