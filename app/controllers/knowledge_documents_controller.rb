class KnowledgeDocumentsController < ApplicationController
  def create
    current_user.knowledge_documents.create!(knowledge_document_params)
    redirect_to root_path, notice: "บันทึกคลังความรู้แล้ว"
  rescue ActiveRecord::RecordInvalid => error
    redirect_to root_path, alert: error.record.errors.full_messages.to_sentence
  end

  def destroy
    current_user.knowledge_documents.find(params[:id]).destroy!
    redirect_to root_path, notice: "ลบคลังความรู้แล้ว"
  end

  private

  def knowledge_document_params
    params.require(:knowledge_document).permit(:title, :content)
  end
end
