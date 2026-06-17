# frozen_string_literal: true

module Api
  module V1
    class WakeDeliveryRequestsController < BaseController
      def index
        requests, meta = paginate(policy_scope(WakeDeliveryRequest).order(scheduled_at: :asc))
        render json: {
          data: WakeDeliveryRequestSerializer.new(requests, params: { viewer: current_user }).serializable_hash,
          meta: meta
        }
      end

      def show
        request = policy_scope(WakeDeliveryRequest).find(params[:id])
        authorize request, :show?
        render json: WakeDeliveryRequestSerializer.new(request, params: { viewer: current_user }).serializable_hash
      end

      def create
        authorize WakeDeliveryRequest.new(sender: current_user), :create?
        request = WakeDeliveryRequests::Create.new(sender: current_user, params: delivery_params).call
        render json: WakeDeliveryRequestSerializer.new(request, params: { viewer: current_user }).serializable_hash, status: :created
      rescue WakeDeliveryRequests::Create::RecipientNotFound => e
        Api::ErrorRenderer.render(self, status: :not_found, code: "not_found", message: e.message)
      rescue ActiveRecord::RecordInvalid => e
        Api::ErrorRenderer.render_validation_errors(self, e.record)
      end

      def destroy
        request = policy_scope(WakeDeliveryRequest).find(params[:id])
        authorize request, :destroy?
        request.update!(status: :cancelled)
        head :no_content
      end

      def accept
        request = policy_scope(WakeDeliveryRequest).find(params[:id])
        authorize request, :accept?
        WakeDeliveryRequests::Accept.new(request: request, recipient: current_user).call
        render json: WakeDeliveryRequestSerializer.new(request.reload, params: { viewer: current_user }).serializable_hash
      rescue ArgumentError => e
        Api::ErrorRenderer.render(self, status: :unprocessable_entity, code: "invalid_request", message: e.message)
      end

      def decline
        request = policy_scope(WakeDeliveryRequest).find(params[:id])
        authorize request, :decline?
        WakeDeliveryRequests::Decline.new(request: request, recipient: current_user).call
        head :no_content
      end

      private

      def delivery_params
        params.permit(:recipient_id, :recipient_email, :wake_message_id, :scheduled_at, :timezone, :recipient_alarm_id)
      end
    end
  end
end
