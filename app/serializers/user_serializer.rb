# frozen_string_literal: true

class UserSerializer < ApplicationSerializer
  attributes :id, :email, :name, :locale, :timezone, :status, :created_at, :updated_at

  attribute :avatar_url do |user|
    Storage::BlobUrl.for(user.avatar) || user.avatar_url
  end
end
