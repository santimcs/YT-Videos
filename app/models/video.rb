# frozen_string_literal: true

class Video < ApplicationRecord
  WATCH_STATUSES = %w[to_watch watching completed].freeze
  STAR_RANGE = (1..5).freeze

  belongs_to :channel
  belongs_to :category, optional: true
  has_many :prompts, -> { order(position: :asc, id: :asc) }, dependent: :destroy
  has_many :generated_videos, dependent: :destroy

  before_validation :normalize_attributes
  before_save :sync_watch_completed_at

  validates :youtube_video_id,
            presence: true,
            uniqueness: true,
            format: {
              with: /\A[A-Za-z0-9_-]{11}\z/,
              message: 'must be a valid 11-character YouTube video ID'
            }
  validates :title, presence: true
  validates :url,
            presence: true,
            format: {
              with: %r{\Ahttps?://.+\z}i,
              message: 'must be a valid http(s) URL'
            }
  validates :watch_status, inclusion: { in: WATCH_STATUSES }
  validates :stars,
            numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 5 },
            allow_nil: true
  validates :duration_seconds,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 },
            allow_nil: true
  validates :view_count,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 },
            allow_nil: true
  validates :like_count,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 },
            allow_nil: true
  validates :comment_count,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 },
            allow_nil: true

  scope :by_channel, ->(channel_id) { channel_id.present? ? where(channel_id: channel_id) : all }
  scope :by_category, ->(category_id) { category_id.present? ? where(category_id: category_id) : all }
  scope :by_watch_status, lambda { |status|
    WATCH_STATUSES.include?(status.to_s) ? where(watch_status: status.to_s) : all
  }
  scope :by_stars, lambda { |rating|
    if rating.to_s == 'unrated'
      where(stars: nil)
    elsif rating.present? && STAR_RANGE.cover?(rating.to_i)
      where(stars: rating.to_i)
    else
      all
    end
  }

  scope :search, lambda { |query|
    q = query.to_s.strip.downcase
    if q.empty?
      all
    else
      pattern = "%#{sanitize_sql_like(q)}%"
      where(
        'LOWER(title) LIKE :q OR LOWER(youtube_video_id) LIKE :q OR LOWER(COALESCE(description, \'\')) LIKE :q',
        q: pattern
      )
    end
  }

  scope :sorted_by, lambda { |sort_key|
    case sort_key.to_s
    when 'views'
      order(Arel.sql('COALESCE(view_count, -1) DESC, published_at DESC'))
    when 'likes'
      order(Arel.sql('COALESCE(like_count, -1) DESC, published_at DESC'))
    when 'title'
      order(Arel.sql('LOWER(title) ASC'))
    when 'stars'
      order(Arel.sql('COALESCE(stars, 0) DESC, COALESCE(published_at, created_at) DESC'))
    when 'watched'
      order(Arel.sql('watch_completed_at IS NULL ASC, watch_completed_at DESC, COALESCE(published_at, created_at) DESC'))
    when 'recent'
      order(updated_at: :desc)
    else
      order(Arel.sql('COALESCE(published_at, created_at) DESC'))
    end
  }

  def formatted_duration
    return '—' if duration_seconds.nil?

    hours = duration_seconds / 3600
    minutes = (duration_seconds % 3600) / 60
    seconds = duration_seconds % 60
    if hours.positive?
      format('%d:%02d:%02d', hours, minutes, seconds)
    else
      format('%d:%02d', minutes, seconds)
    end
  end

  def apply_youtube_data(data, overwrite: false)
    return self unless data.is_a?(Hash)

    self.youtube_video_id = data[:youtube_video_id] if (overwrite || youtube_video_id.blank?) && data[:youtube_video_id].present?
    self.title = data[:title] if (overwrite || title.blank?) && data[:title].present?
    self.url = data[:url] if (overwrite || url.blank?) && data[:url].present?
    self.thumbnail_url = data[:thumbnail_url] if (overwrite || thumbnail_url.blank?) && data[:thumbnail_url].present?
    self.description = data[:description] if (overwrite || description.blank?) && !data[:description].nil?
    self.published_at = data[:published_at] if (overwrite || published_at.nil?) && data[:published_at].present?
    self.duration_seconds = data[:duration_seconds] if (overwrite || duration_seconds.nil?) && !data[:duration_seconds].nil?
    self.view_count = data[:view_count] if (overwrite || view_count.nil?) && !data[:view_count].nil?
    self.like_count = data[:like_count] if (overwrite || like_count.nil?) && !data[:like_count].nil?
    self.comment_count = data[:comment_count] if (overwrite || comment_count.nil?) && !data[:comment_count].nil?
    self.last_synced_at = data[:last_synced_at] || Time.current

    if channel_id.nil? && data[:youtube_channel_id].present?
      matched = Channel.find_by(youtube_channel_id: data[:youtube_channel_id])
      self.channel = matched if matched
    end

    self
  end

  def sync_from_youtube!(fetcher: Youtube::VideoFetcher)
    result = fetcher.call(youtube_video_id)
    return result unless result.success?

    apply_youtube_data(result.data, overwrite: true)
    save!
    result
  end

  private

  def normalize_attributes
    if youtube_video_id.blank? && url.present?
      extracted = Youtube::VideoFetcher.extract_video_id(url)
      self.youtube_video_id = extracted if extracted.present?
    elsif youtube_video_id.present?
      extracted = Youtube::VideoFetcher.extract_video_id(youtube_video_id)
      self.youtube_video_id = extracted if extracted.present?
    end

    self.title = title.to_s.strip
    self.url = url.to_s.strip
    self.url = "https://www.youtube.com/watch?v=#{youtube_video_id}" if url.blank? && youtube_video_id.present?
    self.thumbnail_url = thumbnail_url.to_s.strip.presence
    self.watch_status = 'to_watch' if watch_status.blank?
  end

  def sync_watch_completed_at
    if will_save_change_to_watch_status? && watch_status != 'completed'
      self.watch_completed_at = nil
    elsif will_save_change_to_watch_completed_at? && watch_completed_at.present? && watch_status != 'completed'
      self.watch_status = 'completed'
    elsif watch_status == 'completed'
      self.watch_completed_at ||= Time.current
    else
      self.watch_completed_at = nil
    end
  end
end
