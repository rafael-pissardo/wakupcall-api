# frozen_string_literal: true

require "rails_helper"

RSpec.describe Auth::SessionUserEligibility do
  describe ".eligible?" do
    it "returns true for active users" do
      user = build(:user, status: :active)

      expect(described_class.eligible?(user)).to be(true)
    end

    it "returns false for suspended users" do
      user = build(:user, status: :suspended)

      expect(described_class.eligible?(user)).to be(false)
    end

    it "returns false for deleted users" do
      user = build(:user, status: :deleted)

      expect(described_class.eligible?(user)).to be(false)
    end

    it "returns false for nil" do
      expect(described_class.eligible?(nil)).to be(false)
    end
  end

  describe ".ensure!" do
    it "raises for ineligible users" do
      user = build(:user, status: :suspended)

      expect { described_class.ensure!(user) }
        .to raise_error(Auth::SessionUserEligibility::IneligibleUser)
    end
  end
end
