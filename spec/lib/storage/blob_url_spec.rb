# frozen_string_literal: true

require "rails_helper"

RSpec.describe Storage::BlobUrl do
  describe ".for" do
    it "returns nil when attachment is missing" do
      message = build(:wake_message)

      expect(described_class.for(message.audio)).to be_nil
    end

    it "returns a signed url when attachment is present" do
      message = create(:wake_message, :with_audio)

      url = described_class.for(message.audio)

      expect(url).to include("www.example.com")
      expect(url).to include("active_storage/blobs")
    end
  end
end
