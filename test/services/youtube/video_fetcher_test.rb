# frozen_string_literal: true

require 'test_helper'

module Youtube
  class VideoFetcherTest < ActiveSupport::TestCase
    FakeResponse = Struct.new(:code, :body)

    test 'extracts video ID from watch URLs, short URLs, shorts, and bare IDs' do
      assert_equal 'tk4Ljz9p-UI', VideoFetcher.extract_video_id('https://www.youtube.com/watch?v=tk4Ljz9p-UI&t=6s')
      assert_equal 'tk4Ljz9p-UI', VideoFetcher.extract_video_id('https://youtu.be/tk4Ljz9p-UI?t=6')
      assert_equal 'tk4Ljz9p-UI', VideoFetcher.extract_video_id('https://www.youtube.com/shorts/tk4Ljz9p-UI')
      assert_equal 'tk4Ljz9p-UI', VideoFetcher.extract_video_id('tk4Ljz9p-UI')
      assert_nil VideoFetcher.extract_video_id('not-a-valid-video-id')
    end

    test 'parses ISO 8601 durations into seconds' do
      assert_equal 376, VideoFetcher.parse_iso8601_duration('PT6M16S')
      assert_equal 3725, VideoFetcher.parse_iso8601_duration('PT1H2M5S')
      assert_equal 45, VideoFetcher.parse_iso8601_duration('PT45S')
      assert_nil VideoFetcher.parse_iso8601_duration('invalid')
    end

    test 'fetches and maps YouTube video payload' do
      http_get = lambda do |_uri|
        FakeResponse.new(
          '200',
          {
            items: [
              {
                id: 'tk4Ljz9p-UI',
                snippet: {
                  title: 'Add THIS Before Every AI Prompt! (Gemini, ChatGPT, Claude)',
                  channelId: 'UCAp3b6zIvS8ct4yci-GwxIg',
                  channelTitle: 'Simpletivity with Scott Friesen',
                  description: 'Clarifying questions technique.',
                  publishedAt: '2026-06-02T11:00:30Z',
                  thumbnails: { maxres: { url: 'https://i.ytimg.com/vi/tk4Ljz9p-UI/maxresdefault.jpg' } }
                },
                contentDetails: { duration: 'PT6M16S' },
                statistics: { viewCount: '506072', likeCount: '14046', commentCount: '286' }
              }
            ]
          }.to_json
        )
      end

      result = VideoFetcher.new('https://www.youtube.com/watch?v=tk4Ljz9p-UI&t=6s', api_key: 'test-key', http_get: http_get).call
      assert result.success?
      assert_equal 'tk4Ljz9p-UI', result.data[:youtube_video_id]
      assert_equal 376, result.data[:duration_seconds]
      assert_equal 506_072, result.data[:view_count]
      assert_equal 'UCAp3b6zIvS8ct4yci-GwxIg', result.data[:youtube_channel_id]
    end
  end
end
