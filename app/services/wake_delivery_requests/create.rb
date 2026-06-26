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
      email = @params[:recipient_email].to_s.strip
      if email.present?
        return Users::LookupByEmail.new(viewer: @sender, email: email).call
      end

      if @params[:recipient_id].present?
        return find_recipient_by_id(@params[:recipient_id])
      end

      raise ArgumentError, "recipient_email or recipient_id is required"
    rescue Users::LookupByEmail::NotFound
      raise RecipientNotFound, "Recipient not found"
    end

    def find_recipient_by_id(recipient_id)
      user = User.not_deleted.find_by(id: recipient_id)
      raise RecipientNotFound, "Recipient not found" unless user
      raise RecipientNotFound, "Recipient not found" if @sender.blocked?(user)
      raise ArgumentError, "Cannot send to yourself" if user.id == @sender.id

      user
    end
  end
end
