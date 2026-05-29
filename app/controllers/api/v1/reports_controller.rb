# frozen_string_literal: true

module Api
  module V1
    class ReportsController < BaseController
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
        type.constantize.find(id)
      rescue NameError
        raise ActiveRecord::RecordNotFound
      end
    end
  end
end
