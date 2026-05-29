# frozen_string_literal: true

module Api
  module V1
    class AlarmMessagesController < BaseController
      before_action :set_alarm

      def index
        authorize @alarm, :show?
        messages = @alarm.alarm_messages.includes(wake_message: { audio_attachment: :blob }).order(:position)
        render json: AlarmMessageSerializer.new(messages, params: { viewer: current_user }).serializable_hash
      end

      def create
        wake_message = current_user.wake_messages.find(params.require(:wake_message_id))
        alarm_message = @alarm.alarm_messages.build(
          wake_message: wake_message,
          position: params.fetch(:position, @alarm.alarm_messages.count),
          sealed: params.fetch(:sealed, false),
          reveal_audio_at: params[:reveal_audio_at]
        )
        authorize alarm_message, :create?
        alarm_message.save!
        render json: AlarmMessageSerializer.new(alarm_message, params: { viewer: current_user }).serializable_hash, status: :created
      rescue ActiveRecord::RecordInvalid => e
        Api::ErrorRenderer.render_validation_errors(self, e.record)
      end

      def destroy
        alarm_message = @alarm.alarm_messages.find(params[:id])
        authorize alarm_message, :destroy?
        alarm_message.destroy!
        head :no_content
      end

      private

      def set_alarm
        @alarm = policy_scope(Alarm).find(params[:alarm_id])
      end
    end
  end
end
