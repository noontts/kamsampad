require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  test "signed out user sees Google sign-in" do
    get root_path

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
