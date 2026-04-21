require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    OmniAuth.config.test_mode = true
  end

  teardown do
    OmniAuth.config.mock_auth[:google_oauth2] = nil
    OmniAuth.config.test_mode = false
  end

  test "successful Google auth creates a user and signs in" do
    OmniAuth.config.mock_auth[:google_oauth2] = google_auth(uid: "new-123", email: "new@example.com", name: "New User")

    assert_difference "User.count", 1 do
      post "/auth/google_oauth2"
      follow_redirect!
      follow_redirect!
    end

    assert_response :success
    assert_select "h1", /Welcome, New User/
  end

  test "repeat Google auth reuses user and updates profile" do
    user = users(:google_user)
    old_sign_in_at = user.last_signed_in_at

    OmniAuth.config.mock_auth[:google_oauth2] = google_auth(
      uid: user.uid,
      email: "updated@example.com",
      name: "Updated User",
      image: "https://example.com/updated.png"
    )

    assert_no_difference "User.count" do
      post "/auth/google_oauth2"
      follow_redirect!
      follow_redirect!
    end

    user.reload
    assert_equal "updated@example.com", user.email
    assert_equal "Updated User", user.name
    assert_equal "https://example.com/updated.png", user.avatar_url
    assert_operator user.last_signed_in_at, :>, old_sign_in_at
    assert_select "h1", /Welcome, Updated User/
  end

  test "unverified Google email is rejected" do
    OmniAuth.config.mock_auth[:google_oauth2] = google_auth(email_verified: false)

    assert_no_difference "User.count" do
      post "/auth/google_oauth2"
      follow_redirect!
    end

    assert_redirected_to root_path
  end

  test "logout clears the session" do
    sign_in_as users(:google_user)

    delete logout_path
    follow_redirect!

    assert_response :success
    assert_select "button", "Continue with Google"
  end

  private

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
end
