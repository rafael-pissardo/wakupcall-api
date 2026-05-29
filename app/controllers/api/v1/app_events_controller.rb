# frozen_string_literal: true

module Api
  module V1
    class AppEventsController < BaseController
      def create
        event = current_user.app_events.build(app_event_params)
        authorize event, :create?
        event.occurred_at ||= Time.current
        if event.save
          render json: AppEventSerializer.new(event).serializable_hash, status: :created
        else
          Api::ErrorRenderer.render_validation_errors(self, event)
        end
      end

      private

      def app_event_params
        params.permit(:event_type, :occurred_at, metadata: {})
      end
    end
  end
end
