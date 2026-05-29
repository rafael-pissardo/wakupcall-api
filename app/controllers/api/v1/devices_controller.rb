# frozen_string_literal: true

module Api
  module V1
    class DevicesController < BaseController
      def index
        devices = policy_scope(UserDevice)
        render json: UserDeviceSerializer.new(devices).serializable_hash
      end

      def create
        device = current_user.user_devices.build(device_params)
        authorize device, :create?
        device.last_seen_at = Time.current
        if device.save
          render json: UserDeviceSerializer.new(device).serializable_hash, status: :created
        else
          Api::ErrorRenderer.render_validation_errors(self, device)
        end
      end

      def update
        device = current_user.user_devices.find(params[:id])
        authorize device, :update?
        device.assign_attributes(device_params)
        device.last_seen_at = Time.current
        if device.save
          render json: UserDeviceSerializer.new(device).serializable_hash
        else
          Api::ErrorRenderer.render_validation_errors(self, device)
        end
      end

      def destroy
        device = current_user.user_devices.find(params[:id])
        authorize device, :destroy?
        device.destroy!
        head :no_content
      end

      private

      def device_params
        params.permit(:platform, :push_token, :app_version, :os_version, :device_model, :exact_alarm_capable)
      end
    end
  end
end
