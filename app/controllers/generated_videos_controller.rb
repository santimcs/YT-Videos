# frozen_string_literal: true

class GeneratedVideosController < ApplicationController
  before_action :set_generated_video, only: %i[show edit update destroy]
  before_action :load_videos, only: %i[index new create edit update]

  def index
    @q = params[:q].to_s.strip
    @video_filter = params[:video_id].to_s.strip
    @sort = params[:sort].presence || 'recent'

    @generated_videos = filtered_scope

    @stats = {
      total: GeneratedVideo.count,
      videos_covered: GeneratedVideo.distinct.count(:video_id),
      with_prompts_file: GeneratedVideo.where.not(prompts_filename: [nil, '']).count
    }
  end

  def show; end

  def new
    @generated_video = GeneratedVideo.new(video_id: params[:video_id])
    prefill_defaults_from_video(@generated_video)
  end

  def create
    @generated_video = GeneratedVideo.new(generated_video_params)

    if @generated_video.save
      redirect_to @generated_video, notice: "MP4 entry '#{@generated_video.mp4_filename}' created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @generated_video.update(generated_video_params)
      redirect_to @generated_video, notice: "MP4 entry '#{@generated_video.mp4_filename}' updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    filename = @generated_video.mp4_filename
    @generated_video.destroy!
    redirect_to generated_videos_path, notice: "MP4 entry '#{filename}' permanently deleted."
  end

  def export_csv
    @q = params[:q].to_s.strip
    @video_filter = params[:video_id].to_s.strip
    @sort = params[:sort].presence || 'recent'

    csv_data = Exports::GeneratedVideosCsvBuilder.call(filtered_scope)
    send_data csv_data,
              filename: 'mp4_catalog.csv',
              type: 'text/csv; charset=utf-8',
              disposition: 'attachment'
  end

  def export_viewer
    viewer_path = Rails.root.join('public', 'mp4-viewer', 'index.html')
    send_data File.binread(viewer_path),
              filename: 'index.html',
              type: 'text/html; charset=utf-8',
              disposition: 'attachment'
  end

  private

  def set_generated_video
    @generated_video = GeneratedVideo.includes(video: %i[channel category]).find(params[:id])
  end

  def load_videos
    @videos = Video.includes(:channel).order(Arel.sql('COALESCE(published_at, created_at) DESC'))
  end

  def filtered_scope
    GeneratedVideo
      .includes(video: %i[channel category])
      .search(@q)
      .by_video(@video_filter)
      .sorted_by(@sort)
  end

  def prefill_defaults_from_video(record)
    return if record.video.blank?

    yt_id = record.video.youtube_video_id
    record.mp4_filename = GeneratedVideo.default_mp4_filename(yt_id) if record.mp4_filename.blank?
    record.skill_filename = GeneratedVideo.default_skill_filename(yt_id) if record.skill_filename.blank?
    record.prompts_filename = GeneratedVideo.default_prompts_filename(yt_id) if record.prompts_filename.nil?
  end

  def generated_video_params
    params.require(:generated_video).permit(
      :video_id,
      :mp4_filename,
      :skill_filename,
      :prompts_filename,
      :title,
      :notes
    )
  end
end
