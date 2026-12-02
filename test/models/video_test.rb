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
end
