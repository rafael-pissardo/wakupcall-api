# frozen_string_literal: true

class AlarmOccurrencePolicy < ApplicationPolicy
  def create?
    record.alarm.owner_id == user.id
  end

  def show?
    record.alarm.owner_id == user.id
  end
end
