# frozen_string_literal: true

class UserLookupSerializer < ApplicationSerializer
  attributes :id, :name, :avatar_url, :timezone

  attribute :avatar_url do |user|
    Storage::BlobUrl.for(user.avatar) || user.avatar_url
  end
end
