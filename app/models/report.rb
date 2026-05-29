# frozen_string_literal: true

class Report < ApplicationRecord
  enum :status, { open: 0, reviewed: 1, closed: 2 }

  belongs_to :reporter, class_name: "User", inverse_of: :reports
  belongs_to :reportable, polymorphic: true

  validates :reason, presence: true
end
