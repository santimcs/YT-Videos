# frozen_string_literal: true

require 'test_helper'

class ChannelsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @channel = Channel.create!(
      handle: '@Simpletivity',
      name: 'Simpletivity with Scott Friesen',
      youtube_channel_id: 'UCAp3b6zIvS8ct4yci-GwxIg',
      priority: 'high',
      status: 'active',
      subscriber_count: 412_000,
      video_count: 778
    )
  end

  test 'gets index with channels and supports search and filters' do
    get channels_url
    assert_response :success
    assert_includes response.body, '@Simpletivity'
    assert_includes response.body, 'Simpletivity with Scott Friesen'

    get channels_url, params: { q: 'Simpletivity', status: 'active', sort: 'subscribers' }
    assert_response :success
    assert_includes response.body, '@Simpletivity'

    get channels_url, params: { status: 'archived' }
    assert_response :success
    assert_includes response.body, 'No channels match your filters'
  end

  test 'gets show, new, and edit' do
    get channel_url(@channel)
    assert_response :success
    assert_includes response.body, 'UCAp3b6zIvS8ct4yci-GwxIg'

    get new_channel_url
    assert_response :success

    get edit_channel_url(@channel)
    assert_response :success
  end

  test 'creates a channel manually when auto_fetch is off' do
    assert_difference('Channel.count', 1) do
      post channels_url, params: {
        auto_fetch: '0',
        channel: {
          handle: 'GoRails',
          name: 'GoRails',
          priority: 'high',
          subscriber_count: 95_000,
          video_count: 450
        }
      }
    end

    created = Channel.find_by!(handle: '@GoRails')
    assert_redirected_to channel_url(created)
    assert_equal 'https://www.youtube.com/@GoRails', created.url
  end

  test 'updates a channel' do
    patch channel_url(@channel), params: {
      channel: {
        description: 'Updated description for discussion',
        priority: 'medium'
      }
    }

    assert_redirected_to channel_url(@channel)
    @channel.reload
    assert_equal 'Updated description for discussion', @channel.description
    assert_equal 'medium', @channel.priority
  end

  test 'toggles archive status' do
    patch toggle_archive_channel_url(@channel)
    assert_redirected_to channels_url
    assert @channel.reload.archived?

    patch toggle_archive_channel_url(@channel)
    assert @channel.reload.active?
  end

  test 'destroys a channel' do
    assert_difference('Channel.count', -1) do
      delete channel_url(@channel)
    end
    assert_redirected_to channels_url
  end

  test 'syncs a channel using Youtube::ChannelFetcher' do
    fake_result = Youtube::ChannelFetcher::Result.new(
      success: true,
      data: {
        youtube_channel_id: 'UCAp3b6zIvS8ct4yci-GwxIg',
        handle: '@simpletivity',
        name: 'Simpletivity Updated',
        url: 'https://www.youtube.com/@simpletivity',
        description: 'Fresh description',
        subscriber_count: 420_000,
        video_count: 785,
        last_synced_at: Time.current
      }
    )

    Youtube::ChannelFetcher.stub(:call, fake_result) do
      post sync_channel_url(@channel)
    end

    assert_redirected_to channel_url(@channel)
    @channel.reload
    assert_equal 'Simpletivity Updated', @channel.name
    assert_equal 420_000, @channel.subscriber_count
    assert_equal 785, @channel.video_count
    assert_equal 'high', @channel.priority
  end

  test 'lookup endpoint returns JSON payload' do
    fake_result = Youtube::ChannelFetcher::Result.new(
      success: true,
      data: { handle: '@simpletivity', name: 'Simpletivity with Scott Friesen', subscriber_count: 412_000 }
    )

    Youtube::ChannelFetcher.stub(:call, fake_result) do
      post lookup_channels_url, params: { identifier: '@Simpletivity' }, as: :json
    end

    assert_response :success
    json = JSON.parse(response.body)
    assert_equal true, json['ok']
    assert_equal 412_000, json.dig('data', 'subscriber_count')
  end
end
