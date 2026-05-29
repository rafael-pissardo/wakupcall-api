# frozen_string_literal: true

class AppEventSerializer < ApplicationSerializer
  attributes :id, :event_type, :metadata, :occurred_at, :created_at
end
