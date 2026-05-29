# frozen_string_literal: true

class PurgeExpiredSessionsJob < ApplicationJob
  queue_as :default

  def perform
    Session.where("expires_at < ? OR revoked_at IS NOT NULL", 30.days.ago).delete_all
  end
end
