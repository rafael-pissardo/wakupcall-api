# frozen_string_literal: true

class ExpirePendingWakeDeliveryRequestsJob < ApplicationJob
  queue_as :default

  def perform
    WakeDeliveryRequests::ExpirePending.new.call
  end
end
