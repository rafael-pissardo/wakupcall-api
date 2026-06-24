# frozen_string_literal: true

class InvitationPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      scope
        .where(sender_id: user.id)
        .or(scope.where(recipient_id: user.id))
        .or(scope.where(recipient_id: nil).where("lower(recipient_email) = ?", user.email.downcase))
    end
  end

  def show?
    record.sender_id == user.id || recipient?
  end

  def create?
    user.active?
  end

  def accept?
    pending_for_recipient?
  end

  def decline?
    record.sender_id == user.id || recipient?
  end

  private

  def recipient?
    record.recipient_id == user.id ||
      record.recipient_email.to_s.downcase == user.email.to_s.downcase
  end

  def pending_for_recipient?
    record.pending? &&
      !record.expired? &&
      record.recipient_email.to_s.downcase == user.email.to_s.downcase
  end
end
