# frozen_string_literal: true

class InvitationSerializer < ApplicationSerializer
  attributes :id, :recipient_email, :status, :message, :expires_at, :created_at, :updated_at

  attribute :sender_id do |invitation|
    invitation.sender_id
  end

  attribute :recipient_id do |invitation|
    invitation.recipient_id
  end
end
