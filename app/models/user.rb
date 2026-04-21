class User < ApplicationRecord
  GOOGLE_PROVIDER = "google_oauth2"

  has_secure_password validations: false
  has_many :sessions, dependent: :destroy
  has_many :knowledge_documents, dependent: :destroy

  normalizes :email_address, with: ->(email) { email.strip.downcase }

  validates :email_address, presence: true, uniqueness: true
  validates :password, length: { minimum: 8 }, allow_nil: true
  validates :password, presence: true, if: :password_required?
  validates :provider, inclusion: { in: [ GOOGLE_PROVIDER ] }, allow_nil: true
  validates :uid, uniqueness: { scope: :provider }, allow_nil: true
  validates :uid, presence: true, if: :provider?
  validates :provider, presence: true, if: :uid?

  def self.from_google_auth!(auth)
    raise ArgumentError, "Google email must be verified" unless auth.dig("extra", "id_info", "email_verified")

    email_address = auth.dig("info", "email")
    user = find_by(provider: GOOGLE_PROVIDER, uid: auth.fetch("uid")) || find_or_initialize_by(email_address: email_address)
    user.provider = GOOGLE_PROVIDER
    user.uid = auth.fetch("uid")
    user.email_address = email_address
    user.name = auth.dig("info", "name")
    user.avatar_url = auth.dig("info", "image")
    user.last_signed_in_at = Time.current
    user.save!
    user
  end

  def email
    email_address
  end

  private

  def password_required?
    password_digest.blank? && provider.blank?
  end
end
