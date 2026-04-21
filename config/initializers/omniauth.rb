require Rails.root.join("lib/google_auth_gate").to_s

Rails.application.config.middleware.use OmniAuth::Builder do
  provider :google_oauth2,
    ENV.fetch("GOOGLE_CLIENT_ID", nil),
    ENV.fetch("GOOGLE_CLIENT_SECRET", nil),
    {
      scope: "email,profile",
      prompt: "select_account"
    }
end

Rails.application.config.middleware.insert_before OmniAuth::Builder, GoogleAuthGate

OmniAuth.config.allowed_request_methods = %i[post]
