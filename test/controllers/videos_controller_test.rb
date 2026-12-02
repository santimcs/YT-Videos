# frozen_string_literal: true

require 'test_helper'

class VideosControllerTest < ActionDispatch::IntegrationTest
  setup do
    @channel = Channel.create!(
      handle: '@Simpletivity',
      name: 'Simpletivity with Scott Friesen',
      youtube_channel_id: 'UCAp3b6zIvS8ct4yci-GwxIg'
    )
    @category = Category.create!(name: 'Google AI Studio', description: 'Gemini prototyping.')
    @video = Video.create!(
      channel: @channel,
      category: @category,
      youtube_video_id: 'tk4Ljz9p-UI',
      title: 'Add THIS Before Every AI Prompt!',
      duration_seconds: 376,
      view_count: 506_000,
      watch_status: 'completed'
    )
    @video.prompts.create!(position: 1, prompt_type: 'text', title: 'Prompt 1', content: 'Basic lawn prompt', timestamp_seconds: 29)
    @video.prompts.create!(position: 2, prompt_type: 'image', title: 'Image 1', content: 'Basic lawn output', timestamp_seconds: 62)
  end

  test 'gets index, show, new, and edit' do
    get videos_url
    assert_response :success
    assert_includes response.body, 'Add THIS Before Every AI Prompt!'

    get video_url(@video)
    assert_response :success
    assert_includes response.body, 'Prompt 1'
    assert_includes response.body, 'Image 1'

    get new_video_url
    assert_response :success

    get edit_video_url(@video)
    assert_response :success
  end

  test 'creates, updates, and destroys a video' do
    assert_difference('Video.count', 1) do
      post videos_url, params: {
        auto_fetch: '0',
        video: {
          channel_id: @channel.id,
          category_id: @category.id,
          youtube_video_id: 'dQw4w9WgXcQ',
          title: 'Second Video',
          watch_status: 'to_watch'
        }
      }
    end

    created = Video.find_by!(youtube_video_id: 'dQw4w9WgXcQ')
    assert_redirected_to video_url(created)

    patch video_url(created), params: { video: { watch_status: 'watching' } }
    assert_redirected_to video_url(created)
    assert_equal 'watching', created.reload.watch_status

    assert_difference('Video.count', -1) do
      delete video_url(created)
    end
    assert_redirected_to videos_url
  end

  test 'lookup endpoint returns matched channel id' do
    fake_result = Youtube::VideoFetcher::Result.new(
      success: true,
      data: {
        youtube_video_id: 'tk4Ljz9p-UI',
        youtube_channel_id: 'UCAp3b6zIvS8ct4yci-GwxIg',
        title: 'Add THIS Before Every AI Prompt!',
        view_count: 506_072
      }
    )

    Youtube::VideoFetcher.stub(:call, fake_result) do
      post lookup_videos_url, params: { identifier: 'tk4Ljz9p-UI' }, as: :json
    end

    assert_response :success
    json = JSON.parse(response.body)
    assert_equal true, json['ok']
    assert_equal @channel.id, json.dig('data', 'matched_channel_id')
  end
end
