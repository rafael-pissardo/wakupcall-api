# frozen_string_literal: true

class ApplicationSerializer
  include Alba::Resource

  def self.inherited(subclass)
    super
    subclass.transform_keys :lower_camel
  end
end
