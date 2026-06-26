# frozen_string_literal: true

require "rails_helper"

RSpec.describe Invitations::Accept do
  include ActiveJob::TestHelper

  let(:sender) { create(:user, name: "Alice", email: "alice-invite-accept@example.com", username: "alice_inv_accept") }
  let(:recipient) { create(:user, name: "Bob", email: "bob-invite-accept@example.com", username: "bob_inv_accept") }
  let(:token) { SecureRandom.urlsafe_base64(32) }
  let(:invitation) do
    create(
      :invitation,
      sender: sender,
      recipient_email: recipient.email,
      token_digest: TokenDigester.digest(token)
    )
  end

  it "notifies the sender when the recipient accepts" do
    expect {
      described_class.new(user: recipient, invitation: invitation, token: token).call
    }.to have_enqueued_job(DeliverPushNotificationJob).with(
      hash_including(
        user_id: sender.id,
        data: hash_including(type: "invitation_accepted", invitation_id: invitation.id)
      )
    )
  end
end
