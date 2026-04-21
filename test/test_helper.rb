ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
  end
end

module AuthenticationTestHelper
  def sign_in_as(user)
    Current.session = user.sessions.create!

    ActionDispatch::TestRequest.create.cookie_jar.tap do |cookie_jar|
      cookie_jar.signed[:session_id] = Current.session.id
      cookies["session_id"] = cookie_jar[:session_id]
    end
  end

  def sign_out
    Current.session&.destroy!
    cookies.delete("session_id")
  end

  def google_auth(uid: "google-999", email: "person@example.com", name: "Person", image: "https://example.com/person.png", email_verified: true)
    OmniAuth::AuthHash.new(
      provider: "google_oauth2",
      uid: uid,
      info: {
        email: email,
        name: name,
        image: image
      },
      extra: {
        id_info: {
          email_verified: email_verified
        }
      }
    )
  end

  def with_google_auth_enabled
    previous_value = ENV["GOOGLE_AUTH_ENABLED"]
    ENV["GOOGLE_AUTH_ENABLED"] = "true"
    yield
  ensure
    previous_value.nil? ? ENV.delete("GOOGLE_AUTH_ENABLED") : ENV["GOOGLE_AUTH_ENABLED"] = previous_value
  end
end

ActiveSupport::TestCase.include AuthenticationTestHelper

class ActionDispatch::IntegrationTest
  include AuthenticationTestHelper

  teardown do
    Current.reset
    OmniAuth.config.mock_auth[:google_oauth2] = nil
    OmniAuth.config.test_mode = false
  end
end
