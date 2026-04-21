class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :current_user, :google_auth_enabled?, :signed_in?

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def signed_in?
    current_user.present?
  end

  def google_auth_enabled?
    ENV["GOOGLE_AUTH_ENABLED"] == "true"
  end

  def authenticate_user!
    return if signed_in?

    redirect_to root_path, alert: "Please sign in with Google to continue."
  end
end
