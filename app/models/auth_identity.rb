# frozen_string_literal: true

class AuthIdentity < ApplicationRecord
  PROVIDERS = %w[google facebook instagram].freeze

  belongs_to :user

  validates :provider, presence: true, inclusion: { in: PROVIDERS }
  validates :provider_uid, presence: true, uniqueness: { scope: :provider }
end
