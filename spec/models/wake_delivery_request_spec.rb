# frozen_string_literal: true

require "rails_helper"

RSpec.describe WakeDeliveryRequest, type: :model do
  it { is_expected.to validate_presence_of(:scheduled_at) }
  it {
    is_expected.to define_enum_for(:status)
      .backed_by_column_of_type(:string)
      .with_values(
        pending: "pending",
        accepted: "accepted",
        declined: "declined",
        expired: "expired",
        delivered: "delivered",
        cancelled: "cancelled"
      )
  }

  it "requires scheduled_at in the future on create" do
    request = build(:wake_delivery_request, scheduled_at: 1.hour.ago)
    expect(request).not_to be_valid
  end
end
