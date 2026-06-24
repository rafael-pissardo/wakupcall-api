# frozen_string_literal: true

require "rails_helper"

RSpec.describe Users::LookupByEmail do
  let(:viewer) { create(:user, email: "viewer@example.com") }
  let!(:recipient) { create(:user, email: "friend@example.com", timezone: "Europe/Lisbon") }

  it "finds a user by email case-insensitively" do
    user = described_class.new(viewer: viewer, email: " friend@example.com ").call

    expect(user).to eq(recipient)
  end

  it "raises when the user does not exist" do
    expect do
      described_class.new(viewer: viewer, email: "missing@example.com").call
    end.to raise_error(Users::LookupByEmail::NotFound, "Recipient not found")
  end

  it "raises when the user is deleted" do
    recipient.soft_delete!

    expect do
      described_class.new(viewer: viewer, email: recipient.email).call
    end.to raise_error(Users::LookupByEmail::NotFound)
  end

  it "raises when users are blocked" do
    create(:blocked_user, blocker: viewer, blocked: recipient)

    expect do
      described_class.new(viewer: viewer, email: recipient.email).call
    end.to raise_error(Users::LookupByEmail::NotFound)
  end

  it "raises when the recipient blocked the viewer" do
    create(:blocked_user, blocker: recipient, blocked: viewer)

    expect do
      described_class.new(viewer: viewer, email: recipient.email).call
    end.to raise_error(Users::LookupByEmail::NotFound)
  end
end
