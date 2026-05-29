# frozen_string_literal: true

class AlarmMessagePolicy < ApplicationPolicy
  def create?
    record.alarm.owner_id == user.id
  end

  def destroy?
    record.alarm.owner_id == user.id
  end
end
