class GenerationsController < ApplicationController
  def create
    @generation_request = generation_params
    @retrieved_knowledge_documents = retrieve_knowledge_documents
    @knowledge_documents = current_user.knowledge_documents.order(updated_at: :desc)
    @draft_results = Kamsampad::DraftGenerator.new(@generation_request, knowledge_documents: @retrieved_knowledge_documents).call

    render "dashboard/show", status: :ok
  rescue ActionController::ParameterMissing
    redirect_to root_path, alert: "กรุณาใส่หัวข้อก่อนสร้างคำสัมผัส"
  end

  private

  def generation_params
    params.require(:generation).permit(:topic, :tone, :writing_type, :rhyme_style, :result_count, knowledge_document_ids: [])
  end

  def retrieve_knowledge_documents
    Kamsampad::KnowledgeRetriever.new(
      user: current_user,
      topic: @generation_request[:topic],
      selected_ids: @generation_request[:knowledge_document_ids]
    ).call
  end
end
