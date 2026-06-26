# frozen_string_literal: true

require "rails_helper"

RSpec.describe WakeDeliveryRequests::Accept do
  include ActiveJob::TestHelper

  it "notifies the sender when the recipient accepts" do
    sender = create(:user, name: "Alice", email: "wd-accept-sender@example.com", username: "wd_accept_sender")
    recipient = create(:user, name: "Bob", email: "wd-accept-recipient@example.com", username: "wd_accept_recip")
    wake_message = create(:wake_message, creator: sender)
    request = create(
      :wake_delivery_request,
      sender: sender,
      recipient: recipient,
      wake_message: wake_message,
      status: :pending,
    )

    expect {
      described_class.new(request: request, recipient: recipient).call
    }.to have_enqueued_job(DeliverPushNotificationJob).with(
      hash_including(
        user_id: sender.id,
        data: hash_including(type: "wake_delivery_accepted", request_id: request.id),
      ),
    )
  end
end
