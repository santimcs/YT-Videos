# frozen_string_literal: true

class Prompt < ApplicationRecord
  PROMPT_TYPES = %w[text image].freeze

  belongs_to :video

  before_validation :normalize_attributes

  validates :prompt_type, presence: true, inclusion: { in: PROMPT_TYPES }
  validates :title, presence: true
  validates :position, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :timestamp_seconds,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 },
            allow_nil: true
  validate :image_url_format_valid

  scope :ordered, -> { order(video_id: :asc, position: :asc, id: :asc) }
  scope :by_video, ->(video_id) { video_id.present? ? where(video_id: video_id) : all }
  scope :by_type, lambda { |type|
    PROMPT_TYPES.include?(type.to_s) ? where(prompt_type: type.to_s) : all
  }
  scope :text_prompts, -> { where(prompt_type: 'text') }
  scope :image_prompts, -> { where(prompt_type: 'image') }

  scope :search, lambda { |query|
    q = query.to_s.strip.downcase
    if q.empty?
      all
    else
      pattern = "%#{sanitize_sql_like(q)}%"
      where(
        'LOWER(title) LIKE :q OR LOWER(COALESCE(content, \'\')) LIKE :q OR LOWER(COALESCE(notes, \'\')) LIKE :q',
        q: pattern
      )
    end
  }

  def text?
    prompt_type == 'text'
  end

  def image?
    prompt_type == 'image'
  end

  def formatted_timestamp
    return nil if timestamp_seconds.nil?

    hours = timestamp_seconds / 3600
    minutes = (timestamp_seconds % 3600) / 60
    seconds = timestamp_seconds % 60
    if hours.positive?
      format('%d:%02d:%02d', hours, minutes, seconds)
    else
      format('%d:%02d', minutes, seconds)
    end
  end

  def timestamp_input
    formatted_timestamp
  end

  def timestamp_input=(value)
    raw = value.to_s.strip
    if raw.empty?
      self.timestamp_seconds = nil
    elsif raw =~ /\A\d+\z/
      self.timestamp_seconds = raw.to_i
    elsif raw =~ /\A(\d+):([0-5]?\d)\z/
      self.timestamp_seconds = (Regexp.last_match(1).to_i * 60) + Regexp.last_match(2).to_i
    elsif raw =~ /\A(\d+):([0-5]?\d):([0-5]?\d)\z/
      self.timestamp_seconds = (Regexp.last_match(1).to_i * 3600) + (Regexp.last_match(2).to_i * 60) + Regexp.last_match(3).to_i
    else
      @invalid_timestamp_input = raw
    end
  end

  def youtube_timestamp_url
    return video.url if video.nil? || timestamp_seconds.nil?

    separator = video.url.include?('?') ? '&' : '?'
    "#{video.url}#{separator}t=#{timestamp_seconds}s"
  end

  private

  def normalize_attributes
    self.title = title.to_s.strip
    self.prompt_type = 'text' if prompt_type.blank?
    self.image_url = image_url.to_s.strip.presence
    self.content = content.to_s.strip.presence
    self.notes = notes.to_s.strip.presence

    if position.nil? && video_id.present?
      max_pos = Prompt.where(video_id: video_id).maximum(:position) || 0
      self.position = max_pos + 1
    end
  end

  def image_url_format_valid
    if @invalid_timestamp_input.present?
      errors.add(:timestamp_seconds, "'#{@invalid_timestamp_input}' must be seconds or mm:ss (e.g. 2:07)")
    end

    return if image_url.blank?
    return if image_url.start_with?('/') || image_url =~ %r{\Ahttps?://.+\z}i

    errors.add(:image_url, 'must be a valid http(s) URL or local /uploads/... path')
  end
end
