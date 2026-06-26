# frozen_string_literal: true

module WakeDeliveryRequests
  class ExpirePending
    def call
      WakeDeliveryRequest.pending.where("scheduled_at <= ?", Time.current).find_each do |request|
        expire_request(request)
      end
    end

    private

    def expire_request(request)
      request.with_lock do
        next unless request.pending?

        request.update!(status: :expired)
        notify_sender(request)
      end
    end

    def notify_sender(request)
      recipient_name = request.recipient.name.presence || "Someone"
      DeliverPushNotificationJob.perform_later(
        user_id: request.sender_id,
        title: "Surprise expired",
        body: "#{recipient_name} did not authorize your wake-up surprise in time",
        data: { type: "wake_delivery_expired", request_id: request.id }
      )
    end
  end
end
