# frozen_string_literal: true

require 'test_helper'

class ChannelTest < ActiveSupport::TestCase
  test 'normalizes handle and auto-builds url' do
    channel = Channel.create!(handle: 'Simpletivity', name: 'Simpletivity')

    assert_equal '@Simpletivity', channel.handle
    assert_equal 'https://www.youtube.com/@Simpletivity', channel.url
    assert_equal 'active', channel.status
    assert_equal 'medium', channel.priority
  end

  test 'extracts handle when a full youtube url is pasted into handle' do
    channel = Channel.create!(
      handle: 'https://www.youtube.com/@Simpletivity',
      name: 'Simpletivity'
    )

    assert_equal '@Simpletivity', channel.handle
    assert_equal 'https://www.youtube.com/@Simpletivity', channel.url
  end

  test 'enforces case-insensitive handle uniqueness' do
    Channel.create!(handle: '@Simpletivity', name: 'Simpletivity')
    duplicate = Channel.new(handle: '@simpletivity', name: 'Duplicate')

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:handle], 'has already been taken'
  end

  test 'validates counts, status, and priority' do
    channel = Channel.new(
      handle: '@TestChannel',
      name: 'Test',
      status: 'unknown',
      priority: 'urgent',
      subscriber_count: -5,
      video_count: -1
    )

    assert_not channel.valid?
    assert channel.errors[:status].any?
    assert channel.errors[:priority].any?
    assert channel.errors[:subscriber_count].any?
    assert channel.errors[:video_count].any?
  end

  test 'toggle_archive! switches between archived and active' do
    channel = Channel.create!(handle: '@Simpletivity', name: 'Simpletivity')
    assert channel.active?

    channel.toggle_archive!
    assert channel.archived?

    channel.toggle_archive!
    assert channel.active?
  end

  test 'sync_from_youtube! updates youtube metadata while preserving personal fields' do
    channel = Channel.create!(
      handle: '@Simpletivity',
      name: 'Old Name',
      priority: 'high',
      status: 'paused',
      subscriber_count: 100,
      video_count: 10
    )

    fake_result = Youtube::ChannelFetcher::Result.new(
      success: true,
      data: {
        youtube_channel_id: 'UCAp3b6zIvS8ct4yci-GwxIg',
        handle: '@simpletivity',
        name: 'Simpletivity with Scott Friesen',
        url: 'https://www.youtube.com/@simpletivity',
        description: 'Updated channel description',
        subscriber_count: 412_000,
        video_count: 778,
        last_synced_at: Time.current
      }
    )

    fake_fetcher = Object.new
    fake_fetcher.define_singleton_method(:call) { |_identifier| fake_result }

    result = channel.sync_from_youtube!(fetcher: fake_fetcher)
    assert result.success?

    channel.reload
    assert_equal 'Simpletivity with Scott Friesen', channel.name
    assert_equal 'UCAp3b6zIvS8ct4yci-GwxIg', channel.youtube_channel_id
    assert_equal 412_000, channel.subscriber_count
    assert_equal 778, channel.video_count
    assert_equal 'Updated channel description', channel.description
    assert_not_nil channel.last_synced_at

    # Personal fields & preferred handle casing remain intact
    assert_equal '@Simpletivity', channel.handle
    assert_equal 'high', channel.priority
    assert_equal 'paused', channel.status
  end

  test 'search, filter, and sort scopes work together' do
    c1 = Channel.create!(handle: '@Simpletivity', name: 'Simpletivity', priority: 'high', subscriber_count: 412_000, video_count: 778)
    c2 = Channel.create!(handle: '@RubyConf', name: 'RubyConf', priority: 'low', subscriber_count: 50_000, video_count: 900, status: 'archived')

    assert_equal [c1], Channel.search('simpletivity').to_a
    assert_equal [c1], Channel.by_status('active').to_a
    assert_equal [c2], Channel.by_status('archived').to_a
    assert_equal [c1, c2], Channel.sorted_by('subscribers').to_a
    assert_equal [c2, c1], Channel.sorted_by('videos').to_a
    assert_equal [c1, c2], Channel.sorted_by('priority').to_a
  end
end
