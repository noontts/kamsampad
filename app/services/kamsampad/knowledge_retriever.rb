module Kamsampad
  class KnowledgeRetriever
    MAX_DOCUMENTS = 3

    def initialize(user:, topic:, selected_ids: [])
      @user = user
      @topic = topic.to_s
      @selected_ids = Array(selected_ids).compact_blank
    end

    def call
      return [] unless @user

      selected_documents.presence || matching_documents
    end

    private

    def selected_documents
      return [] if @selected_ids.blank?

      @user.knowledge_documents.where(id: @selected_ids).order(updated_at: :desc).limit(MAX_DOCUMENTS)
    end

    def matching_documents
      documents = @user.knowledge_documents.order(updated_at: :desc).limit(20)
      scored = documents.map { |document| [ relevance_score(document), document ] }
      scored.select { |score, _document| score.positive? }
        .sort_by { |score, document| [ -score, -document.updated_at.to_i ] }
        .first(MAX_DOCUMENTS)
        .map(&:second)
    end

    def relevance_score(document)
      haystack = "#{document.title} #{document.content}".downcase
      terms.count { |term| haystack.include?(term) }
    end

    def terms
      @terms ||= @topic.downcase.scan(/[[:alnum:]\p{Thai}]+/).flat_map { |term| search_terms_for(term) }.uniq
    end

    def search_terms_for(term)
      return [] if term.length < 2
      return [ term ] if term.length <= 6

      (2..6).flat_map { |size| term.each_char.each_cons(size).map(&:join) }
    end
  end
end
