# frozen_string_literal: true

require 'test_helper'

class PromptsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @channel = Channel.create!(handle: '@Simpletivity', name: 'Simpletivity')
    @video = Video.create!(channel: @channel, youtube_video_id: 'tk4Ljz9p-UI', title: 'Add THIS Before Every AI Prompt!')
    @text_prompt = @video.prompts.create!(position: 1, prompt_type: 'text', title: 'Prompt 1', content: 'Basic lawn prompt', timestamp_seconds: 29)
    @image_prompt = @video.prompts.create!(position: 2, prompt_type: 'image', title: 'Image 1', content: 'Basic lawn output', timestamp_seconds: 62)
  end

  test 'gets index and filters by prompt_type' do
    get prompts_url
    assert_response :success
    assert_includes response.body, 'Prompt 1'
    assert_includes response.body, 'Image 1'

    get prompts_url, params: { prompt_type: 'image' }
    assert_response :success
    assert_includes response.body, 'Image 1'
    assert_not_includes response.body, 'Prompt 1'
  end

  test 'creates, views, updates, and destroys a prompt' do
    assert_difference('Prompt.count', 1) do
      post prompts_url, params: {
        prompt: {
          video_id: @video.id,
          position: 3,
          prompt_type: 'text',
          title: 'Prompt 2',
          timestamp_input: '2:07',
          content: 'Ask me 3 to 5 clarifying questions...'
        }
      }
    end

    created = Prompt.find_by!(title: 'Prompt 2')
    assert_redirected_to video_url(@video)
    assert_equal 127, created.timestamp_seconds

    get prompt_url(created)
    assert_response :success

    patch prompt_url(created), params: { prompt: { prompt_type: 'image', title: 'Image 2' } }
    assert_redirected_to video_url(@video)
    assert created.reload.image?

    assert_difference('Prompt.count', -1) do
      delete prompt_url(created)
    end
  end

  test 'redirects cleanly when prompt is missing' do
    get prompt_url(999_999)
    assert_redirected_to prompts_url
    assert_equal 'Prompt not found (it may have been deleted).', flash[:alert]
  end
end
