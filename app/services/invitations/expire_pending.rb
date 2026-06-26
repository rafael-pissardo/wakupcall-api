# frozen_string_literal: true

module Invitations
  class ExpirePending
    def call
      Invitation.pending.where("expires_at <= ?", Time.current).find_each do |invitation|
        invitation.with_lock do
          next unless invitation.pending?

          invitation.update!(status: :expired)
        end
      end
    end
  end
end
