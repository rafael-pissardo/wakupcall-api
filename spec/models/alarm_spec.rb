# frozen_string_literal: true

require "rails_helper"

RSpec.describe Alarm, type: :model do
  it { is_expected.to validate_presence_of(:title) }
  it { is_expected.to belong_to(:owner).class_name("User") }
end
