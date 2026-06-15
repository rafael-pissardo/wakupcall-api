# frozen_string_literal: true

require "rails_helper"

RSpec.describe DeliverPushNotificationJob do
  let(:user) { create(:user) }

  before do
    create(:user_device, user: user, push_token: "device-token")
  end

  it "does not call FCM when credentials are missing" do
    client = instance_double(Fcm::Client, configured?: false)
    allow(Fcm::Client).to receive(:new).and_return(client)
    allow(client).to receive(:send_to_tokens)

    described_class.perform_now(user_id: user.id, title: "Hi", body: "There")

    expect(client).not_to have_received(:send_to_tokens)
  end

  it "delegates to Fcm::Client when configured" do
    client = instance_double(Fcm::Client, configured?: true)
    allow(Fcm::Client).to receive(:new).and_return(client)

    expect(client).to receive(:send_to_tokens).with(
      tokens: [ "device-token" ],
      title: "Hi",
      body: "There",
      data: { type: "wake_delivery_request" }
    )

    described_class.perform_now(
      user_id: user.id,
      title: "Hi",
      body: "There",
      data: { type: "wake_delivery_request" }
    )
  end
end
