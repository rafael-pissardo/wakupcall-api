# frozen_string_literal: true

module Authorizable
  extend ActiveSupport::Concern

  included do
    include Pundit::Authorization

    rescue_from Pundit::NotAuthorizedError, with: :render_not_found
  end

  private

  def render_not_found
    head :not_found
  end

  def authorize_record!(record, query = nil)
    authorize(record, query)
  end
end
