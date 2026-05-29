# frozen_string_literal: true

class AlarmAcknowledgement < ApplicationRecord
  enum :action, { woke_up: 0, snoozed: 1, dismissed: 2, missed: 3 }

  belongs_to :alarm_occurrence
  belongs_to :user

  validates :acknowledged_at, presence: true
  validates :user_id, uniqueness: { scope: :alarm_occurrence_id }
end
