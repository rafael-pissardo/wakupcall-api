# frozen_string_literal: true

module Api
  module V1
    class AlarmOccurrencesController < BaseController
      def create
        alarm = policy_scope(Alarm).find(params.require(:alarm_id))
        occurrence = alarm.alarm_occurrences.build(
          triggered_at: params.fetch(:triggered_at, Time.current),
          timezone: params.fetch(:timezone, alarm.timezone)
        )
        authorize occurrence, :create?
        occurrence.save!
        render json: AlarmOccurrenceSerializer.new(occurrence).serializable_hash, status: :created
      rescue ActiveRecord::RecordInvalid => e
        Api::ErrorRenderer.render_validation_errors(self, e.record)
      end
    end
  end
end
