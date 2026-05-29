# frozen_string_literal: true

class AlarmSharePolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      scope.joins(:alarm).where(alarms: { owner_id: user.id }).or(scope.where(sender_id: user.id))
    end
  end

  def show?
    record.alarm.owner_id == user.id || record.sender_id == user.id
  end

  def create?
    user.active?
  end
end
