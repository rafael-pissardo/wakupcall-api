# frozen_string_literal: true

module Api
  module V1
    class WakeDeliveryRequestsController < BaseController
      def index
        scope = filtered_scope(policy_scope(WakeDeliveryRequest))
        scope = apply_sort(scope)
        requests, meta = paginate(scope)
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
      rescue ArgumentError => e
        Api::ErrorRenderer.render(self, status: :unprocessable_entity, code: "invalid_request", message: e.message)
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

      def filtered_scope(scope)
        scope = apply_role_filter(scope)
        apply_status_filter(scope)
      end

      def apply_role_filter(scope)
        case params[:role]&.to_s
        when "received"
          scope.where(recipient_id: current_user.id)
        when "sent"
          scope.where(sender_id: current_user.id)
        else
          scope
        end
      end

      def apply_status_filter(scope)
        status = params[:status]&.to_s
        return scope if status.blank?

        scope.where(status: status)
      end

      def apply_sort(scope)
        direction = params[:direction]&.to_s == "asc" ? :asc : :desc
        if params[:role]&.to_s == "received" && params[:status].blank?
          table = WakeDeliveryRequest.arel_table
          pending_status = WakeDeliveryRequest.statuses[:pending]
          pending_first = Arel::Nodes::Case.new
            .when(table[:status].eq(pending_status)).then(0)
            .else(1)
          scope = scope.order(pending_first)
        end
        scope.order(scheduled_at: direction, id: direction)
      end

      def delivery_params
        params.permit(:recipient_id, :recipient_email, :wake_message_id, :scheduled_at, :timezone, :recipient_alarm_id)
      end
    end
  end
end
