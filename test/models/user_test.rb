require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "normalizes email address" do
    user = User.new(email_address: " PERSON@EXAMPLE.COM ")

    assert_equal "person@example.com", user.email_address
  end

  test "requires email address" do
    user = User.new(password: "password123")

    assert_not user.valid?
    assert_includes user.errors[:email_address], "can't be blank"
  end

  test "requires password for email account" do
    user = User.new(email_address: "new@example.com")

    assert_not user.valid?
    assert_includes user.errors[:password], "can't be blank"
  end

  test "allows Google account without password" do
    user = User.new(email_address: "google@example.com", provider: User::GOOGLE_PROVIDER, uid: "google-456")

    assert user.valid?
  end

  test "requires Google provider when uid is present" do
    user = User.new(email_address: "google@example.com", uid: "google-456")

    assert_not user.valid?
    assert_includes user.errors[:provider], "can't be blank"
  end

  test "requires Google uid when provider is present" do
    user = User.new(email_address: "google@example.com", provider: User::GOOGLE_PROVIDER)

    assert_not user.valid?
    assert_includes user.errors[:uid], "can't be blank"
  end

  test "enforces email uniqueness" do
    user = User.new(email_address: users(:email_user).email_address, password: "password123")

    assert_not user.valid?
    assert_includes user.errors[:email_address], "has already been taken"
  end

  test "creates Google user from verified Google auth" do
    auth = google_auth(uid: "new-123", email: "new@example.com", name: "New User")

    user = User.from_google_auth!(auth)

    assert_equal User::GOOGLE_PROVIDER, user.provider
    assert_equal "new-123", user.uid
    assert_equal "new@example.com", user.email_address
    assert_equal "New User", user.name
    assert user.last_signed_in_at.present?
  end

  test "links Google auth to existing email user" do
    user = users(:email_user)
    auth = google_auth(uid: "linked-123", email: user.email_address, name: "Linked User")

    assert_no_difference "User.count" do
      User.from_google_auth!(auth)
    end

    user.reload
    assert_equal User::GOOGLE_PROVIDER, user.provider
    assert_equal "linked-123", user.uid
    assert_equal "Linked User", user.name
  end

  test "rejects unverified Google auth" do
    auth = google_auth(email_verified: false)

    assert_raises(ArgumentError) { User.from_google_auth!(auth) }
  end
end
