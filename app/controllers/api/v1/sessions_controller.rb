# frozen_string_literal: true

module Api
  module V1
    class SessionsController < BaseController
      def index
        sessions = policy_scope(Session).order(created_at: :desc)
        render json: SessionSerializer.new(sessions).serializable_hash
      end

      def destroy
        session = policy_scope(Session).find(params[:id])
        authorize session, :destroy?
        session.revoke!
        head :no_content
      end
    end
  end
end
