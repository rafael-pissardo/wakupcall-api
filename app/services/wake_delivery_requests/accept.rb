# frozen_string_literal: true

module WakeDeliveryRequests
  class Accept
    def initialize(request:, recipient:)
      @request = request
      @recipient = recipient
    end

    def call
      raise ActiveRecord::RecordNotFound unless @request.recipient_id == @recipient.id
      raise ArgumentError, "Request is not pending" unless @request.pending?

      alarm = @request.recipient_alarm || create_alarm
      AlarmMessage.create!(
        alarm: alarm,
        wake_message: @request.wake_message,
        position: alarm.alarm_messages.count,
        sealed: true,
        reveal_audio_at: @request.reveal_audio_at || @request.scheduled_at
      )

      @request.update!(status: :accepted, recipient_alarm: alarm)
      @request
    end

    private

    def create_alarm
      scheduled = @request.scheduled_at.in_time_zone(@request.timezone)
      Alarm.create!(
        owner: @recipient,
        title: "WakupCall from #{@request.sender.name || 'friend'}",
        local_time: scheduled.strftime("%H:%M:%S"),
        timezone: @request.timezone,
        recurrence_rule: { type: "once", date: scheduled.to_date.iso8601 },
        enabled: true
      )
    end
  end
end
