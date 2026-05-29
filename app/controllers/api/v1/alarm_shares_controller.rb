# frozen_string_literal: true

module Api
  module V1
    class AlarmSharesController < BaseController
      def index
        shares = policy_scope(AlarmShare).order(created_at: :desc)
        render json: AlarmShareSerializer.new(shares).serializable_hash
      end

      def create
        alarm = policy_scope(Alarm).find(params.require(:alarm_id))
        share = alarm.alarm_shares.build(sender: current_user, status: :pending)
        authorize share, :create?
        share.save!
        render json: AlarmShareSerializer.new(share).serializable_hash, status: :created
      rescue ActiveRecord::RecordInvalid => e
        Api::ErrorRenderer.render_validation_errors(self, e.record)
      end
    end
  end
end
