require "test_helper"

module Kamsampad
  class KnowledgeRetrieverTest < ActiveSupport::TestCase
    test "returns selected documents first" do
      result = KnowledgeRetriever.new(
        user: users(:email_user),
        topic: "หัวข้ออื่น",
        selected_ids: [ knowledge_documents(:brand_voice).id ]
      ).call

      assert_equal [ knowledge_documents(:brand_voice) ], result.to_a
    end

    test "retrieves matching documents from topic" do
      result = KnowledgeRetriever.new(
        user: users(:email_user),
        topic: "อยากได้แคปชั่นให้กำลังใจวันจันทร์",
        selected_ids: []
      ).call

      assert_includes result, knowledge_documents(:campaign_story)
    end
  end
end
