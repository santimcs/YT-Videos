# frozen_string_literal: true

require 'test_helper'

class VideoTest < ActiveSupport::TestCase
  setup do
    @channel = Channel.create!(
      handle: '@Simpletivity',
      name: 'Simpletivity with Scott Friesen',
      youtube_channel_id: 'UCAp3b6zIvS8ct4yci-GwxIg'
    )
    @category = Category.create!(name: 'Google AI Studio', description: 'Gemini prototyping workspace.')
  end

  test 'extracts video ID from URL and formats duration' do
    video = Video.create!(
      channel: @channel,
      category: @category,
      youtube_video_id: 'https://www.youtube.com/watch?v=tk4Ljz9p-UI&t=6s',
      title: 'Add THIS Before Every AI Prompt!',
      duration_seconds: 376
    )

    assert_equal 'tk4Ljz9p-UI', video.youtube_video_id
    assert_equal 'https://www.youtube.com/watch?v=tk4Ljz9p-UI', video.url
    assert_equal '6:16', video.formatted_duration
    assert_equal 'to_watch', video.watch_status
  end

  test 'enforces unique youtube_video_id and valid watch_status' do
    Video.create!(channel: @channel, youtube_video_id: 'tk4Ljz9p-UI', title: 'First')
    dup = Video.new(channel: @channel, youtube_video_id: 'tk4Ljz9p-UI', title: 'Duplicate', watch_status: 'bad')

    assert_not dup.valid?
    assert_includes dup.errors[:youtube_video_id], 'has already been taken'
    assert dup.errors[:watch_status].any?
  end

  test 'validates stars rating range and supports star filters and sorting' do
    unrated = Video.create!(channel: @channel, youtube_video_id: 'aaaaaaaaaaa', title: 'Unrated')
    three_star = Video.create!(channel: @channel, youtube_video_id: 'bbbbbbbbbbb', title: 'Three', stars: 3)
    five_star = Video.create!(channel: @channel, youtube_video_id: 'ccccccccccc', title: 'Five', stars: 5)

    assert_equal [five_star], Video.by_stars(5).to_a
    assert_equal [unrated], Video.by_stars('unrated').to_a
    assert_equal [five_star, three_star, unrated], Video.sorted_by('stars').to_a

    [0, 6, 3.5].each do |bad_rating|
      invalid = Video.new(channel: @channel, youtube_video_id: 'ddddddddddd', title: 'Bad Rating', stars: bad_rating)
      assert_not invalid.valid?, "Expected stars=#{bad_rating.inspect} to be invalid"
      assert invalid.errors[:stars].any?
    end
  end

  test 'syncs watch_status and watch_completed_at across transitions' do
    video = Video.create!(channel: @channel, youtube_video_id: 'eeeeeeeeeee', title: 'Sync Test', watch_status: 'to_watch')
    assert_nil video.watch_completed_at

    # 1. Changing status -> completed auto-sets watch_completed_at
    video.update!(watch_status: 'completed')
    assert_not_nil video.watch_completed_at
    first_completed_at = video.watch_completed_at

    # 2. Updating stars on a completed video preserves watch_completed_at
    video.update!(stars: 4)
    assert_equal 'completed', video.watch_status
    assert_equal first_completed_at.to_i, video.watch_completed_at.to_i

    # 3. Changing status back -> watching clears watch_completed_at
    video.update!(watch_status: 'watching')
    assert_nil video.watch_completed_at

    # 4. Providing a date while not completed promotes watch_status -> completed and keeps custom date
    custom_date = Time.zone.parse('2026-11-20 00:00:00')
    video.update!(watch_completed_at: custom_date)
    assert_equal 'completed', video.watch_status
    assert_equal custom_date.to_i, video.watch_completed_at.to_i

    # 5. Setting status -> completed with an explicit date preserves that date
    video.update!(watch_status: 'to_watch')
    assert_nil video.watch_completed_at
    explicit_date = Time.zone.parse('2026-10-05 00:00:00')
    video.update!(watch_status: 'completed', watch_completed_at: explicit_date)
    assert_equal 'completed', video.watch_status
    assert_equal explicit_date.to_i, video.watch_completed_at.to_i
  end
end
