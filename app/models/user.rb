class User < ApplicationRecord
  GOOGLE_PROVIDER = "google_oauth2"

  validates :provider, presence: true, inclusion: { in: [ GOOGLE_PROVIDER ] }
  validates :uid, presence: true, uniqueness: { scope: :provider }
  validates :email, presence: true, uniqueness: true

  def self.from_google_auth!(auth)
    raise ArgumentError, "Google email must be verified" unless auth.dig("extra", "id_info", "email_verified")

    user = find_or_initialize_by(provider: GOOGLE_PROVIDER, uid: auth.fetch("uid"))
    user.email = auth.dig("info", "email")
    user.name = auth.dig("info", "name")
    user.avatar_url = auth.dig("info", "image")
    user.last_signed_in_at = Time.current
    user.save!
    user
  end
end
