module Kamsampad
  class DraftGenerator
    TONES = {
      "sad" => "เศร้า",
      "funny" => "ตลก",
      "healing" => "ฮีลใจ",
      "cool" => "คูล",
      "motivational" => "ให้กำลังใจ",
      "sarcastic" => "ประชด"
    }.freeze

    WRITING_TYPES = {
      "caption" => "แคปชั่น",
      "quote" => "คำคม",
      "poem" => "กลอนสั้น",
      "lyric" => "ท่อนเพลง"
    }.freeze

    RHYME_STYLES = {
      "soft" => "สัมผัสเบา",
      "end_rhyme" => "สัมผัสท้าย",
      "wordplay" => "เล่นคำ",
      "free" => "ฟรีสไตล์"
    }.freeze

    FALLBACK_LINES = [
      "%<topic>sยังอยู่ในใจ เหมือนเสียงไกลที่ไม่เคยจาง",
      "ให้%<topic>sพาใจไปช้า ๆ ไม่ต้องรีบเก่งกว่าวันนี้",
      "%<topic>sอาจหนักเกินคำ แต่ยังเบากว่าการยอมแพ้",
      "ถ้า%<topic>sทำให้ใจสั่น ก็ปล่อยให้มันสอนเราโต"
    ].freeze

    def initialize(attributes, knowledge_documents: [])
      @topic = attributes[:topic].to_s.squish
      @tone = attributes[:tone].presence || "sad"
      @writing_type = attributes[:writing_type].presence || "caption"
      @rhyme_style = attributes[:rhyme_style].presence || "end_rhyme"
      @result_count = attributes[:result_count].to_i.clamp(1, 5)
      @knowledge_documents = Array(knowledge_documents)
    end

    def call
      return [] if @topic.blank?

      llm_results.presence || fallback_results
    end

    private

    def llm_results
      return unless ENV["KAMSAMPAD_LLM_ENABLED"] == "true"

      chat = RubyLLM.chat
      response = chat
        .with_instructions(system_prompt)
        .with_schema(response_schema)
        .ask(user_prompt)

      normalize_results(response_payload(response.content)["results"])
    rescue StandardError => error
      Rails.logger.warn("Kamsampad LLM generation failed: #{error.class}: #{error.message}")
      nil
    end

    def fallback_results
      Array.new(@result_count) do |index|
        {
          tone: TONES.fetch(@tone, TONES.fetch("sad")),
          writing_type: WRITING_TYPES.fetch(@writing_type, WRITING_TYPES.fetch("caption")),
          rhyme_style: RHYME_STYLES.fetch(@rhyme_style, RHYME_STYLES.fetch("end_rhyme")),
          text: format(FALLBACK_LINES[index % FALLBACK_LINES.length], topic: @topic)
        }
      end
    end

    def normalize_results(results)
      Array(results).first(@result_count).filter_map do |result|
        text = result["text"].to_s.squish
        next if text.blank?

        {
          tone: result["tone"].presence || TONES.fetch(@tone, TONES.fetch("sad")),
          writing_type: result["writing_type"].presence || WRITING_TYPES.fetch(@writing_type, WRITING_TYPES.fetch("caption")),
          rhyme_style: result["rhyme_style"].presence || RHYME_STYLES.fetch(@rhyme_style, RHYME_STYLES.fetch("end_rhyme")),
          text: text
        }
      end
    end

    def response_payload(content)
      return content if content.is_a?(Hash)
      return JSON.parse(content) if content.is_a?(String)

      {}
    rescue JSON::ParserError
      {}
    end

    def system_prompt
      <<~PROMPT.squish
        คุณคือผู้ช่วยเขียนภาษาไทยของ Kamsampad สำหรับสร้างแคปชั่น คำคม กลอนสั้น และท่อนเพลงที่มีสัมผัสธรรมชาติ
        เขียนให้เป็นภาษาไทยร่วมสมัย อ่านลื่น มีอารมณ์ชัด ไม่เหมือนแชตบอต และไม่อธิบายขั้นตอนการทำงาน
      PROMPT
    end

    def user_prompt
      <<~PROMPT
        หัวข้อ: #{@topic}
        โทนภาษา: #{TONES.fetch(@tone, TONES.fetch("sad"))}
        รูปแบบงานเขียน: #{WRITING_TYPES.fetch(@writing_type, WRITING_TYPES.fetch("caption"))}
        แนวสัมผัส: #{RHYME_STYLES.fetch(@rhyme_style, RHYME_STYLES.fetch("end_rhyme"))}
        จำนวนผลลัพธ์: #{@result_count}
        #{knowledge_context_prompt}

        สร้างข้อความสั้นหลายตัวเลือก แต่ละตัวเลือกควรใช้ได้ทันทีสำหรับโพสต์หรือส่งต่อ
      PROMPT
    end

    def knowledge_context_prompt
      return "ข้อมูลอ้างอิง: ไม่มี" if @knowledge_documents.blank?

      snippets = @knowledge_documents.map.with_index(1) do |document, index|
        "#{index}. #{document.title}: #{document.content.truncate(700)}"
      end

      "ข้อมูลอ้างอิงที่ควรนำไปใช้:\n#{snippets.join("\n")}"
    end

    def response_schema
      {
        name: "KamsampadDrafts",
        schema: {
          type: "object",
          properties: {
            results: {
              type: "array",
              items: {
                type: "object",
                properties: {
                  tone: { type: "string" },
                  writing_type: { type: "string" },
                  rhyme_style: { type: "string" },
                  text: { type: "string" }
                },
                required: %w[tone writing_type rhyme_style text],
                additionalProperties: false
              }
            }
          },
          required: %w[results],
          additionalProperties: false
        }
      }
    end
  end
end
