# frozen_string_literal: true

module Api
  module V1
    class HealthController < ApplicationController
      def show
        render json: { status: "ok", service: "WakupCall API" }
      end
    end
  end
end
