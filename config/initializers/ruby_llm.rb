RubyLLM.configure do |config|
  config.openai_api_key = ENV["OPENAI_API_KEY"]
  config.anthropic_api_key = ENV["ANTHROPIC_API_KEY"]
  config.gemini_api_key = ENV["GEMINI_API_KEY"]
  config.vertexai_project_id = ENV["VERTEXAI_PROJECT_ID"]
  config.vertexai_location = ENV["VERTEXAI_LOCATION"]
  config.default_model = ENV["KAMSAMPAD_LLM_MODEL"] if ENV["KAMSAMPAD_LLM_MODEL"].present?
end
