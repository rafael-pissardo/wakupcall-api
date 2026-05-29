# frozen_string_literal: true

module Api
  module V1
    class AlarmsController < BaseController
      def index
        alarms, meta = paginate(policy_scope(Alarm).order(created_at: :desc))
        render json: { data: AlarmSerializer.new(alarms, params: { viewer: current_user }).serializable_hash, meta: meta }
      end

      def show
        alarm = policy_scope(Alarm).find(params[:id])
        authorize alarm, :show?
        render json: AlarmSerializer.new(alarm, params: { viewer: current_user }).serializable_hash
      end

      def create
        authorize Alarm.new(owner: current_user), :create?
        alarm = Alarms::Create.new(user: current_user, params: alarm_params).call
        render json: AlarmSerializer.new(alarm, params: { viewer: current_user }).serializable_hash, status: :created
      rescue ActiveRecord::RecordInvalid => e
        Api::ErrorRenderer.render_validation_errors(self, e.record)
      end

      def update
        alarm = policy_scope(Alarm).find(params[:id])
        authorize alarm, :update?
        alarm = Alarms::Update.new(alarm: alarm, params: alarm_params).call
        render json: AlarmSerializer.new(alarm, params: { viewer: current_user }).serializable_hash
      rescue ActiveRecord::RecordInvalid => e
        Api::ErrorRenderer.render_validation_errors(self, e.record)
      end

      def destroy
        alarm = policy_scope(Alarm).find(params[:id])
        authorize alarm, :destroy?
        alarm.destroy!
        head :no_content
      end

      def enable
        alarm = policy_scope(Alarm).find(params[:id])
        authorize alarm, :enable?
        alarm.update!(enabled: true)
        render json: AlarmSerializer.new(alarm, params: { viewer: current_user }).serializable_hash
      end

      def disable
        alarm = policy_scope(Alarm).find(params[:id])
        authorize alarm, :disable?
        alarm.update!(enabled: false)
        render json: AlarmSerializer.new(alarm, params: { viewer: current_user }).serializable_hash
      end

      private

      def alarm_params
        params.permit(:title, :local_time, :timezone, :sound_mode, :enabled, recurrence_rule: [ :type, { days: [] }, :date ])
      end
    end
  end
end
