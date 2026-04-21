class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[new create google_callback failure]
  before_action :ensure_google_auth_enabled!, only: %i[google_callback failure]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_session_path, alert: "Try again later." }

  def new
  end

  def create
    if user = User.authenticate_by(params.permit(:email_address, :password))
      start_new_session_for user
      redirect_to after_authentication_url
    else
      redirect_to new_session_path, alert: "Try another email address or password."
    end
  end

  def google_callback
    user = User.from_google_auth!(request.env.fetch("omniauth.auth"))
    start_new_session_for user
    redirect_to root_path, notice: "Signed in with Google."
  rescue ArgumentError, ActiveRecord::RecordInvalid => error
    redirect_to root_path, alert: error.message
  end

  def failure
    redirect_to root_path, alert: "Google sign-in failed. Please try again."
  end

  def destroy
    terminate_session
    redirect_to new_session_path, notice: "Signed out.", status: :see_other
  end

  private

  def ensure_google_auth_enabled!
    return if google_auth_enabled?

    redirect_to root_path, alert: "Google sign-in is disabled."
  end
end
