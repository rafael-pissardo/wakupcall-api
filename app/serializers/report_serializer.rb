# frozen_string_literal: true

class ReportSerializer < ApplicationSerializer
  attributes :id, :reason, :description, :status, :reportable_type, :created_at

  attribute :reportable_id do |report|
    report.reportable_id
  end
end
