# frozen_string_literal: true

module WakeDeliveryRequests
  class Create
    class RecipientNotFound < StandardError; end

    def initialize(sender:, params:)
      @sender = sender
      @params = params
    end

    def call
      recipient = resolve_recipient
      wake_message = @sender.wake_messages.find(@params[:wake_message_id])

      request = WakeDeliveryRequest.create!(
        sender: @sender,
        recipient: recipient,
        wake_message: wake_message,
        scheduled_at: @params[:scheduled_at],
        timezone: @params[:timezone] || recipient.timezone,
        reveal_audio_at: @params[:scheduled_at],
        status: :pending
      )

      DeliverPushNotificationJob.perform_later(
        user_id: recipient.id,
        title: "WakupCall request",
        body: "#{@sender.name || 'Someone'} wants to send you a good morning on #{request.scheduled_at.in_time_zone(request.timezone).strftime('%A at %H:%M')}",
        data: { type: "wake_delivery_request", request_id: request.id }
      )

      request
    end

    private

    def resolve_recipient
      email = @params[:recipient_email].to_s.strip.downcase
      if email.present?
        recipient = User.not_deleted.find_by("lower(email) = ?", email)
        raise RecipientNotFound, "Recipient not found" unless recipient

        return recipient
      end

      raise ArgumentError, "recipient_email or recipient_id is required" if @params[:recipient_id].blank?

      User.not_deleted.find(@params[:recipient_id])
    end
  end
end
