# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Wake delivery sealed sync", type: :request do
  let(:sender) { create(:user, name: "Husband") }
  let(:recipient) { create(:user, name: "Wife") }
  let(:wake_message) { create(:wake_message, :with_audio, creator: sender) }

  it "does not expose audio_url before reveal_audio_at in sync" do
    scheduled_at = 2.days.from_now.change(hour: 7)
    request = create(
      :wake_delivery_request,
      sender: sender,
      recipient: recipient,
      wake_message: wake_message,
      scheduled_at: scheduled_at,
      reveal_audio_at: scheduled_at,
      status: :accepted
    )

    alarm = create(:alarm, owner: recipient, title: "Surprise")
    AlarmMessage.create!(
      alarm: alarm,
      wake_message: wake_message,
      sealed: true,
      reveal_audio_at: scheduled_at
    )
    request.update!(recipient_alarm: alarm)

    get "/api/v1/sync", headers: auth_headers(recipient)

    expect(response).to have_http_status(:ok)
    wake_messages = json_response["wakeMessages"]
    sealed_message = wake_messages.find { |m| m["id"] == wake_message.id }
    expect(sealed_message["audioUrl"]).to be_nil
    expect(sealed_message["previewAllowed"]).to be(false)

    delivery = json_response["wakeDeliveryRequests"].find { |r| r["id"] == request.id }
    expect(delivery["senderName"]).to eq("Husband")
    expect(delivery["audioUrl"]).to be_nil
  end
end
