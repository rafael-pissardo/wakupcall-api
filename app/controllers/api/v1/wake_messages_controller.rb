# frozen_string_literal: true

module Api
  module V1
    class WakeMessagesController < BaseController
      def index
        messages, meta = paginate(policy_scope(WakeMessage).order(created_at: :desc))
        render json: {
          data: WakeMessageSerializer.new(messages, params: { viewer: current_user }).serializable_hash,
          meta: meta
        }
      end

      def show
        message = policy_scope(WakeMessage).find(params[:id])
        authorize message, :show?
        render json: WakeMessageSerializer.new(message, params: { viewer: current_user }).serializable_hash
      end

      def create
        authorize WakeMessage.new(creator: current_user), :create?
        message = WakeMessages::Create.new(
          user: current_user,
          params: wake_message_params,
          audio: params[:audio]
        ).call
        render json: WakeMessageSerializer.new(message, params: { viewer: current_user }).serializable_hash, status: :created
      rescue ActiveRecord::RecordInvalid => e
        Api::ErrorRenderer.render_validation_errors(self, e.record)
      end

      def destroy
        message = policy_scope(WakeMessage).find(params[:id])
        authorize message, :destroy?
        message.destroy!
        head :no_content
      end

      def upload_audio
        message = policy_scope(WakeMessage).find(params[:id])
        authorize message, :upload_audio?
        message.audio.attach(params.require(:audio))
        message.save!
        AudioMetadataJob.perform_later(message.id)
        render json: WakeMessageSerializer.new(message, params: { viewer: current_user }).serializable_hash
      rescue ActiveRecord::RecordInvalid => e
        Api::ErrorRenderer.render_validation_errors(self, e.record)
      end

      private

      def wake_message_params
        params.permit(:title, :duration_seconds, :checksum)
      end
    end
  end
end
