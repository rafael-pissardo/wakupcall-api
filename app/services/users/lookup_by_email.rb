# frozen_string_literal: true

module Users
  class LookupByEmail
    class NotFound < StandardError; end

    def initialize(viewer:, email:)
      @viewer = viewer
      @email = email
    end

    def call
      normalized = @email.to_s.strip.downcase
      raise NotFound, "Recipient not found" if normalized.blank?

      user = User.not_deleted.find_by("lower(email) = ?", normalized)
      raise NotFound, "Recipient not found" unless user
      raise NotFound, "Recipient not found" if @viewer.blocked?(user)

      user
    end
  end
end
