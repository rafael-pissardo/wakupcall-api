# frozen_string_literal: true

module Api
  module V1
    class ReportsController < BaseController
      REPORTABLE_TYPES = {
        "User" => User,
        "WakeMessage" => WakeMessage
      }.freeze

      def create
        reportable = find_reportable
        report = current_user.reports.build(
          reportable: reportable,
          reason: params.require(:reason),
          description: params[:description]
        )
        authorize report, :create?
        report.save!
        render json: ReportSerializer.new(report).serializable_hash, status: :created
      rescue ActiveRecord::RecordInvalid => e
        Api::ErrorRenderer.render_validation_errors(self, e.record)
      end

      private

      def find_reportable
        type = params.require(:reportable_type)
        id = params.require(:reportable_id)
        klass = REPORTABLE_TYPES[type]
        raise ActiveRecord::RecordNotFound unless klass

        klass.find(id)
      end
    end
  end
end
