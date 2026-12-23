# frozen_string_literal: true

require 'test_helper'

class GeneratedVideoTest < ActiveSupport::TestCase
  setup do
    @channel = Channel.create!(
      handle: '@TestChan',
      name: 'Test Channel',
      youtube_channel_id: 'UC1234567890abcdefghij'
    )
    @category = Category.create!(name: 'Antigravity', description: 'AI coding workflows.')
    @video = Video.create!(
      channel: @channel,
      category: @category,
      youtube_video_id: 'abcdefghijk',
      title: 'How to Build 3D Shorts',
      watch_status: 'to_watch'
    )
  end

  test 'applies default filenames from video youtube_video_id' do
    gv = GeneratedVideo.create!(video: @video)

    assert_equal 'MP4 - abcdefghijk.mp4', gv.mp4_filename
    assert_equal 'SKILL - abcdefghijk.md', gv.skill_filename
    assert_equal 'PROMPTS - abcdefghijk.html', gv.prompts_filename
    assert_equal 'How to Build 3D Shorts', gv.display_title
  end

  test 'allows overriding defaults and clearing optional prompts_filename' do
    gv = GeneratedVideo.create!(
      video: @video,
      mp4_filename: 'Custom Render.mp4',
      skill_filename: 'CUSTOM-SKILL.md',
      prompts_filename: '',
      title: 'My Custom Title',
      notes: 'Tweaked camera pacing'
    )

    assert_equal 'Custom Render.mp4', gv.mp4_filename
    assert_equal 'CUSTOM-SKILL.md', gv.skill_filename
    assert_nil gv.prompts_filename
    assert_equal 'My Custom Title', gv.display_title
  end

  test 'enforces case-insensitive uniqueness on mp4_filename while allowing shared video and skill_filename' do
    first = GeneratedVideo.create!(video: @video)

    duplicate = GeneratedVideo.new(
      video: @video,
      mp4_filename: 'mp4 - abcdefghijk.mp4',
      skill_filename: first.skill_filename
    )
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:mp4_filename], 'has already been taken'

    second = GeneratedVideo.new(
      video: @video,
      mp4_filename: 'MP4 - abcdefghijk - v2.mp4',
      skill_filename: first.skill_filename
    )
    assert second.valid?
    assert second.save
  end

  test 'appends .mp4 extension when omitted while preserving explicit extensions' do
    no_ext = GeneratedVideo.create!(video: @video, mp4_filename: 'Mona Lisa')
    assert_equal 'Mona Lisa.mp4', no_ext.mp4_filename

    with_mov = GeneratedVideo.create!(video: @video, mp4_filename: 'Clip One.mov')
    assert_equal 'Clip One.mov', with_mov.mp4_filename

    with_mp4 = GeneratedVideo.create!(video: @video, mp4_filename: 'Clip Two.mp4')
    assert_equal 'Clip Two.mp4', with_mp4.mp4_filename
  end

  test 'supports search, by_video, and sorted_by scopes' do
    other_video = Video.create!(
      channel: @channel,
      youtube_video_id: '12345678901',
      title: 'Retro Pixel Tutorial',
      watch_status: 'to_watch'
    )

    gv1 = GeneratedVideo.create!(video: @video, mp4_filename: 'Zebra - abcdefghijk.mp4', skill_filename: 'B.md', title: 'Zeta')
    gv2 = GeneratedVideo.create!(video: other_video, mp4_filename: 'Alpha - 12345678901.mp4', skill_filename: 'A.md', title: 'Alpha', notes: 'pixel art render')

    assert_equal [gv2], GeneratedVideo.search('pixel art').to_a
    assert_equal [gv1], GeneratedVideo.search('abcdefghijk').to_a
    assert_equal [gv1], GeneratedVideo.by_video(@video.id).to_a
    assert_equal [gv2, gv1], GeneratedVideo.sorted_by('mp4').to_a
    assert_equal [gv2, gv1], GeneratedVideo.sorted_by('skill').to_a
    assert_equal [gv2, gv1], GeneratedVideo.sorted_by('title').to_a
  end
end
