# frozen_string_literal: true

class ApplicationController < ActionController::Base
  rescue_from ActiveRecord::RecordNotFound, with: :handle_record_not_found

  private

  def handle_record_not_found
    respond_to do |format|
      format.html { redirect_to record_not_found_redirect_path, alert: record_not_found_message }
      format.json { render json: { ok: false, error: record_not_found_message }, status: :not_found }
      format.any { head :not_found }
    end
  end

  def record_not_found_redirect_path
    case controller_name
    when 'channels'   then channels_path
    when 'videos'     then videos_path
    when 'prompts'          then prompts_path
    when 'categories'       then categories_path
    when 'generated_videos' then generated_videos_path
    else root_path
    end
  end

  def record_not_found_message
    "#{controller_name.singularize.humanize} not found (it may have been deleted)."
  end
end
