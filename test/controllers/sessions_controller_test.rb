require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    OmniAuth.config.test_mode = true
  end

  test "new renders email sign in" do
    get new_session_path

    assert_response :success
    assert_select "input[name=email_address]"
  end

  test "email sign in with valid credentials" do
    post session_path, params: { email_address: users(:email_user).email_address, password: "password123" }

    assert_redirected_to root_path
    assert cookies[:session_id]
  end

  test "email sign in with invalid credentials" do
    post session_path, params: { email_address: users(:email_user).email_address, password: "wrong" }

    assert_redirected_to new_session_path
    assert_nil cookies[:session_id]
  end

  test "successful Google auth creates a user and signs in" do
    OmniAuth.config.mock_auth[:google_oauth2] = google_auth(uid: "new-123", email: "new@example.com", name: "New User")

    with_google_auth_enabled do
      assert_difference "User.count", 1 do
        post "/auth/google_oauth2"
        follow_redirect!
        follow_redirect!
      end
    end

    assert_response :success
    assert_select "h1", "คำสัมผัส"
    assert_select ".account-cluster strong", "New User"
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

    with_google_auth_enabled do
      assert_no_difference "User.count" do
        post "/auth/google_oauth2"
        follow_redirect!
        follow_redirect!
      end
    end

    user.reload
    assert_equal "updated@example.com", user.email_address
    assert_equal "Updated User", user.name
    assert_equal "https://example.com/updated.png", user.avatar_url
    assert_operator user.last_signed_in_at, :>, old_sign_in_at
    assert_select ".account-cluster strong", "Updated User"
  end

  test "Google auth links existing email account" do
    user = users(:email_user)
    OmniAuth.config.mock_auth[:google_oauth2] = google_auth(uid: "linked-123", email: user.email_address, name: "Linked User")

    with_google_auth_enabled do
      assert_no_difference "User.count" do
        post "/auth/google_oauth2"
        follow_redirect!
        follow_redirect!
      end
    end

    user.reload
    assert_equal User::GOOGLE_PROVIDER, user.provider
    assert_equal "linked-123", user.uid
    assert_select ".account-cluster strong", "Linked User"
  end

  test "unverified Google email is rejected" do
    OmniAuth.config.mock_auth[:google_oauth2] = google_auth(email_verified: false)

    with_google_auth_enabled do
      assert_no_difference "User.count" do
        post "/auth/google_oauth2"
        follow_redirect!
      end
    end

    assert_redirected_to root_path
  end

  test "Google auth is disabled by default" do
    OmniAuth.config.mock_auth[:google_oauth2] = google_auth(uid: "disabled-123", email: "disabled@example.com")

    assert_no_difference "User.count" do
      post "/auth/google_oauth2"
    end

    assert_redirected_to "#{root_path}?google_auth_disabled=1"
    follow_redirect!
    assert_select ".flash-alert", "Google sign-in is disabled."
  end

  test "disabled Google callback redirects without creating a user" do
    assert_no_difference "User.count" do
      get "/auth/google_oauth2/callback"
    end

    assert_redirected_to "#{root_path}?google_auth_disabled=1"
    follow_redirect!
    assert_select ".flash-alert", "Google sign-in is disabled."
  end

  test "logout clears the database session" do
    sign_in_as users(:email_user)

    delete session_path

    assert_redirected_to new_session_path
    assert_empty cookies[:session_id]
  end
end
