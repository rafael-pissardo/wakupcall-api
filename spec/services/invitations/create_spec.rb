# frozen_string_literal: true

require "rails_helper"

RSpec.describe Invitations::Create do
  include ActiveJob::TestHelper

  let(:sender) { create(:user, name: "Alice", email: "alice-invite-create@example.com", username: "alice_inv_create") }

  it "notifies a registered recipient and enqueues email delivery" do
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
    ).and have_enqueued_job(DeliverInvitationEmailJob).with(
      hash_including(to: recipient.email)
    )
  end

  it "enqueues invitation email without push when the recipient is not registered" do
    expect {
      described_class.new(
        sender: sender,
        params: { recipient_email: "unknown@example.com", message: "Join me" }
      ).call
    }.to have_enqueued_job(DeliverInvitationEmailJob).with(
      hash_including(to: "unknown@example.com")
    )

    expect(DeliverPushNotificationJob).not_to have_been_enqueued
  end
end
