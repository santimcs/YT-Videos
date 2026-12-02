# frozen_string_literal: true

puts 'Seeding YT-Videos Channel master...'

simpletivity = Channel.where('LOWER(handle) = ?', '@simpletivity').first_or_initialize
simpletivity.handle = '@Simpletivity' if simpletivity.new_record?
simpletivity.priority ||= 'high'
simpletivity.status ||= 'active'

if Youtube::ChannelFetcher.configured?
  result = Youtube::ChannelFetcher.call('@Simpletivity')
  if result.success?
    simpletivity.apply_youtube_data(result.data, overwrite: true)
    # Keep preferred @Simpletivity handle capitalization while preserving live URL/ID/stats
    simpletivity.handle = '@Simpletivity'
    simpletivity.save!
    puts "Synced @Simpletivity live from YouTube: #{simpletivity.name} (#{simpletivity.subscriber_count} subscribers, #{simpletivity.video_count} videos)"
  else
    puts "YouTube API sync warning (#{result.error}); falling back to starter metadata."
    simpletivity.name = simpletivity.name.presence || 'Simpletivity'
    simpletivity.description = simpletivity.description.presence || 'Practical productivity tips and simple ways to use tools like Google Workspace and AI.'
    simpletivity.save!
  end
else
  simpletivity.name = simpletivity.name.presence || 'Simpletivity'
  simpletivity.description = simpletivity.description.presence || 'Practical productivity tips and simple ways to use tools like Google Workspace and AI.'
  simpletivity.save!
  puts 'Seeded @Simpletivity with starter metadata (set YOUTUBE_DEVELOPER_KEY in .env and click Sync to fetch live stats).'
end

puts 'Seeding YT-Videos Category master...'

[
  {
    name: 'Google AI Studio',
    description: "Google's web-based prototyping environment for building, testing, and iterating with Gemini models, prompts, multimodal inputs, structured outputs, and API keys for developers and creators."
  },
  {
    name: 'Antigravity',
    description: "Google's agentic AI development platform and IDE for orchestrating autonomous coding workflows, tools, plugins, browser automation, and multi-agent tasks across local workspaces and projects."
  }
].each do |attrs|
  category = Category.where('LOWER(name) = ?', attrs[:name].downcase).first_or_initialize
  category.name = attrs[:name]
  category.description = attrs[:description] if category.description.blank?
  category.save!
  puts "Seeded Category: #{category.name} (#{category.description_word_count} words)"
end

puts 'Seeding YT-Videos Video & Prompts for tk4Ljz9p-UI...'

video = Video.find_or_initialize_by(youtube_video_id: 'tk4Ljz9p-UI')
video.channel ||= simpletivity
video.watch_status ||= 'completed'

if Youtube::ChannelFetcher.configured?
  video_result = Youtube::VideoFetcher.call('tk4Ljz9p-UI')
  if video_result.success?
    video.apply_youtube_data(video_result.data, overwrite: true)
    video.channel ||= simpletivity
    video.save!
    puts "Synced Video live from YouTube: #{video.title} (#{video.formatted_duration}, #{video.view_count} views)"
  else
    puts "YouTube Video sync warning (#{video_result.error}); using starter metadata."
    video.title = video.title.presence || 'Add THIS Before Every AI Prompt! (Gemini, ChatGPT, Claude)'
    video.url = video.url.presence || 'https://www.youtube.com/watch?v=tk4Ljz9p-UI'
    video.duration_seconds ||= 376
    video.save!
  end
else
  video.title = video.title.presence || 'Add THIS Before Every AI Prompt! (Gemini, ChatGPT, Claude)'
  video.url = video.url.presence || 'https://www.youtube.com/watch?v=tk4Ljz9p-UI'
  video.duration_seconds ||= 376
  video.save!
  puts "Seeded Video: #{video.title}"
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Prompt 1: Basic Lawn Comparison',
    timestamp_seconds: 29,
    content: 'Create an illustrated image comparing a messy uncut lawn on the left with a perfect looking grass lawn on the right.',
    notes: 'Baseline prompt entered into Google Gemini without the clarifying-question instruction.'
  },
  {
    position: 2,
    prompt_type: 'image',
    title: 'Image 1: Basic Prompt Output',
    timestamp_seconds: 62,
    content: 'Split-screen Gemini image generated from Prompt 1 showing two completely different houses and yards with unwanted text headers ("MESSY, UNCUT LAWN" and "PERFECT, WELL-MAINTAINED LAWN").',
    notes: 'Demonstrates how broad prompts produce inconsistent compositions and unwanted text overlays. Attach a screenshot via Edit anytime.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Prompt 2: Enhanced Prompt + Clarifying Questions',
    timestamp_seconds: 127,
    content: <<~TEXT.strip,
      Create an illustrated image comparing a messy uncut lawn on the left with a perfect looking grass lawn on the right.

      Ask me 3 to 5 clarifying questions so you are 99% certain of what I want you to do.

      Follow-up answers (at 5:04):
      1. before and after
      2. modern
      3. focus on the lawn
      4. bright and sunny
      5. no text or words
    TEXT
    notes: 'Appends the reusable Text Blaze snippet (/a): "Ask me 3 to 5 clarifying questions so you are 99% certain of what I want you to do." Applicable to both text and image prompts.'
  },
  {
    position: 4,
    prompt_type: 'image',
    title: 'Image 2: Clarifying Questions Output',
    timestamp_seconds: 305,
    content: 'Improved Gemini before-and-after illustration showing the same modern house in the background, bright sunny lighting, stronger focus on the messy vs. manicured lawns, and no text or words.',
    notes: 'Generated after answering Gemini\'s 5 clarifying questions from Prompt 2. Attach a screenshot via Edit anytime.'
  }
].each do |attrs|
  prompt = video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for 5eqn1MnffLg...'

