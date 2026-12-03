# frozen_string_literal: true

require 'test_helper'

module Youtube
  class ChannelFetcherTest < ActiveSupport::TestCase
    FakeResponse = Struct.new(:code, :body)

    test 'returns failure when API key is missing' do
      result = ChannelFetcher.new('@Simpletivity', api_key: '').call
      assert_not result.success?
      assert_match(/not configured/i, result.error)
    end

    test 'treats placeholder API keys as not configured' do
      assert_nil ChannelFetcher.normalize_api_key('your_youtube_data_api_v3_key_here')
      result = ChannelFetcher.new('@Simpletivity', api_key: 'your_youtube_data_api_v3_key_here').call
      assert_not result.success?
      assert_match(/not configured/i, result.error)
    end

    test 'parses handle and maps YouTube API v3 payload' do
      captured_uri = nil
      http_get = lambda do |uri|
        captured_uri = uri
        FakeResponse.new(
          '200',
          {
            items: [
              {
                id: 'UCAp3b6zIvS8ct4yci-GwxIg',
                snippet: {
                  title: 'Simpletivity with Scott Friesen',
                  customUrl: '@simpletivity',
                  description: 'Simplify your work.'
                },
                statistics: {
                  subscriberCount: '412000',
                  videoCount: '778',
                  hiddenSubscriberCount: false
                }
              }
            ]
          }.to_json
        )
      end

      result = ChannelFetcher.new('@Simpletivity', api_key: 'test-key', http_get: http_get).call

      assert result.success?
      assert_match(/forHandle=Simpletivity/, captured_uri.query)
      assert_equal 'UCAp3b6zIvS8ct4yci-GwxIg', result.data[:youtube_channel_id]
      assert_equal 'Simpletivity with Scott Friesen', result.data[:name]
      assert_equal '@simpletivity', result.data[:handle]
      assert_equal 412_000, result.data[:subscriber_count]
      assert_equal 778, result.data[:video_count]
      assert_equal 'https://www.youtube.com/@simpletivity', result.data[:url]
    end

    test 'uses channel id parameter for UC channel IDs and channel URLs' do
      captured_queries = []
      http_get = lambda do |uri|
        captured_queries << uri.query
        FakeResponse.new('200', { items: [] }.to_json)
      end

      ChannelFetcher.new('UCAp3b6zIvS8ct4yci-GwxIg', api_key: 'test-key', http_get: http_get).call
      ChannelFetcher.new('https://www.youtube.com/channel/UCAp3b6zIvS8ct4yci-GwxIg', api_key: 'test-key', http_get: http_get).call

      assert_equal 2, captured_queries.size
      captured_queries.each do |query|
        assert_match(/id=UCAp3b6zIvS8ct4yci-GwxIg/, query)
      end
    end

    test 'handles YouTube API error responses cleanly' do
      http_get = lambda do |_uri|
        FakeResponse.new('403', { error: { message: 'Quota exceeded' } }.to_json)
      end

      result = ChannelFetcher.new('@Simpletivity', api_key: 'test-key', http_get: http_get).call

      assert_not result.success?
      assert_match(/Quota exceeded/, result.error)
    end
  end
end
