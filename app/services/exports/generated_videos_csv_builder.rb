# frozen_string_literal: true

require 'csv'

module Exports
  class GeneratedVideosCsvBuilder
    HEADERS = %w[
      id
      mp4_filename
      youtube_video_id
      youtube_title
      youtube_url
      channel_handle
      channel_name
      category_name
      thumbnail_url
      skill_filename
      prompts_filename
      display_title
      notes
      created_at
    ].freeze

    def self.call(records)
      new(records).call
    end

    def initialize(records)
      @records = records
    end

    def call
      CSV.generate(headers: true) do |csv|
        csv << HEADERS
        @records.each do |gv|
          video = gv.video
          channel = video&.channel
          category = video&.category

          csv << [
            gv.id,
            gv.mp4_filename,
            video&.youtube_video_id,
            video&.title,
            video&.url,
            channel&.handle,
            channel&.name,
            category&.name,
            video&.thumbnail_url,
            gv.skill_filename,
            gv.prompts_filename,
            gv.display_title,
            gv.notes,
            gv.created_at&.iso8601
          ]
        end
      end
    end
  end
end
