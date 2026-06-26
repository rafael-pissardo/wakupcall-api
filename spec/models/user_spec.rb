# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, type: :model do
  subject { build(:user) }

  it { is_expected.to validate_presence_of(:email) }
  it { is_expected.to validate_uniqueness_of(:email).case_insensitive }
  it { is_expected.to validate_uniqueness_of(:username).case_insensitive.allow_nil }
  it { is_expected.to allow_value("maria_123").for(:username) }
  it { is_expected.not_to allow_value("ab").for(:username) }
  it { is_expected.not_to allow_value("bad-handle").for(:username) }
  it { is_expected.to define_enum_for(:status).with_values(active: 0, suspended: 1, deleted: 2) }

  it "soft deletes and revokes sessions" do
    user = create(:user)
    create(:session, user: user)

    user.soft_delete!

    expect(user.reload).to be_deleted
    expect(user.sessions.where(revoked_at: nil)).to be_empty
  end
end
