require "test_helper"

class PasswordsControllerTest < ActionDispatch::IntegrationTest
  test "new renders reset form" do
    get new_password_path

    assert_response :success
    assert_select "input[name=email_address]"
  end

  test "create sends reset email for known user" do
    assert_enqueued_email_with PasswordsMailer, :reset, args: [ users(:email_user) ] do
      post passwords_path, params: { email_address: users(:email_user).email_address }
    end

    assert_redirected_to new_session_path
  end

  test "create for unknown user redirects without email" do
    assert_enqueued_emails 0 do
      post passwords_path, params: { email_address: "missing@example.com" }
    end

    assert_redirected_to new_session_path
  end

  test "edit renders valid token" do
    get edit_password_path(users(:email_user).password_reset_token)

    assert_response :success
  end

  test "update resets password" do
    user = users(:email_user)

    assert_changes -> { user.reload.password_digest } do
      put password_path(user.password_reset_token), params: { password: "newpassword123", password_confirmation: "newpassword123" }
    end

    assert_redirected_to new_session_path
  end
end
