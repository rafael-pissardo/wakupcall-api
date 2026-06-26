# frozen_string_literal: true

require "rails_helper"

RSpec.describe InvitationMailer do
  let(:sender) { create(:user, name: "Alice", email: "alice@example.com", username: "alice_mailer") }
  let(:invitation) do
    create(:invitation, sender: sender, recipient_email: "friend@example.com", message: "Join me!")
  end
  let(:token) { "invite-token" }

  around do |example|
    ENV["INVITE_LINK_BASE_URL"] = "https://api.wakupcall.app"
    example.run
  ensure
    ENV.delete("INVITE_LINK_BASE_URL")
  end

  it "renders the invite email" do
    mail = described_class.invite(invitation: invitation, token: token, to: invitation.recipient_email)

    expect(mail.to).to eq([ "friend@example.com" ])
    expect(mail.subject).to include("Alice")
    expect(mail.text_part.body.decoded).to include("Join me!")
    expect(mail.text_part.body.decoded).to include("https://api.wakupcall.app/invite/#{invitation.id}?token=invite-token")
    expect(mail.text_part.body.decoded).to include("wakupcall://invite/#{invitation.id}?token=invite-token")
  end
end
