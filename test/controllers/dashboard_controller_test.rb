require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  test "signed out user does not see Google sign-in by default" do
    get root_path

    assert_response :success
    assert_select "a", "Sign in with email"
    assert_select "a", "Create account"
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
    sign_in_as users(:email_user)

    get root_path

    assert_response :success
    assert_select "h1", "คำสัมผัส"
    assert_select ".sidebar-nav a[aria-current=page]", "สร้างคำสัมผัส"
    assert_select ".sidebar-nav a", "ประวัติ"
    assert_select ".account-cluster strong", "Email User"
    assert_select "textarea[name='generation[topic]']"
    assert_select "h2", "เก็บข้อมูลแบรนด์ เรื่องเล่า หรือคำที่อยากให้ AI จำ"
    assert_select ".knowledge-card strong", "น้ำเสียงแบรนด์"
    assert_select "button", "ออกจากระบบ"
  end

  test "dashboard allows signed out access" do
    assert DashboardController._process_action_callbacks.none? { |callback| callback.filter == :require_authentication }
  end
end
