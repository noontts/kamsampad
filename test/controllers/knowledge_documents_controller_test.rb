require "test_helper"

class KnowledgeDocumentsControllerTest < ActionDispatch::IntegrationTest
  test "signed in user can create knowledge document" do
    sign_in_as users(:email_user)

    assert_difference -> { users(:email_user).knowledge_documents.count }, 1 do
      post knowledge_documents_path, params: {
        knowledge_document: {
          title: "คำเฉพาะของร้าน",
          content: "เรียกลูกค้าว่าเพื่อนคำสัมผัส และใช้คำว่าใจเบาในทุกแคมเปญ"
        }
      }
    end

    assert_redirected_to root_path
  end

  test "signed in user can delete own knowledge document" do
    sign_in_as users(:email_user)

    assert_difference -> { users(:email_user).knowledge_documents.count }, -1 do
      delete knowledge_document_path(knowledge_documents(:brand_voice))
    end

    assert_redirected_to root_path
  end

  test "signed out user is redirected from creating knowledge document" do
    post knowledge_documents_path, params: {
      knowledge_document: {
        title: "ข้อมูล",
        content: "เนื้อหา"
      }
    }

    assert_redirected_to new_session_path
  end
end
