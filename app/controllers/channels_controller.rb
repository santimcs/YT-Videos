# frozen_string_literal: true

class ChannelsController < ApplicationController
  before_action :set_channel, only: %i[show edit update destroy sync toggle_archive]

  def index
    @q = params[:q].to_s.strip
    @status_filter = params[:status].to_s.strip
    @sort = params[:sort].presence || 'priority'

    @channels = Channel
                .search(@q)
                .by_status(@status_filter)
                .sorted_by(@sort)

    @stats = {
      total: Channel.count,
      active: Channel.active.count,
      paused: Channel.paused.count,
      archived: Channel.archived.count,
      high_priority: Channel.where(priority: 'high').count,
      subscribers: Channel.sum('COALESCE(subscriber_count, 0)'),
      videos: Channel.sum('COALESCE(video_count, 0)')
    }
  end

  def show
    @video_filter = %w[all not_completed completed].include?(params[:video_filter]) ? params[:video_filter] : 'all'
    @total_videos_count = @channel.videos.count

    videos = @channel.videos.includes(:prompts).sorted_by('published')
    @videos = case @video_filter
              when 'not_completed'
                videos.where.not(watch_status: 'completed')
              when 'completed'
                videos.where(watch_status: 'completed')
              else
                videos
              end
  end

  def new
    @channel = Channel.new(status: 'active', priority: 'medium')
  end

  def create
    @channel = Channel.new(channel_params)
    sync_note = nil

    if should_auto_fetch?(@channel)
      if Youtube::ChannelFetcher.configured?
        identifier = @channel.youtube_channel_id.presence || @channel.handle
        result = Youtube::ChannelFetcher.call(identifier)
        if result.success?
          @channel.apply_youtube_data(result.data, overwrite: false)
          sync_note = 'Synced metadata from YouTube Data API v3.'
        else
          sync_note = "YouTube lookup skipped (#{result.error})."
        end
      else
        sync_note = 'YouTube API key not configured; saved using manual entry.'
      end
    end

    if @channel.save
      notice = "Channel #{@channel.handle} created."
      notice = "#{notice} #{sync_note}" if sync_note.present?
      redirect_to @channel, notice: notice
    else
      flash.now[:alert] = sync_note if sync_note.present?
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @channel.update(channel_params)
      redirect_to @channel, notice: "Channel #{@channel.handle} updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    handle = @channel.handle
    @channel.destroy!
    redirect_to channels_path, notice: "Channel #{handle} permanently deleted."
  end

  def sync
    result = @channel.sync_from_youtube!
    if result.success?
      redirect_back fallback_location: channel_path(@channel),
                    notice: "Synced #{@channel.handle} from YouTube (#{helpers.number_with_delimiter(@channel.subscriber_count || 0)} subscribers, #{helpers.number_with_delimiter(@channel.video_count || 0)} videos)."
    else
      redirect_back fallback_location: channel_path(@channel),
                    alert: "Could not sync #{@channel.handle}: #{result.error}"
    end
  end

  def toggle_archive
    @channel.toggle_archive!
    action_word = @channel.archived? ? 'archived' : 'restored to active'
    redirect_back fallback_location: channels_path,
                  notice: "Channel #{@channel.handle} #{action_word}."
  end

  def lookup
    identifier = params[:identifier].to_s.strip
    result = Youtube::ChannelFetcher.call(identifier)

    if result.success?
      render json: { ok: true, data: result.data }, status: :ok
    else
      render json: { ok: false, error: result.error }, status: :unprocessable_entity
    end
  end

  private

  def set_channel
    @channel = Channel.find(params[:id])
  end

  def channel_params
    params.require(:channel).permit(
      :handle,
      :name,
      :url,
      :youtube_channel_id,
      :description,
      :status,
      :priority,
      :subscriber_count,
      :video_count
    )
  end

  def should_auto_fetch?(channel)
    return false if params[:auto_fetch] == '0'
    return false if channel.handle.blank? && channel.youtube_channel_id.blank?

    channel.name.blank? ||
      channel.youtube_channel_id.blank? ||
      channel.subscriber_count.nil? ||
      channel.video_count.nil? ||
      channel.description.blank?
  end
end
