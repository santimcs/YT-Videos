# frozen_string_literal: true

require 'fileutils'
require 'securerandom'

class PromptsController < ApplicationController
  ALLOWED_IMAGE_EXTENSIONS = %w[.png .jpg .jpeg .gif .webp].freeze

  before_action :set_prompt, only: %i[show edit update destroy]
  before_action :load_videos, only: %i[index new create edit update]

  def index
    @q = params[:q].to_s.strip
    @video_filter = params[:video_id].to_s.strip
    @type_filter = params[:prompt_type].to_s.strip

    @prompts = Prompt
               .includes(video: :channel)
               .search(@q)
               .by_video(@video_filter)
               .by_type(@type_filter)
               .ordered

    @stats = {
      total: Prompt.count,
      text: Prompt.text_prompts.count,
      image: Prompt.image_prompts.count
    }
  end

  def show; end

  def new
    default_video_id = params[:video_id]
    next_position = if default_video_id.present?
                      (Prompt.where(video_id: default_video_id).maximum(:position) || 0) + 1
                    else
                      1
                    end

    @prompt = Prompt.new(
      video_id: default_video_id,
      prompt_type: Prompt::PROMPT_TYPES.include?(params[:prompt_type]) ? params[:prompt_type] : 'text',
      position: next_position
    )
  end

  def create
    @prompt = Prompt.new(prompt_params)
    handle_image_upload(@prompt)

    if @prompt.errors.empty? && @prompt.save
      redirect_to video_path(@prompt.video), notice: "Prompt '#{@prompt.title}' added."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    @prompt.assign_attributes(prompt_params)
    handle_image_upload(@prompt)

    if @prompt.errors.empty? && @prompt.save
      redirect_to video_path(@prompt.video), notice: "Prompt '#{@prompt.title}' updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    video = @prompt.video
    title = @prompt.title
    @prompt.destroy!
    redirect_back fallback_location: video_path(video), notice: "Prompt '#{title}' permanently deleted."
  end

  private

  def set_prompt
    @prompt = Prompt.find(params[:id])
  end

  def load_videos
    @videos = Video.includes(:channel).order(Arel.sql('COALESCE(published_at, created_at) DESC'))
  end

  def prompt_params
    params.require(:prompt).permit(
      :video_id,
      :position,
      :prompt_type,
      :title,
      :content,
      :image_url,
      :timestamp_input,
      :notes
    )
  end

  def handle_image_upload(prompt)
    uploaded = params.dig(:prompt, :image_file)
    return if uploaded.blank?

    ext = File.extname(uploaded.original_filename.to_s).downcase
    unless ALLOWED_IMAGE_EXTENSIONS.include?(ext)
      prompt.errors.add(:image_url, "uploaded file must be one of: #{ALLOWED_IMAGE_EXTENSIONS.join(', ')}")
      return
    end

    upload_dir = Rails.root.join('public', 'uploads', 'prompts')
    FileUtils.mkdir_p(upload_dir)
    filename = "#{Time.now.utc.strftime('%Y%m%d%H%M%S')}-#{SecureRandom.hex(6)}#{ext}"
    File.binwrite(upload_dir.join(filename), uploaded.read)

    prompt.image_url = "/uploads/prompts/#{filename}"
  end
end
