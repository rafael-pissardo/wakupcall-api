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
      notify_sender
      @invitation
    end

    private

    def notify_sender
      recipient_name = @user.name.presence || "Someone"
      DeliverPushNotificationJob.perform_later(
        user_id: @invitation.sender_id,
        title: "Invitation accepted",
        body: "#{recipient_name} joined WakupCall through your invite",
        data: { type: "invitation_accepted", invitation_id: @invitation.id }
      )
    end

    def token_matches?
      TokenDigester.digest(@token) == @invitation.token_digest
    end
  end
end
