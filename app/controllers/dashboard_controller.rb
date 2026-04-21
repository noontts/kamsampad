class DashboardController < ApplicationController
  allow_unauthenticated_access

  def show
    @generation_request = {}
    @draft_results = []
    @retrieved_knowledge_documents = []
    @knowledge_documents = signed_in? ? current_user.knowledge_documents.order(updated_at: :desc) : []
  end
end
