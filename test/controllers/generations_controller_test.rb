require "test_helper"

class GenerationsControllerTest < ActionDispatch::IntegrationTest
  test "signed in user can generate draft options" do
    sign_in_as users(:email_user)

    post generations_path, params: {
      generation: {
        topic: "เหนื่อยจากงาน",
        tone: "healing",
        writing_type: "caption",
        rhyme_style: "end_rhyme",
        result_count: "3",
        knowledge_document_ids: [ knowledge_documents(:brand_voice).id ]
      }
    }

    assert_response :success
    assert_select ".quote-card", 3
    assert_select ".quote-meta span", "ฮีลใจ"
    assert_select ".retrieved-context strong", "น้ำเสียงแบรนด์"
    assert_select ".copy-quote-button", "คัดลอก"
    assert_select ".share-quote-button", "แชร์"
  end

  test "signed out user is redirected from generation" do
    post generations_path, params: {
      generation: {
        topic: "วันจันทร์",
        tone: "funny",
        result_count: "3"
      }
    }

    assert_redirected_to new_session_path
  end
end
