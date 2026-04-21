class SessionsController < ApplicationController
  before_action :ensure_google_auth_enabled!, only: %i[create failure]

  def create
    user = User.from_google_auth!(request.env.fetch("omniauth.auth"))
    reset_session
    session[:user_id] = user.id
    redirect_to root_path, notice: "Signed in with Google."
  rescue ArgumentError, ActiveRecord::RecordInvalid => error
    redirect_to root_path, alert: error.message
  end

  def failure
    redirect_to root_path, alert: "Google sign-in failed. Please try again."
  end

  def destroy
    reset_session
    redirect_to root_path, notice: "Signed out."
  end

  private

  def ensure_google_auth_enabled!
    return if google_auth_enabled?

    redirect_to root_path, alert: "Google sign-in is disabled."
  end
end
