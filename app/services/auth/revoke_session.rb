# frozen_string_literal: true

module Auth
  class RevokeSession
    def initialize(user:, session_id: nil, all: false)
      @user = user
      @session_id = session_id
      @all = all
    end

    def call
      scope = @user.sessions.active
      if @all
        scope.find_each(&:revoke!)
      elsif @session_id
        session = scope.find_by(id: @session_id)
        raise ActiveRecord::RecordNotFound unless session

        session.revoke!
      end
    end
  end
end
