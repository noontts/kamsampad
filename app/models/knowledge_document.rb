class KnowledgeDocument < ApplicationRecord
  belongs_to :user

  normalizes :title, with: ->(title) { title.squish }
  normalizes :content, with: ->(content) { content.squish }

  validates :title, presence: true, length: { maximum: 120 }
  validates :content, presence: true, length: { maximum: 4_000 }
end
