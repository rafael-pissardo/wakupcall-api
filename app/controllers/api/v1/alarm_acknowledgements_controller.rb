# frozen_string_literal: true

module Api
  module V1
    class AlarmAcknowledgementsController < BaseController
      def create
        occurrence = AlarmOccurrence.joins(:alarm).where(alarms: { owner_id: current_user.id }).find(params[:alarm_occurrence_id])
        acknowledgement = occurrence.alarm_acknowledgements.build(
          user: current_user,
          action: params.require(:action),
          acknowledged_at: params.fetch(:acknowledged_at, Time.current)
        )
        authorize acknowledgement, :create?
        acknowledgement.save!
        render json: AlarmAcknowledgementSerializer.new(acknowledgement).serializable_hash, status: :created
      rescue ActiveRecord::RecordInvalid => e
        Api::ErrorRenderer.render_validation_errors(self, e.record)
      end
    end
  end
end
