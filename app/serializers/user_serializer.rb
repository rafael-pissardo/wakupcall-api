# frozen_string_literal: true

class UserSerializer < ApplicationSerializer
  attributes :id, :email, :name, :avatar_url, :locale, :timezone, :status, :created_at, :updated_at
end
