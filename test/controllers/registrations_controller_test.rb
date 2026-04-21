require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "new renders signup form" do
    get new_registration_path

    assert_response :success
    assert_select "input[name='user[email_address]']"
  end

  test "create signs in new user" do
    assert_difference "User.count", 1 do
      post registration_path, params: {
        user: {
          email_address: "NewPerson@example.com",
          password: "password123",
          password_confirmation: "password123"
        }
      }
    end

    assert_redirected_to root_path
    assert cookies[:session_id]
    assert_equal "newperson@example.com", User.last.email_address
  end

  test "create renders errors for invalid signup" do
    assert_no_difference "User.count" do
      post registration_path, params: {
        user: {
          email_address: "invalid@example.com",
          password: "short",
          password_confirmation: "short"
        }
      }
    end

    assert_response :unprocessable_content
    assert_select ".flash-alert"
  end
end
