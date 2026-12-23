# frozen_string_literal: true

class GeneratedVideo < ApplicationRecord
  belongs_to :video

  before_validation :normalize_and_apply_defaults

  validates :mp4_filename, presence: true, uniqueness: { case_sensitive: false }
  validates :skill_filename, presence: true

  scope :by_video, ->(video_id) { video_id.present? ? where(video_id: video_id) : all }

  scope :search, lambda { |query|
    q = query.to_s.strip.downcase
    if q.empty?
      all
    else
      pattern = "%#{sanitize_sql_like(q)}%"
      joins(:video).where(
        <<~SQL.squish,
          LOWER(generated_videos.mp4_filename) LIKE :q
          OR LOWER(generated_videos.skill_filename) LIKE :q
          OR LOWER(COALESCE(generated_videos.prompts_filename, '')) LIKE :q
          OR LOWER(COALESCE(generated_videos.title, '')) LIKE :q
          OR LOWER(COALESCE(generated_videos.notes, '')) LIKE :q
          OR LOWER(videos.title) LIKE :q
          OR LOWER(videos.youtube_video_id) LIKE :q
        SQL
        q: pattern
      )
    end
  }

  scope :sorted_by, lambda { |sort_key|
    case sort_key.to_s
    when 'mp4'
      order(Arel.sql('LOWER(generated_videos.mp4_filename) ASC'))
    when 'skill'
      order(Arel.sql('LOWER(generated_videos.skill_filename) ASC'))
    when 'title'
      joins(:video).order(Arel.sql("LOWER(COALESCE(NULLIF(generated_videos.title, ''), videos.title)) ASC"))
    else
      order(created_at: :desc, id: :desc)
    end
  }

  def self.default_mp4_filename(youtube_video_id)
    "MP4 - #{youtube_video_id}.mp4"
  end

  def self.default_skill_filename(youtube_video_id)
    "SKILL - #{youtube_video_id}.md"
  end

  def self.default_prompts_filename(youtube_video_id)
    "PROMPTS - #{youtube_video_id}.html"
  end

  def display_title
    title.presence || video&.title || mp4_filename
  end

  private

  def normalize_and_apply_defaults
    raw_prompts = prompts_filename

    self.mp4_filename = mp4_filename.to_s.strip
    self.skill_filename = skill_filename.to_s.strip
    self.prompts_filename = raw_prompts.nil? ? nil : raw_prompts.to_s.strip.presence
    self.title = title.to_s.strip.presence
    self.notes = notes.to_s.strip.presence

    if video.present?
      yt_id = video.youtube_video_id
      self.mp4_filename = self.class.default_mp4_filename(yt_id) if mp4_filename.blank?
      self.skill_filename = self.class.default_skill_filename(yt_id) if skill_filename.blank?
      if new_record? && raw_prompts.nil?
        self.prompts_filename = self.class.default_prompts_filename(yt_id)
      end
    end

    if mp4_filename.present? && File.extname(mp4_filename).blank?
      self.mp4_filename = "#{mp4_filename}.mp4"
    end
  end
end
