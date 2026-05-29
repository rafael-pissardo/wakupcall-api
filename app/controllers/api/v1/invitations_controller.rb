# frozen_string_literal: true

module Api
  module V1
    class InvitationsController < BaseController
      def index
        invitations, meta = paginate(policy_scope(Invitation).order(created_at: :desc))
        render json: { data: InvitationSerializer.new(invitations).serializable_hash, meta: meta }
      end

      def create
        authorize Invitation.new(sender: current_user), :create?
        invitation, token = Invitations::Create.new(sender: current_user, params: invitation_params).call
        render json: InvitationSerializer.new(invitation).serializable_hash.merge(token: token), status: :created
      rescue ActiveRecord::RecordInvalid => e
        Api::ErrorRenderer.render_validation_errors(self, e.record)
      end

      def accept
        invitation = Invitation.find(params[:id])
        authorize invitation, :accept?
        Invitations::Accept.new(user: current_user, invitation: invitation, token: params.require(:token)).call
        render json: InvitationSerializer.new(invitation.reload).serializable_hash
      rescue ArgumentError => e
        Api::ErrorRenderer.render(self, status: :unprocessable_entity, code: "invalid_invitation", message: e.message)
      end

      def decline
        invitation = Invitation.find(params[:id])
        authorize invitation, :decline?
        invitation.update!(status: :declined)
        head :no_content
      end

      private

      def invitation_params
        params.permit(:recipient_email, :message)
      end
    end
  end
end
