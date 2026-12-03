# frozen_string_literal: true

require 'json'
require 'net/http'
require 'uri'

module Youtube
  # Fetches video snippet, contentDetails (duration), and statistics from YouTube Data API v3.
  # Accepts a full watch URL, youtu.be short URL, shorts URL, or 11-character video ID.
  class VideoFetcher
    API_BASE_URL = 'https://www.googleapis.com/youtube/v3/videos'
    OPEN_TIMEOUT = 5
    READ_TIMEOUT = 10

    Result = Struct.new(:success, :data, :error, keyword_init: true) do
      def success?
        !!success
      end
    end

    def self.extract_video_id(input)
      cleaned = input.to_s.strip
      return nil if cleaned.empty?

      if cleaned =~ /\A[A-Za-z0-9_-]{11}\z/
        return cleaned
      end

      if cleaned =~ %r{(?:youtu\.be/|youtube\.com/(?:embed/|shorts/|live/))([A-Za-z0-9_-]{11})}i
        return Regexp.last_match(1)
      end

      begin
        uri = URI.parse(cleaned)
        if uri.query.present?
          params = URI.decode_www_form(uri.query).to_h
          vid = params['v'].to_s.strip
          return vid if vid =~ /\A[A-Za-z0-9_-]{11}\z/
        end
      rescue URI::InvalidURIError
        nil
      end

      nil
    end

    def self.parse_iso8601_duration(iso)
      return nil if iso.blank?

      match = iso.to_s.match(/\APT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?\z/)
      return nil unless match

      hours = match[1].to_i
      minutes = match[2].to_i
      seconds = match[3].to_i
      (hours * 3600) + (minutes * 60) + seconds
    end

    def self.call(identifier, api_key: Youtube::ChannelFetcher.api_key)
      new(identifier, api_key: api_key).call
    end

    def initialize(identifier, api_key: Youtube::ChannelFetcher.api_key, http_get: nil)
      @raw_identifier = identifier.to_s.strip
      @api_key = Youtube::ChannelFetcher.normalize_api_key(api_key).to_s
      @http_get = http_get
    end

    def call
      return failure('YouTube API key is not configured. Set YOUTUBE_DEVELOPER_KEY in .env.') if @api_key.empty?

      video_id = self.class.extract_video_id(@raw_identifier)
      return failure("Could not parse a valid YouTube video ID from '#{@raw_identifier}'.") unless video_id

      uri = URI(API_BASE_URL)
      uri.query = URI.encode_www_form(
        part: 'snippet,contentDetails,statistics',
        id: video_id,
        key: @api_key
      )

      response = perform_get(uri)
      parse_response(response, video_id)
    rescue SocketError, Timeout::Error, Errno::ECONNREFUSED, Errno::EHOSTUNREACH, OpenSSL::SSL::SSLError => e
      failure("Unable to reach YouTube Data API: #{e.message}")
    rescue JSON::ParserError => e
      failure("Invalid response from YouTube Data API: #{e.message}")
    end

    private

    def perform_get(uri)
      return @http_get.call(uri) if @http_get

      Net::HTTP.start(
        uri.host,
        uri.port,
        use_ssl: uri.scheme == 'https',
        open_timeout: OPEN_TIMEOUT,
        read_timeout: READ_TIMEOUT
      ) do |http|
        request = Net::HTTP::Get.new(uri)
        request['Accept'] = 'application/json'
        http.request(request)
      end
    end

    def parse_response(response, requested_id)
      body = JSON.parse(response.body.to_s)
      status_code = response.code.to_i

      unless status_code == 200
        api_message = body.dig('error', 'message') || "HTTP #{status_code}"
        return failure("YouTube API error: #{api_message}")
      end

      items = body['items']
      if !items.is_a?(Array) || items.empty?
        return failure("No YouTube video found for ID '#{requested_id}'.")
      end

      item = items.first
      snippet = item['snippet'] || {}
      content_details = item['contentDetails'] || {}
      statistics = item['statistics'] || {}
      thumbnails = snippet['thumbnails'] || {}

      thumb_url = thumbnails.dig('maxres', 'url') ||
                  thumbnails.dig('standard', 'url') ||
                  thumbnails.dig('high', 'url') ||
                  thumbnails.dig('medium', 'url') ||
                  thumbnails.dig('default', 'url')

      published_at = snippet['publishedAt'].present? ? Time.iso8601(snippet['publishedAt']) : nil
      video_id = item['id'].to_s.strip

      Result.new(
        success: true,
        data: {
          youtube_video_id: video_id,
          youtube_channel_id: snippet['channelId'].to_s.strip.presence,
          channel_title: snippet['channelTitle'].to_s.strip.presence,
          title: snippet['title'].to_s.strip,
          url: "https://www.youtube.com/watch?v=#{video_id}",
          thumbnail_url: thumb_url,
          description: snippet['description'].to_s.strip,
          published_at: published_at,
          duration_seconds: self.class.parse_iso8601_duration(content_details['duration']),
          view_count: statistics['viewCount'].nil? ? nil : statistics['viewCount'].to_i,
          like_count: statistics['likeCount'].nil? ? nil : statistics['likeCount'].to_i,
          comment_count: statistics['commentCount'].nil? ? nil : statistics['commentCount'].to_i,
          last_synced_at: Time.current
        },
        error: nil
      )
    rescue ArgumentError => e
      failure("Could not parse video metadata: #{e.message}")
    end

    def failure(message)
      Result.new(success: false, data: nil, error: message)
    end
  end
end
