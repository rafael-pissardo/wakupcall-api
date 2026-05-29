# frozen_string_literal: true

module Api
  module ErrorRenderer
    module_function

    def render(controller, status:, code:, message:, field: nil)
      error = { code: code, message: message }
      error[:field] = field if field.present?
      controller.render json: { errors: [ error ] }, status: status
    end

    def render_validation_errors(controller, record)
      errors = record.errors.map do |error|
        {
          code: "validation_error",
          message: error.full_message,
          field: error.attribute.to_s
        }
      end
      controller.render json: { errors: errors }, status: :unprocessable_entity
    end
  end
end
