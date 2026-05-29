# frozen_string_literal: true

module Api
  module V1
    class BlockedUsersController < BaseController
      def create
        blocked = User.not_deleted.find(params.require(:blocked_id))
        record = current_user.blocked_users.build(blocked: blocked)
        authorize record, :create?
        record.save!
        render json: BlockedUserSerializer.new(record).serializable_hash, status: :created
      rescue ActiveRecord::RecordInvalid => e
        Api::ErrorRenderer.render_validation_errors(self, e.record)
      end

      def destroy
        record = policy_scope(BlockedUser).find_by!(blocked_id: params[:id])
        authorize record, :destroy?
        record.destroy!
        head :no_content
      end
    end
  end
end
