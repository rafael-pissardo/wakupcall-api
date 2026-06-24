# frozen_string_literal: true

module Invitations
  class Accept
    class InvalidToken < StandardError; end

    def initialize(user:, invitation:, token:)
      @user = user
      @invitation = invitation
      @token = token
    end

    def call
      raise InvalidToken unless token_matches?

      @invitation.update!(status: :accepted, recipient: @user)
      @invitation
    end

    private

    def token_matches?
      TokenDigester.digest(@token) == @invitation.token_digest
    end
  end
end
