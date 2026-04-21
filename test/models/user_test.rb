require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "requires provider uid and email" do
    user = User.new

    assert_not user.valid?
    assert_includes user.errors[:provider], "can't be blank"
    assert_includes user.errors[:uid], "can't be blank"
    assert_includes user.errors[:email], "can't be blank"
  end

  test "requires Google provider" do
    user = users(:google_user).dup
    user.provider = "github"
    user.uid = "github-123"
    user.email = "github@example.com"

    assert_not user.valid?
    assert_includes user.errors[:provider], "is not included in the list"
  end

  test "enforces provider and uid uniqueness" do
    user = users(:google_user).dup
    user.email = "other@example.com"

    assert_not user.valid?
    assert_includes user.errors[:uid], "has already been taken"
  end

  test "enforces email uniqueness" do
    user = users(:google_user).dup
    user.uid = "google-456"

    assert_not user.valid?
    assert_includes user.errors[:email], "has already been taken"
  end

  test "creates user from verified Google auth" do
    auth = google_auth(uid: "new-123", email: "new@example.com", name: "New User")

    user = User.from_google_auth!(auth)

    assert_equal User::GOOGLE_PROVIDER, user.provider
    assert_equal "new-123", user.uid
    assert_equal "new@example.com", user.email
    assert_equal "New User", user.name
    assert user.last_signed_in_at.present?
  end

  test "rejects unverified Google auth" do
    auth = google_auth(email_verified: false)

    assert_raises(ArgumentError) { User.from_google_auth!(auth) }
  end

  private

  def google_auth(uid: "google-999", email: "person@example.com", name: "Person", image: "https://example.com/person.png", email_verified: true)
    {
      "uid" => uid,
      "info" => {
        "email" => email,
        "name" => name,
        "image" => image
      },
      "extra" => {
        "id_info" => {
          "email_verified" => email_verified
        }
      }
    }
  end
end
