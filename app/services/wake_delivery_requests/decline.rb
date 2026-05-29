# frozen_string_literal: true

module WakeDeliveryRequests
  class Decline
    def initialize(request:, recipient:)
      @request = request
      @recipient = recipient
    end

    def call
      raise ActiveRecord::RecordNotFound unless @request.recipient_id == @recipient.id
      raise ArgumentError, "Request is not pending" unless @request.pending?

      @request.update!(status: :declined)
      # Silent decline: no push or app event for sender
      @request
    end
  end
end
