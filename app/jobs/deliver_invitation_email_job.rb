# frozen_string_literal: true

class DeliverInvitationEmailJob < ApplicationJob
  queue_as :default

  def perform(invitation_id:, token:, to:)
    unless MailDelivery.configured?
      Rails.logger.info(
        "[DeliverInvitationEmailJob] stub invitation=#{invitation_id} to=#{to}"
      )
      return
    end

    invitation = Invitation.includes(:sender).find(invitation_id)
    InvitationMailer.invite(invitation: invitation, token: token, to: to).deliver_now
  end
end
