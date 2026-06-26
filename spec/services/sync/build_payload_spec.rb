# frozen_string_literal: true

require "rails_helper"

RSpec.describe Sync::BuildPayload do
  it "builds a sync payload for the user" do
    user = create(:user)
    create(:alarm, owner: user)

    payload = described_class.new(user: user).call

    expect(payload[:alarms].size).to eq(1)
    expect(payload[:synced_at]).to be_present
    expect(payload[:invitations]).to eq([])
  end

  it "includes invitations visible to the user" do
    sender = create(:user, email: "sender@example.com")
    recipient = create(:user, email: "friend@example.com")
    invitation = create(:invitation, sender: sender, recipient_email: recipient.email)

    payload = described_class.new(user: recipient).call

    expect(payload[:invitations].map { |row| row["id"] }).to include(invitation.id)
  end
end
