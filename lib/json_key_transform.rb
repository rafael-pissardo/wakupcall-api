# frozen_string_literal: true

module JsonKeyTransform
  module_function

  def camelize_keys(value)
    case value
    when Hash
      value.deep_transform_keys { |key| key.to_s.camelize(:lower) }
    when Array
      value.map { |item| camelize_keys(item) }
    else
      value
    end
  end
end
