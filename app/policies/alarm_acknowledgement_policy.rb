# frozen_string_literal: true

class AlarmAcknowledgementPolicy < ApplicationPolicy
  def create?
    record.alarm_occurrence.alarm.owner_id == user.id
  end
end
