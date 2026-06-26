# frozen_string_literal: true

require "rails_helper"

RSpec.describe DeliverInvitationEmailJob do
  let(:sender) { create(:user, email: "sender-job@example.com", username: "sender_job") }
  let(:invitation) { create(:invitation, sender: sender, recipient_email: "friend@example.com") }

  it "does not deliver when SMTP is not configured" do
    allow(MailDelivery).to receive(:configured?).and_return(false)

    expect {
      described_class.perform_now(
        invitation_id: invitation.id,
        token: "secret",
        to: invitation.recipient_email
      )
    }.not_to change { ActionMailer::Base.deliveries.count }
  end

  it "delivers the invite email when SMTP is configured" do
    allow(MailDelivery).to receive(:configured?).and_return(true)

    expect {
      described_class.perform_now(
        invitation_id: invitation.id,
        token: "secret",
        to: invitation.recipient_email
      )
    }.to change { ActionMailer::Base.deliveries.count }.by(1)
  end
end
