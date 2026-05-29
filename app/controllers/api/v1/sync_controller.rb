# frozen_string_literal: true

module Api
  module V1
    class SyncController < BaseController
      def show
        payload = Sync::BuildPayload.new(
          user: current_user,
          updated_since: params[:updated_since]&.then { |v| Time.zone.parse(v) }
        ).call
        render json: JsonKeyTransform.camelize_keys(payload)
      end
    end
  end
end