ratana_channel = Channel.where('LOWER(handle) = ?', '@ratana-nova').first ||
                 Channel.find_by(youtube_channel_id: 'UCdZs44_6Xh_SMoliCaMj9og')

if ratana_channel.nil?
  ratana_channel = Channel.new(handle: '@Ratana-Nova', name: 'Ratana', youtube_channel_id: 'UCdZs44_6Xh_SMoliCaMj9og')
  ratana_channel.save!
end

antigravity_category = Category.where('LOWER(name) = ?', 'antigravity').first

ep2_video = Video.find_or_initialize_by(youtube_video_id: '5eqn1MnffLg')
ep2_video.channel ||= ratana_channel
ep2_video.category ||= antigravity_category
ep2_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  ep2_result = Youtube::VideoFetcher.call('5eqn1MnffLg')
  if ep2_result.success?
    ep2_video.apply_youtube_data(ep2_result.data, overwrite: true)
    ep2_video.channel ||= ratana_channel
    ep2_video.category ||= antigravity_category
    ep2_video.save!
    puts "Synced Video live from YouTube: #{ep2_video.title} (#{ep2_video.formatted_duration}, #{ep2_video.view_count} views)"
  else
    ep2_video.title = ep2_video.title.presence || 'Stop installing AI skills by hand (Claude Code + Antigravity) | EP2'
    ep2_video.url = ep2_video.url.presence || 'https://www.youtube.com/watch?v=5eqn1MnffLg'
    ep2_video.duration_seconds ||= 391
    ep2_video.save!
  end
else
  ep2_video.title = ep2_video.title.presence || 'Stop installing AI skills by hand (Claude Code + Antigravity) | EP2'
  ep2_video.url = ep2_video.url.presence || 'https://www.youtube.com/watch?v=5eqn1MnffLg'
  ep2_video.duration_seconds ||= 391
  ep2_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Install 5 AI Skills in Current Project',
    timestamp_seconds: 138,
    content: 'Install these 5 skills in this project: find-skills from github.com/vercel-labs/skills, caveman from github.com/JuliusBrussee/caveman, skill-creator from github.com/anthropics/skills, grill-me from github.com/mattpocock/skills, and impeccable from github.com/pbakaus/impeccable',
    notes: 'Demoed in Antigravity (2:18) and Claude Code (3:59). Scopes installation to the current project (.agents/skills/ in Antigravity, .claude/skills/ in Claude Code) using npx --yes skills. If you do not have Node.js, ask the AI to copy the skill folders directly from GitHub.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Safety Check: Inspect a Skill Script',
    timestamp_seconds: 208,
    content: 'What does this skill script actually do?',
    notes: 'Recommended before running any skill with bundled scripts, especially when security scanners flag a repository.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Test Installed Skill with Slash Command (/caveman)',
    timestamp_seconds: 224,
    content: '/caveman why does my React component re-render every time?',
    notes: 'Tested in Antigravity (3:44) and Claude Code (4:34). If a new skill does not show up in Claude Code, run /reload-skills or start a new chat.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Install 5 AI Skills Globally (All Projects)',
    timestamp_seconds: 309,
    content: 'Install these 5 skills for all my projects: find-skills from github.com/vercel-labs/skills, caveman from github.com/JuliusBrussee/caveman, skill-creator from github.com/anthropics/skills, grill-me from github.com/mattpocock/skills, and impeccable from github.com/pbakaus/impeccable',
    notes: 'Replaces "in this project" with "for all my projects" to install globally (~/.gemini/config/skills/ for Antigravity, ~/.claude/skills/ for Claude Code).'
  }
].each do |attrs|
  prompt = ep2_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end
