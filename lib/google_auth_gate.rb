class GoogleAuthGate
  DISABLED_ALERT = "Google sign-in is disabled."

  def initialize(app)
    @app = app
  end

  def call(env)
    request = ActionDispatch::Request.new(env)

    if google_auth_disabled? && google_auth_path?(request.path)
      return [ 302, { "location" => "/?google_auth_disabled=1", "content-type" => "text/html; charset=utf-8" }, [] ]
    end

    @app.call(env)
  end

  private

  def google_auth_disabled?
    ENV["GOOGLE_AUTH_ENABLED"] != "true"
  end

  def google_auth_path?(path)
    path == "/auth/google_oauth2" || path.start_with?("/auth/google_oauth2/")
  end
end
