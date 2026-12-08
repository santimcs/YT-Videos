# frozen_string_literal: true

module ChannelsHelper
  def format_count(value)
    return '—' if value.nil?

    number_with_delimiter(value)
  end

  def format_compact_count(value)
    return '—' if value.nil?

    if value >= 1_000_000
      format('%.1fM', value / 1_000_000.0).sub('.0M', 'M')
    elsif value >= 1_000
      format('%.1fK', value / 1_000.0).sub('.0K', 'K')
    else
      value.to_s
    end
  end

  def status_badge(status)
    content_tag(:span, status.to_s.capitalize, class: "badge badge-status-#{status}")
  end

  def priority_badge(priority)
    content_tag(:span, priority.to_s.capitalize, class: "badge badge-priority-#{priority}")
  end

  def watch_status_badge(status)
    label = status.to_s.tr('_', ' ').capitalize
    content_tag(:span, label, class: "badge badge-watch-#{status}")
  end

  def star_rating_display(stars)
    return content_tag(:span, '—', class: 'metric-sub') if stars.blank?

    filled = '★' * stars.to_i
    empty = '☆' * (5 - stars.to_i)
    content_tag(:span, filled + empty, class: 'star-rating', title: "#{stars} / 5 stars", 'aria-label': "#{stars} out of 5 stars")
  end

  def prompt_type_badge(prompt_type)
    label = prompt_type == 'image' ? 'Image' : 'Text'
    content_tag(:span, label, class: "badge badge-prompt-#{prompt_type}")
  end

  def nav_item_class(active)
    active ? 'nav-link nav-link-active' : 'nav-link'
  end
end
