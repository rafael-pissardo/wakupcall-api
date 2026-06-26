# frozen_string_literal: true

require "rails_helper"

RSpec.describe WakeDeliveryRequests::ExpirePending do
  include ActiveJob::TestHelper

  it "expires pending requests past scheduled_at and notifies the sender" do
    sender = create(:user, name: "Alice", email: "exp-pend-sender@example.com", username: "exp_pend_sender")
    recipient = create(:user, name: "Bob", email: "exp-pend-recipient@example.com", username: "exp_pend_recip")
    wake_message = create(:wake_message, creator: sender)
    request = create(
      :wake_delivery_request,
      sender: sender,
      recipient: recipient,
      wake_message: wake_message,
      status: :pending
    )
    request.update_columns(scheduled_at: 1.hour.ago, updated_at: Time.current)

    expect {
      described_class.new.call
    }.to have_enqueued_job(DeliverPushNotificationJob).with(
      hash_including(
        user_id: sender.id,
        data: hash_including(type: "wake_delivery_expired", request_id: request.id)
      )
    )

    expect(request.reload).to be_expired
  end

  it "does not expire pending requests still in the future" do
    request = create(:wake_delivery_request, status: :pending, scheduled_at: 1.hour.from_now)

    expect {
      described_class.new.call
    }.not_to have_enqueued_job(DeliverPushNotificationJob)

    expect(request.reload).to be_pending
  end

  it "does not re-expire already accepted requests" do
    sender = create(:user, email: "expire-sender@example.com", username: "expire_sender")
    recipient = create(:user, email: "expire-recipient@example.com", username: "expire_recipient")
    wake_message = create(:wake_message, creator: sender)
    request = create(
      :wake_delivery_request,
      sender: sender,
      recipient: recipient,
      wake_message: wake_message,
      status: :pending
    )
    request.update_columns(
      status: WakeDeliveryRequest.statuses[:accepted],
      scheduled_at: 1.hour.ago,
      updated_at: Time.current
    )

    expect {
      described_class.new.call
    }.not_to have_enqueued_job(DeliverPushNotificationJob)

    expect(request.reload).to be_accepted
  end
end
