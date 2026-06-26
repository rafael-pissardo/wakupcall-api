# frozen_string_literal: true

class ExpirePendingInvitationsJob < ApplicationJob
  queue_as :default

  def perform
    Invitations::ExpirePending.new.call
  end
end
