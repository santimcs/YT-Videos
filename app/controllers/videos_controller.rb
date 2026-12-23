# frozen_string_literal: true

class VideosController < ApplicationController
  before_action :set_video, only: %i[show edit update destroy sync prompts_html]
  before_action :load_select_options, only: %i[index new create edit update]

  def index
    @q = params[:q].to_s.strip
    @channel_filter = params[:channel_id].to_s.strip
    @category_filter = params[:category_id].to_s.strip
    @watch_status_filter = params[:watch_status].to_s.strip
    @stars_filter = params[:stars].to_s.strip
    @sort = params[:sort].presence || 'published'

    @videos = Video
              .includes(:channel, :category, :prompts)
              .search(@q)
              .by_channel(@channel_filter)
              .by_category(@category_filter)
              .by_watch_status(@watch_status_filter)
              .by_stars(@stars_filter)
              .sorted_by(@sort)

    @stats = {
      total: Video.count,
      completed: Video.where(watch_status: 'completed').count,
      prompts_total: Prompt.count,
      text_prompts: Prompt.text_prompts.count,
      image_prompts: Prompt.image_prompts.count
    }
  end

  def show
    @prompts = @video.prompts
    @generated_videos = @video.generated_videos.order(created_at: :desc, id: :desc)
  end

  def new
    @video = Video.new(
      channel_id: params[:channel_id],
      category_id: params[:category_id],
      watch_status: 'to_watch'
    )
  end

  def create
    @video = Video.new(video_params)
    sync_note = nil

    if should_auto_fetch?(@video)
      if Youtube::ChannelFetcher.configured?
        identifier = @video.youtube_video_id.presence || @video.url
        result = Youtube::VideoFetcher.call(identifier)
        if result.success?
          @video.apply_youtube_data(result.data, overwrite: false)
          sync_note = 'Synced video metadata from YouTube Data API v3.'
        else
          sync_note = "YouTube lookup skipped (#{result.error})."
        end
      else
        sync_note = 'YouTube API key not configured; saved using manual entry.'
      end
    end

    if @video.save
      notice = "Video '#{@video.title}' created."
      notice = "#{notice} #{sync_note}" if sync_note.present?
      redirect_to @video, notice: notice
    else
      flash.now[:alert] = sync_note if sync_note.present?
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @video.update(video_params)
      redirect_to @video, notice: "Video '#{@video.title}' updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    title = @video.title
    @video.destroy!
    redirect_to videos_path, notice: "Video '#{title}' permanently deleted."
  end

  def sync
    result = @video.sync_from_youtube!
    if result.success?
      redirect_back fallback_location: video_path(@video),
                    notice: "Synced '#{@video.title}' from YouTube (#{helpers.number_with_delimiter(@video.view_count || 0)} views)."
    else
      redirect_back fallback_location: video_path(@video),
                    alert: "Could not sync video: #{result.error}"
    end
  end

  def prompts_html
    html = Exports::VideoPromptsHtmlBuilder.call(@video)
    disposition = params[:disposition] == 'inline' ? 'inline' : 'attachment'
    send_data html,
              filename: GeneratedVideo.default_prompts_filename(@video.youtube_video_id),
              type: 'text/html; charset=utf-8',
              disposition: disposition
  end

  def lookup
    identifier = params[:identifier].to_s.strip
    result = Youtube::VideoFetcher.call(identifier)

    if result.success?
      data = result.data.dup
      if data[:youtube_channel_id].present?
        matched_channel = Channel.find_by(youtube_channel_id: data[:youtube_channel_id])
        data[:matched_channel_id] = matched_channel&.id
      end
      render json: { ok: true, data: data }, status: :ok
    else
      render json: { ok: false, error: result.error }, status: :unprocessable_entity
    end
  end

  private

  def set_video
    @video = Video.find(params[:id])
  end

  def load_select_options
    @channels = Channel.order(Arel.sql('LOWER(name) ASC'))
    @categories = Category.ordered
  end

  def video_params
    params.require(:video).permit(
      :channel_id,
      :category_id,
      :youtube_video_id,
      :title,
      :url,
      :thumbnail_url,
      :description,
      :published_at,
      :duration_seconds,
      :view_count,
      :like_count,
      :comment_count,
      :watch_status,
      :stars,
      :watch_completed_at
    )
  end

  def should_auto_fetch?(video)
    return false if params[:auto_fetch] == '0'
    return false if video.youtube_video_id.blank? && video.url.blank?

    video.title.blank? || video.duration_seconds.nil? || video.view_count.nil? || video.thumbnail_url.blank?
  end
end
