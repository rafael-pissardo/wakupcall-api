# frozen_string_literal: true

class AlarmOccurrence < ApplicationRecord
  belongs_to :alarm
  has_many :alarm_acknowledgements, dependent: :destroy

  validates :triggered_at, presence: true
  validates :timezone, presence: true
end
