# frozen_string_literal: true

class AlarmShare < ApplicationRecord
  enum :status, { pending: 0, accepted: 1, declined: 2, revoked: 3 }

  belongs_to :alarm
  belongs_to :sender, class_name: "User", inverse_of: :alarm_shares

  validates :sender_id, uniqueness: { scope: :alarm_id }
end
