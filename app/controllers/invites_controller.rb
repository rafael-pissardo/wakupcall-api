# frozen_string_literal: true

class InvitesController < ActionController::Base
  layout false

  def show
    @invitation = Invitation.includes(:sender).find_by(id: params[:id])
    @token = params[:token].to_s
    @sender = @invitation&.sender
    @app_url = Invitations::BuildLink.new(invitation_id: params[:id], token: @token).app_url

    if @invitation.blank? || @token.blank? || !@invitation.pending? || @invitation.expired?
      render :unavailable, status: :not_found
    end
  end
end
