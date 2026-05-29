# frozen_string_literal: true

module Paginatable
  extend ActiveSupport::Concern

  private

  def paginate(scope)
    page = [ params.fetch(:page, 1).to_i, 1 ].max
    per_page = params.fetch(:per_page, 20).to_i.clamp(1, 50)
    offset = (page - 1) * per_page

    records = scope.limit(per_page).offset(offset)
    [ records, { page: page, per_page: per_page, total: scope.count } ]
  end
end
