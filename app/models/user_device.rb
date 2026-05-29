# frozen_string_literal: true

class UserDevice < ApplicationRecord
  PLATFORMS = %w[android ios].freeze

  belongs_to :user
  has_many :sessions, dependent: :nullify

  validates :platform, presence: true, inclusion: { in: PLATFORMS }

  def touch_last_seen!
    update!(last_seen_at: Time.current)
  end
end
