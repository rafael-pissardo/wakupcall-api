# frozen_string_literal: true

class WakeDeliveryRequestPolicy < ApplicationPolicy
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
    record.recipient_id == user.id && record.pending?
  end

  def decline?
    record.recipient_id == user.id && record.pending?
  end

  def destroy?
    record.sender_id == user.id && record.pending?
  end
end
