# frozen_string_literal: true

class Channel < ApplicationRecord
  STATUSES = %w[active paused archived].freeze
  PRIORITIES = %w[high medium low].freeze

  PRIORITY_ORDER_SQL = "CASE priority WHEN 'high' THEN 1 WHEN 'medium' THEN 2 WHEN 'low' THEN 3 ELSE 4 END"

  has_many :videos, dependent: :destroy

  before_validation :normalize_attributes

  validates :handle,
            presence: true,
            uniqueness: { case_sensitive: false },
            format: {
              with: /\A@[A-Za-z0-9._-]+\z/,
              message: 'must start with @ and use only letters, numbers, dots, underscores, or hyphens'
            }
  validates :name, presence: true
  validates :url,
            presence: true,
            format: {
              with: %r{\Ahttps?://.+\z}i,
              message: 'must be a valid http(s) URL'
            }
  validates :youtube_channel_id, uniqueness: true, allow_nil: true
  validates :status, inclusion: { in: STATUSES }
  validates :priority, inclusion: { in: PRIORITIES }
  validates :subscriber_count,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 },
            allow_nil: true
  validates :video_count,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 },
            allow_nil: true

  scope :active, -> { where(status: 'active') }
  scope :paused, -> { where(status: 'paused') }
  scope :archived, -> { where(status: 'archived') }

  scope :by_status, lambda { |status|
    STATUSES.include?(status.to_s) ? where(status: status.to_s) : all
  }

  scope :search, lambda { |query|
    q = query.to_s.strip.downcase
    if q.empty?
      all
    else
      pattern = "%#{sanitize_sql_like(q)}%"
      where(
        'LOWER(handle) LIKE :q OR LOWER(name) LIKE :q OR LOWER(COALESCE(description, \'\')) LIKE :q',
        q: pattern
      )
    end
  }

  scope :sorted_by, lambda { |sort_key|
    case sort_key.to_s
    when 'subscribers'
      order(Arel.sql('COALESCE(subscriber_count, -1) DESC, LOWER(name) ASC'))
    when 'videos'
      order(Arel.sql('COALESCE(video_count, -1) DESC, LOWER(name) ASC'))
    when 'name'
      order(Arel.sql('LOWER(name) ASC'))
    when 'recent'
      order(updated_at: :desc)
    else
      order(Arel.sql("#{PRIORITY_ORDER_SQL} ASC, LOWER(name) ASC"))
    end
  }

  def active?
    status == 'active'
  end

  def paused?
    status == 'paused'
  end

  def archived?
    status == 'archived'
  end

  def toggle_archive!
    update!(status: archived? ? 'active' : 'archived')
  end

  # Populates YouTube-sourced attributes while preserving personal fields
  # (priority, status).
  def apply_youtube_data(data, overwrite: false)
    return self unless data.is_a?(Hash)

    if data[:handle].present?
      if handle.blank?
        self.handle = data[:handle]
      elsif overwrite && handle.casecmp(data[:handle]) != 0
        self.handle = data[:handle]
      end
    end

    self.youtube_channel_id = data[:youtube_channel_id] if (overwrite || youtube_channel_id.blank?) && data[:youtube_channel_id].present?
    self.name = data[:name] if (overwrite || name.blank?) && data[:name].present?
    self.description = data[:description] if (overwrite || description.blank?) && !data[:description].nil?
    self.subscriber_count = data[:subscriber_count] if (overwrite || subscriber_count.nil?) && !data[:subscriber_count].nil?
    self.video_count = data[:video_count] if (overwrite || video_count.nil?) && !data[:video_count].nil?
    self.url = data[:url] if (overwrite || url.blank?) && data[:url].present?
    self.last_synced_at = data[:last_synced_at] || Time.current
    self
  end

  def sync_from_youtube!(fetcher: Youtube::ChannelFetcher)
    identifier = youtube_channel_id.presence || handle
    result = fetcher.call(identifier)
    return result unless result.success?

    apply_youtube_data(result.data, overwrite: true)
    save!
    result
  end

  private

  def normalize_attributes
    if handle.present?
      cleaned = handle.to_s.strip
      if cleaned =~ %r{\Ahttps?://(?:www\.|m\.)?youtube\.com/(@?[A-Za-z0-9._-]+)}i
        cleaned = Regexp.last_match(1)
      end
      cleaned = "@#{cleaned}" unless cleaned.start_with?('@')
      self.handle = cleaned
    end

    self.name = name.to_s.strip
    self.youtube_channel_id = youtube_channel_id.to_s.strip.presence
    self.status = 'active' if status.blank?
    self.priority = 'medium' if priority.blank?

    self.url = url.to_s.strip
    if url.blank?
      if handle.present?
        self.url = "https://www.youtube.com/#{handle}"
      elsif youtube_channel_id.present?
        self.url = "https://www.youtube.com/channel/#{youtube_channel_id}"
      end
    end
  end
end
