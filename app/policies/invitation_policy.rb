# frozen_string_literal: true

class InvitationPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      scope.where(sender_id: user.id).or(scope.where(recipient_id: user.id))
    end
  end

  def show?
    record.sender_id == user.id || record.recipient_id == user.id
  end

  def create?
    user.active?
  end

  def accept?
    record.pending?
  end

  def decline?
    record.sender_id == user.id || record.recipient_email.downcase == user.email.downcase
  end
end
