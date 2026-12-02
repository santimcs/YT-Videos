# frozen_string_literal: true

class Category < ApplicationRecord
  MAX_DESCRIPTION_WORDS = 50

  has_many :videos, dependent: :nullify

  before_validation :normalize_attributes

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validate :description_within_word_limit

  scope :ordered, -> { order(Arel.sql('LOWER(name) ASC')) }

  scope :search, lambda { |query|
    q = query.to_s.strip.downcase
    if q.empty?
      all
    else
      pattern = "%#{sanitize_sql_like(q)}%"
      where(
        'LOWER(name) LIKE :q OR LOWER(COALESCE(description, \'\')) LIKE :q',
        q: pattern
      )
    end
  }

  def description_word_count
    cleaned = description.to_s.strip
    cleaned.empty? ? 0 : cleaned.split(/\s+/).size
  end

  private

  def normalize_attributes
    self.name = name.to_s.strip
    self.description = description.to_s.strip.presence
  end

  def description_within_word_limit
    return if description.blank?

    count = description_word_count
    return if count <= MAX_DESCRIPTION_WORDS

    errors.add(:description, "must be #{MAX_DESCRIPTION_WORDS} words or fewer (currently #{count} words)")
  end
end
