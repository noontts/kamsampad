require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  test "signed out user does not see Google sign-in by default" do
    get root_path

    assert_response :success
    assert_select "button", text: "Continue with Google", count: 0
  end

  test "signed out user sees Google sign-in when enabled" do
    with_google_auth_enabled do
      get root_path
    end

    assert_response :success
    assert_select "button", "Continue with Google"
  end

  test "signed in user sees dashboard" do
    sign_in_as users(:google_user)

    get root_path

    assert_response :success
    assert_select "h1", /Welcome, Existing User/
    assert_select "button", "Sign out"
  end

  test "protected dashboard helper exists" do
    assert DashboardController.new.private_methods.include?(:authenticate_user!)
  end
end
