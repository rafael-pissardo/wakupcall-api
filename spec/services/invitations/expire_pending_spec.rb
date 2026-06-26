# frozen_string_literal: true

require "rails_helper"

RSpec.describe Invitations::ExpirePending do
  let(:sender) { create(:user, email: "inv-exp-sender@example.com", username: "inv_exp_sender") }

  it "marks overdue pending invitations as expired" do
    invitation = create(:invitation, sender: sender, status: :pending, expires_at: 1.day.ago)

    described_class.new.call

    expect(invitation.reload).to be_expired
  end

  it "leaves active pending invitations unchanged" do
    invitation = create(:invitation, sender: sender, status: :pending, expires_at: 1.day.from_now)

    described_class.new.call

    expect(invitation.reload).to be_pending
  end
end
