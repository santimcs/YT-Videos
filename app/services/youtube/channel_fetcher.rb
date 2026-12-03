# frozen_string_literal: true

require 'json'
require 'net/http'
require 'uri'

module Youtube
  # Fetches channel snippet and statistics from the YouTube Data API v3.
  # Accepts a @handle, plain handle, YouTube channel URL, or UC... channel ID.
  class ChannelFetcher
    API_BASE_URL = 'https://www.googleapis.com/youtube/v3/channels'
    OPEN_TIMEOUT = 5
    READ_TIMEOUT = 10
    PLACEHOLDER_KEY_PATTERN = /\A(?:your_.*key.*|replace_.*|changeme|<.*>)\z/i

    Result = Struct.new(:success, :data, :error, keyword_init: true) do
      def success?
        !!success
      end
    end

    def self.normalize_api_key(value)
      cleaned = value.to_s.strip
      return nil if cleaned.empty? || cleaned.match?(PLACEHOLDER_KEY_PATTERN)

      cleaned
    end

    def self.api_key
      normalize_api_key(ENV['YOUTUBE_DEVELOPER_KEY']) || normalize_api_key(ENV['YOUTUBE_API_KEY'])
    end

    def self.configured?
      !api_key.nil?
    end

    def self.call(identifier, api_key: self.api_key)
      new(identifier, api_key: api_key).call
    end

    def initialize(identifier, api_key: self.class.api_key, http_get: nil)
      @raw_identifier = identifier.to_s.strip
      @api_key = self.class.normalize_api_key(api_key).to_s
      @http_get = http_get
    end

    def call
      return failure('YouTube API key is not configured. Set YOUTUBE_DEVELOPER_KEY in .env.') if @api_key.empty?
      return failure('Please provide a channel handle (e.g. @Simpletivity), URL, or YouTube channel ID.') if @raw_identifier.empty?

      query_params = build_query_params(@raw_identifier)
      return failure("Could not parse a YouTube handle or channel ID from '#{@raw_identifier}'.") unless query_params

      uri = URI(API_BASE_URL)
      uri.query = URI.encode_www_form(query_params.merge(part: 'snippet,statistics', key: @api_key))

      response = perform_get(uri)
      parse_response(response)
    rescue SocketError, Timeout::Error, Errno::ECONNREFUSED, Errno::EHOSTUNREACH, OpenSSL::SSL::SSLError => e
      failure("Unable to reach YouTube Data API: #{e.message}")
    rescue JSON::ParserError => e
      failure("Invalid response from YouTube Data API: #{e.message}")
    end

    private

    def build_query_params(input)
      cleaned = input.strip

      # Match full YouTube channel URLs:
      # - https://www.youtube.com/@Simpletivity
      # - https://www.youtube.com/channel/UCxxxx
      if cleaned =~ %r{\Ahttps?://(?:www\.|m\.)?youtube\.com/channel/([A-Za-z0-9_-]+)}i
        return { id: Regexp.last_match(1) }
      elsif cleaned =~ %r{\Ahttps?://(?:www\.|m\.)?youtube\.com/(@?[A-Za-z0-9._-]+)}i
        handle = Regexp.last_match(1).sub(/\A@/, '')
        return { forHandle: handle }
      end

      # Direct YouTube channel ID (standard UC... format)
      return { id: cleaned } if cleaned =~ /\AUC[A-Za-z0-9_-]{20,}\z/

      # Handle with or without leading @
      handle = cleaned.sub(/\A@/, '')
      return nil if handle.empty?

      { forHandle: handle }
    end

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

    def parse_response(response)
      body = JSON.parse(response.body.to_s)
      status_code = response.code.to_i

      unless status_code == 200
        api_message = body.dig('error', 'message') || "HTTP #{status_code}"
        return failure("YouTube API error: #{api_message}")
      end

      items = body['items']
      if !items.is_a?(Array) || items.empty?
        return failure("No YouTube channel found for '#{@raw_identifier}'.")
      end

      item = items.first
      snippet = item['snippet'] || {}
      statistics = item['statistics'] || {}

      channel_id = item['id'].to_s.strip
      raw_custom_url = snippet['customUrl'].to_s.strip
      handle = normalize_handle(raw_custom_url.empty? ? fallback_handle_from_input : raw_custom_url)
      url = handle ? "https://www.youtube.com/#{handle}" : "https://www.youtube.com/channel/#{channel_id}"

      subscriber_count =
        if statistics['hiddenSubscriberCount'] == true || statistics['subscriberCount'].nil?
          nil
        else
          statistics['subscriberCount'].to_i
        end

      video_count = statistics['videoCount'].nil? ? nil : statistics['videoCount'].to_i

      Result.new(
        success: true,
        data: {
          youtube_channel_id: channel_id.empty? ? nil : channel_id,
          handle: handle,
          name: snippet['title'].to_s.strip,
          url: url,
          description: snippet['description'].to_s.strip,
          subscriber_count: subscriber_count,
          video_count: video_count,
          last_synced_at: Time.current
        },
        error: nil
      )
    end

    def fallback_handle_from_input
      if @raw_identifier =~ %r{\Ahttps?://(?:www\.|m\.)?youtube\.com/(@[A-Za-z0-9._-]+)}i
        Regexp.last_match(1)
      elsif @raw_identifier.start_with?('@')
        @raw_identifier
      elsif @raw_identifier !~ /\AUC[A-Za-z0-9_-]{20,}\z/ && !@raw_identifier.include?('/')
        "@#{@raw_identifier}"
      end
    end

    def normalize_handle(value)
      return nil if value.nil?

      cleaned = value.to_s.strip
      return nil if cleaned.empty?

      cleaned.start_with?('@') ? cleaned : "@#{cleaned}"
    end

    def failure(message)
      Result.new(success: false, data: nil, error: message)
    end
  end
end
