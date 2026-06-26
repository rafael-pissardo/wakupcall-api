# frozen_string_literal: true

class InvitationMailer < ApplicationMailer
  def invite(invitation:, token:, to:)
    @invitation = invitation
    @sender = invitation.sender
    @links = Invitations::BuildLink.new(invitation_id: invitation.id, token: token)
    @web_url = @links.web_url
    @app_url = @links.app_url
    @message = invitation.message

    mail(
      to: to,
      subject: "#{@sender.name.presence || 'Someone'} invited you to WakupCall"
    )
  end
end
