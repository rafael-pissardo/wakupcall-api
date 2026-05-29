# frozen_string_literal: true

require "rails_helper"

RSpec.describe Sync::BuildPayload do
  it "builds a sync payload for the user" do
    user = create(:user)
    create(:alarm, owner: user)

    payload = described_class.new(user: user).call

    expect(payload[:alarms].size).to eq(1)
    expect(payload[:synced_at]).to be_present
  end
end
