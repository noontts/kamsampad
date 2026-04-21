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
    with_google_auth_enabled do
      OmniAuth.config.test_mode = true
      OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new(
        provider: user.provider,
        uid: user.uid,
        info: {
          email: user.email,
          name: user.name,
          image: user.avatar_url
        },
        extra: {
          id_info: {
            email_verified: true
          }
        }
      )

      post "/auth/google_oauth2"
      follow_redirect!
      follow_redirect!
    end
  end

  def with_google_auth_enabled
    previous_value = ENV["GOOGLE_AUTH_ENABLED"]
    ENV["GOOGLE_AUTH_ENABLED"] = "true"
    yield
  ensure
    previous_value.nil? ? ENV.delete("GOOGLE_AUTH_ENABLED") : ENV["GOOGLE_AUTH_ENABLED"] = previous_value
  end
end

class ActionDispatch::IntegrationTest
  include AuthenticationTestHelper

  teardown do
    OmniAuth.config.mock_auth[:google_oauth2] = nil
    OmniAuth.config.test_mode = false
  end
end
