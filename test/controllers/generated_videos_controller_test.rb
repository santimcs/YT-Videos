# frozen_string_literal: true

require 'csv'
require 'test_helper'

class GeneratedVideosControllerTest < ActionDispatch::IntegrationTest
  setup do
    @channel = Channel.create!(
      handle: '@CreatorOne',
      name: 'Creator One',
      youtube_channel_id: 'UCAp3b6zIvS8ct4yci-GwxIg'
    )
    @category = Category.create!(name: 'Google AI Studio', description: 'Gemini workflows.')
    @video = Video.create!(
      channel: @channel,
      category: @category,
      youtube_video_id: 'tk4Ljz9p-UI',
      title: 'Viral "3D" Video, Step by Step',
      thumbnail_url: 'https://i.ytimg.com/vi/tk4Ljz9p-UI/maxresdefault.jpg',
      watch_status: 'to_watch'
    )
    @generated_video = GeneratedVideo.create!(
      video: @video,
      notes: "Line 1\nLine 2, with comma"
    )
  end

  test 'gets index, show, new with video_id prefill, and edit' do
    get generated_videos_url
    assert_response :success
    assert_includes response.body, 'MP4 - tk4Ljz9p-UI.mp4'
    assert_includes response.body, 'SKILL - tk4Ljz9p-UI.md'

    get generated_video_url(@generated_video)
    assert_response :success
    assert_includes response.body, 'PROMPTS - tk4Ljz9p-UI.html'

    get new_generated_video_url(video_id: @video.id)
    assert_response :success
    assert_includes response.body, 'MP4 - tk4Ljz9p-UI.mp4'
    assert_includes response.body, 'SKILL - tk4Ljz9p-UI.md'
    assert_includes response.body, 'PROMPTS - tk4Ljz9p-UI.html'

    get edit_generated_video_url(@generated_video)
    assert_response :success
  end

  test 'creates, updates, and destroys a generated video' do
    assert_difference('GeneratedVideo.count', 1) do
      post generated_videos_url, params: {
        generated_video: {
          video_id: @video.id,
          mp4_filename: 'MP4 - tk4Ljz9p-UI - v2.mp4',
          skill_filename: 'SKILL - tk4Ljz9p-UI - v2.md',
          prompts_filename: '',
          title: 'Second Take'
        }
      }
    end

    created = GeneratedVideo.find_by!(mp4_filename: 'MP4 - tk4Ljz9p-UI - v2.mp4')
    assert_nil created.prompts_filename
    assert_redirected_to generated_video_url(created)

    patch generated_video_url(created), params: {
      generated_video: {
        mp4_filename: 'MP4 - tk4Ljz9p-UI - final.mp4',
        notes: 'Final export'
      }
    }
    assert_redirected_to generated_video_url(created)
    created.reload
    assert_equal 'MP4 - tk4Ljz9p-UI - final.mp4', created.mp4_filename
    assert_equal 'Final export', created.notes

    assert_difference('GeneratedVideo.count', -1) do
      delete generated_video_url(created)
    end
    assert_redirected_to generated_videos_url
  end

  test 'exports CSV with expected headers and proper escaping' do
    get export_csv_generated_videos_url
    assert_response :success
    assert_equal 'text/csv; charset=utf-8', response.content_type
    assert_includes response.headers['Content-Disposition'], 'mp4_catalog.csv'

    rows = CSV.parse(response.body, headers: true)
    assert_equal 1, rows.size
    assert_equal Exports::GeneratedVideosCsvBuilder::HEADERS, rows.headers

    row = rows[0]
    assert_equal 'MP4 - tk4Ljz9p-UI.mp4', row['mp4_filename']
    assert_equal 'tk4Ljz9p-UI', row['youtube_video_id']
    assert_equal 'Viral "3D" Video, Step by Step', row['youtube_title']
    assert_equal '@CreatorOne', row['channel_handle']
    assert_equal 'Google AI Studio', row['category_name']
    assert_equal 'SKILL - tk4Ljz9p-UI.md', row['skill_filename']
    assert_equal 'PROMPTS - tk4Ljz9p-UI.html', row['prompts_filename']
    assert_equal "Line 1\nLine 2, with comma", row['notes']
  end

  test 'exports standalone MP4 viewer index.html' do
    get export_viewer_generated_videos_url
    assert_response :success
    assert_equal 'text/html; charset=utf-8', response.content_type
    assert_includes response.headers['Content-Disposition'], 'index.html'
    assert_includes response.body, 'parseCsv'
    assert_includes response.body, 'encodeURIComponent'
    assert_includes response.body, 'mp4_catalog.csv'
    assert_includes response.body, 'thumb-video'
    assert_includes response.body, 'normalizeMp4Filename'
    assert_not_includes response.body, 'item.thumbnail_url'
  end

  test 'redirects cleanly when generated video is missing' do
    get generated_video_url(999_999)
    assert_redirected_to generated_videos_url
    assert_equal 'Generated video not found (it may have been deleted).', flash[:alert]
  end
end
