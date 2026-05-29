# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Wake delivery decline silent", type: :request do
  let(:sender) { create(:user) }
  let(:recipient) { create(:user) }
  let(:wake_message) { create(:wake_message, creator: sender) }

  it "declines without notifying sender" do
    request = create(
      :wake_delivery_request,
      sender: sender,
      recipient: recipient,
      wake_message: wake_message
    )

    expect do
      post "/api/v1/wake_delivery_requests/#{request.id}/decline", headers: auth_headers(recipient)
    end.not_to have_enqueued_job(DeliverPushNotificationJob)

    expect(response).to have_http_status(:no_content)
    expect(request.reload).to be_declined
  end
end
