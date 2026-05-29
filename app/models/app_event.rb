# frozen_string_literal: true

class AppEvent < ApplicationRecord
  belongs_to :user

  validates :event_type, presence: true
  validates :occurred_at, presence: true
end
