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

  test 'show renders Copy button before Edit on prompt cards with content' do
    @video.prompts.create!(position: 3, prompt_type: 'image', title: 'Screenshot Only', content: nil)

    get video_url(@video)
    assert_response :success

    cards = css_select('.prompt-card')
    assert_equal 3, cards.size

    cards.first(2).each do |card|
      actions = card.at_css('.row-actions')
      action_elements = actions.element_children
      copy_btn = action_elements[0]
      edit_link = action_elements[1]

      assert_equal 'button', copy_btn.name
      assert_includes copy_btn['class'], 'js-copy-prompt'
      assert_equal 'Copy', copy_btn.text.strip
      assert_equal 'a', edit_link.name
      assert_equal 'Edit', edit_link.text.strip

      target_id = copy_btn['data-copy-target']
      assert_match(/\Aprompt-content-\d+\z/, target_id)
      assert card.at_css("##{target_id}").present?
    end

    third_actions = cards[2].at_css('.row-actions')
    assert_nil third_actions.at_css('.js-copy-prompt')
    assert_equal 'Edit', third_actions.at_css('a').text.strip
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

  test 'updates stars and watch_completed_at and renders, filters, and sorts on index and show' do
    other = Video.create!(
      channel: @channel,
      category: @category,
      youtube_video_id: 'dQw4w9WgXcQ',
      title: 'Unrated Draft',
      watch_status: 'to_watch'
    )

    patch video_url(@video), params: {
      video: {
        stars: 5,
        watch_status: 'completed',
        watch_completed_at: '2026-12-01'
      }
    }
    assert_redirected_to video_url(@video)
    @video.reload
    assert_equal 5, @video.stars
    assert_equal '2026-12-01', @video.watch_completed_at.strftime('%Y-%m-%d')

    get video_url(@video)
    assert_response :success
    assert_includes response.body, '★★★★★'
    assert_includes response.body, '2026-12-01'

    get videos_url, params: { stars: '5', sort: 'stars' }
    assert_response :success
    assert_includes response.body, @video.title
    assert_not_includes response.body, other.title
    assert_includes response.body, '★★★★★'
    assert_includes response.body, '2026-12-01'
  end

  test 'redirects cleanly when video is missing' do
    get video_url(999_999)
    assert_redirected_to videos_url
    assert_equal 'Video not found (it may have been deleted).', flash[:alert]
  end

  test 'exports self-contained prompts HTML with safely escaped script tags' do
    @video.prompts.create!(
      position: 3,
      prompt_type: 'text',
      title: 'Escape Test',
      content: 'Try </script><script>alert(1)</script> inside prompt'
    )

    get prompts_html_video_url(@video)
    assert_response :success
    assert_equal 'text/html; charset=utf-8', response.content_type
    assert_includes response.headers['Content-Disposition'], 'PROMPTS - tk4Ljz9p-UI.html'
    assert_includes response.body, '<style>'
    assert_includes response.body, '<script id="prompts-data" type="application/json">'
    assert_includes response.body, 'Save Updated HTML'
    assert_includes response.body, 'Prompt 1'
    assert_includes response.body, 'Image 1'
    assert_not_includes response.body, '</script><script>alert(1)</script>'
    assert_includes response.body, '<\/script><script>alert(1)<\/script>'
  end
end
