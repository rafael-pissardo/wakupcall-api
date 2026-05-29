# frozen_string_literal: true

module Alarms
  class Create
    def initialize(user:, params:)
      @user = user
      @params = params
    end

    def call
      alarm = @user.alarms.build(@params)
      alarm.save!
      alarm
    end
  end
end
