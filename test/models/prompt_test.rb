# frozen_string_literal: true

require 'test_helper'

class PromptTest < ActiveSupport::TestCase
  setup do
    @channel = Channel.create!(handle: '@Simpletivity', name: 'Simpletivity')
    @video = Video.create!(channel: @channel, youtube_video_id: 'tk4Ljz9p-UI', title: 'Prompt Video')
  end

  test 'supports text and image prompt_types and timestamp parsing' do
    p1 = Prompt.create!(
      video: @video,
      prompt_type: 'text',
      position: 1,
      title: 'Prompt 1',
      timestamp_input: '0:29',
      content: 'Create an illustrated image...'
    )

    p2 = Prompt.create!(
      video: @video,
      prompt_type: 'image',
      position: 2,
      title: 'Image 1',
      timestamp_input: '1:02',
      image_url: '/uploads/prompts/sample.png'
    )

    assert p1.text?
    assert_equal 29, p1.timestamp_seconds
    assert_equal '0:29', p1.formatted_timestamp
    assert_equal 'https://www.youtube.com/watch?v=tk4Ljz9p-UI&t=29s', p1.youtube_timestamp_url

    assert p2.image?
    assert_equal 62, p2.timestamp_seconds
    assert_equal [p1], Prompt.text_prompts.to_a
    assert_equal [p2], Prompt.image_prompts.to_a
  end

  test 'rejects invalid prompt_type and invalid timestamp format' do
    bad = Prompt.new(video: @video, prompt_type: 'audio', title: 'Bad', timestamp_input: 'abc')
    assert_not bad.valid?
    assert bad.errors[:prompt_type].any?
    assert bad.errors[:timestamp_seconds].any?
  end
end
