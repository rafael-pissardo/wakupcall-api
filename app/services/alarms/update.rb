# frozen_string_literal: true

module Alarms
  class Update
    def initialize(alarm:, params:)
      @alarm = alarm
      @params = params
    end

    def call
      @alarm.update!(@params)
      @alarm
    end
  end
end
