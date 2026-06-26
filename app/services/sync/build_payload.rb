# frozen_string_literal: true

module Sync
  class BuildPayload
    def initialize(user:, updated_since: nil)
      @user = user
      @updated_since = updated_since
    end

    def call
      {
        synced_at: Time.current.iso8601,
        server_time: Time.current.iso8601,
        alarms: serialize_alarms,
        wake_messages: serialize_wake_messages,
        wake_delivery_requests: serialize_delivery_requests,
        invitations: serialize_invitations,
        permissions: serialize_permissions
      }
    end

    private

    def alarms_scope
      scope = @user.alarms.includes(alarm_messages: { wake_message: { audio_attachment: :blob } })
      scope = scope.where("alarms.updated_at >= ?", @updated_since) if @updated_since.present?
      scope
    end

    def serialize_alarms
      alarms_scope.map { |alarm| AlarmSerializer.new(alarm, params: { viewer: @user }).serializable_hash }
    end

    def serialize_wake_messages
      owned = @user.wake_messages.includes(audio_attachment: :blob)
      linked = WakeMessage.joins(:alarm_messages).where(alarm_messages: { alarm_id: @user.alarms.select(:id) })
      messages = WakeMessage.where(id: owned.select(:id)).or(WakeMessage.where(id: linked.select(:id))).distinct
      messages = messages.includes(audio_attachment: :blob, alarm_messages: :alarm)
      messages = messages.where("wake_messages.updated_at >= ?", @updated_since) if @updated_since.present?
      messages.map { |m| WakeMessageSerializer.new(m, params: { viewer: @user }).serializable_hash }
    end

    def serialize_delivery_requests
      requests = WakeDeliveryRequest.where(recipient: @user).or(WakeDeliveryRequest.where(sender: @user))
      requests = requests.where("wake_delivery_requests.updated_at >= ?", @updated_since) if @updated_since.present?
      requests.map { |r| WakeDeliveryRequestSerializer.new(r, params: { viewer: @user }).serializable_hash }
    end

    def serialize_invitations
      invitations = Invitation
        .where(sender_id: @user.id)
        .or(Invitation.where(recipient_id: @user.id))
        .or(Invitation.where(recipient_id: nil).where("lower(recipient_email) = ?", @user.email.downcase))
      invitations = invitations.where("invitations.updated_at >= ?", @updated_since) if @updated_since.present?
      invitations.map { |invitation| InvitationSerializer.new(invitation).serializable_hash }
    end

    def serialize_permissions
      AlarmShare.includes(:alarm, :sender).joins(:alarm).where(alarms: { owner_id: @user.id }).map do |share|
        {
          alarm_id: share.alarm_id,
          sender_id: share.sender_id,
          status: share.status
        }
      end
    end
  end
end
