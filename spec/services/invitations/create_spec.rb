# frozen_string_literal: true

require "rails_helper"

RSpec.describe Invitations::Create do
  include ActiveJob::TestHelper

  let(:sender) { create(:user, name: "Alice", email: "alice-invite-create@example.com", username: "alice_inv_create") }

  it "notifies a registered recipient when an invitation is created" do
    recipient = create(:user, email: "friend-invite-create@example.com", username: "friend_inv_create")

    expect {
      described_class.new(
        sender: sender,
        params: { recipient_email: recipient.email, message: "Join me" }
      ).call
    }.to have_enqueued_job(DeliverPushNotificationJob).with(
      hash_including(
        user_id: recipient.id,
        data: hash_including(type: "invitation_received")
      )
    )
  end

  it "does not notify when the recipient email is not registered" do
    expect {
      described_class.new(
        sender: sender,
        params: { recipient_email: "unknown@example.com", message: "Join me" }
      ).call
    }.not_to have_enqueued_job(DeliverPushNotificationJob)
  end
end
