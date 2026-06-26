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
      notify_recipient_if_registered(invitation)
      deliver_invitation_email(invitation, token)
      [ invitation, token ]
    end

    private

    def deliver_invitation_email(invitation, token)
      DeliverInvitationEmailJob.perform_later(
        invitation_id: invitation.id,
        token: token,
        to: invitation.recipient_email
      )
    end

    def notify_recipient_if_registered(invitation)
      user = User.not_deleted.find_by("lower(email) = ?", invitation.recipient_email)
      return unless user

      sender_name = @sender.name.presence || "Someone"
      DeliverPushNotificationJob.perform_later(
        user_id: user.id,
        title: "You're invited to WakupCall",
        body: "#{sender_name} invited you to connect on WakupCall",
        data: { type: "invitation_received", invitation_id: invitation.id }
      )
    end
  end
end
