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
  },
  {
    name: 'OpenCode',
    description: 'Open-source AI coding agent for the terminal and desktop supporting multiple LLM providers, custom skills, MCP tools, and autonomous software development workflows.'
  }
].each do |attrs|
  category = Category.where('LOWER(name) = ?', attrs[:name].downcase).first_or_initialize
  category.name = attrs[:name]
  category.description = attrs[:description] if category.description.blank?
  category.save!
  puts "Seeded Category: #{category.name} (#{category.description_word_count} words)"
end

ai_studio_category = Category.where('LOWER(name) = ?', 'google ai studio').first

puts 'Seeding YT-Videos Video & Prompts for tk4Ljz9p-UI...'

video = Video.find_or_initialize_by(youtube_video_id: 'tk4Ljz9p-UI')
video.channel ||= simpletivity
video.category ||= ai_studio_category
video.watch_status ||= 'completed'

if Youtube::ChannelFetcher.configured?
  video_result = Youtube::VideoFetcher.call('tk4Ljz9p-UI')
  if video_result.success?
    video.apply_youtube_data(video_result.data, overwrite: true)
    video.channel ||= simpletivity
    video.category ||= ai_studio_category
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

marshallai_channel = Channel.where('LOWER(handle) = ?', '@marshallai').first ||
                     Channel.find_by(youtube_channel_id: 'UCRAMOlL5lGXi_PRFvMzOa8g')

if marshallai_channel.nil?
  marshallai_channel = Channel.new(
    handle: '@Marshallai',
    name: 'Marshall ai',
    youtube_channel_id: 'UCRAMOlL5lGXi_PRFvMzOa8g',
    url: 'https://www.youtube.com/@Marshallai'
  )
  marshallai_channel.save!
  puts "Seeded Channel: #{marshallai_channel.handle} (#{marshallai_channel.name})"
end

lizaai_channel = Channel.where('LOWER(handle) = ?', '@thelizaai').first ||
                 Channel.find_by(youtube_channel_id: 'UCIknpu_RrTALstlqbq7zYvg')

if lizaai_channel.nil?
  lizaai_channel = Channel.new(
    handle: '@thelizaai',
    name: 'Liza AI',
    youtube_channel_id: 'UCIknpu_RrTALstlqbq7zYvg',
    url: 'https://www.youtube.com/@thelizaai',
    description: 'Liza AI shows you how to make AI videos and images, step by step. In every video I test one complete workflow on screen, from the idea to the finished file, and share the skill file I used for free.'
  )
  lizaai_channel.save!
  puts "Seeded Channel: #{lizaai_channel.handle} (#{lizaai_channel.name})"
end

ai2play_channel = Channel.where('LOWER(handle) = ?', '@ai2play').first ||
                  Channel.find_by(youtube_channel_id: 'UCULYTrFvN-HXakYXMHclCzQ')

if ai2play_channel.nil?
  ai2play_channel = Channel.new(
    handle: '@AI2Play',
    name: 'AI2Play',
    youtube_channel_id: 'UCULYTrFvN-HXakYXMHclCzQ',
    url: 'https://www.youtube.com/@AI2Play',
    description: "Fusion of Innovation and Imagination.\nPlaying with AI tools, Transforming Concepts into Reality! At AI2Play, we explore the incredible possibilities of artificial intelligence through creative projects in art, music, animations, and more."
  )
  ai2play_channel.save!
  puts "Seeded Channel: #{ai2play_channel.handle} (#{ai2play_channel.name})"
end

oopcoders_channel = Channel.where('LOWER(handle) = ?', '@oopcoders9377').first ||
                    Channel.find_by(youtube_channel_id: 'UCqtKLBlLNC2Qn-ZfRPaFRZQ')

if oopcoders_channel.nil?
  oopcoders_channel = Channel.new(
    handle: '@oopcoders9377',
    name: 'OOP Coders',
    youtube_channel_id: 'UCqtKLBlLNC2Qn-ZfRPaFRZQ',
    url: 'https://www.youtube.com/@oopcoders9377'
  )
  oopcoders_channel.save!
  puts "Seeded Channel: #{oopcoders_channel.handle} (#{oopcoders_channel.name})"
end

boombignose_channel = Channel.where('LOWER(handle) = ?', '@boombignose').first ||
                      Channel.find_by(youtube_channel_id: 'UCgohRnUh6hCVP6aKnygi-dg')

if boombignose_channel.nil?
  boombignose_channel = Channel.new(
    handle: '@boombignose',
    name: 'BoomBigNose',
    youtube_channel_id: 'UCgohRnUh6hCVP6aKnygi-dg',
    url: 'https://www.youtube.com/@boombignose',
    description: 'เรียนรู้ AI Agent Automation เหมาะสำหรับมือใหม่หรือมือเก่าก็ตาม!'
  )
  boombignose_channel.save!
  puts "Seeded Channel: #{boombignose_channel.handle} (#{boombignose_channel.name})"
end

pauljlipsky_channel = Channel.where('LOWER(handle) = ?', '@pauljlipsky').first ||
                      Channel.find_by(youtube_channel_id: 'UCmeU2DYiVy80wMBGZzEWnbw')

if pauljlipsky_channel.nil?
  pauljlipsky_channel = Channel.new(
    handle: '@pauljlipsky',
    name: 'Paul J Lipsky',
    youtube_channel_id: 'UCmeU2DYiVy80wMBGZzEWnbw',
    url: 'https://www.youtube.com/@pauljlipsky',
    description: "Unlike a lot of other YouTubers who talk about AI, I'm not a programer or coder. I'm just a regular guy who likes to use AI in my personal life and to streamline my businesses."
  )
  pauljlipsky_channel.save!
  puts "Seeded Channel: #{pauljlipsky_channel.handle} (#{pauljlipsky_channel.name})"
end

peteryang_channel = Channel.where('LOWER(handle) = ?', '@peteryangyt').first ||
                    Channel.find_by(youtube_channel_id: 'UCnpBg7yqNauHtlNSpOl5-cg')

if peteryang_channel.nil?
  peteryang_channel = Channel.new(
    handle: '@peteryangyt',
    name: 'Peter Yang',
    youtube_channel_id: 'UCnpBg7yqNauHtlNSpOl5-cg',
    url: 'https://www.youtube.com/@peteryangyt',
    description: 'Practical AI tutorials and expert interviews for busy people.'
  )
  peteryang_channel.save!
  puts "Seeded Channel: #{peteryang_channel.handle} (#{peteryang_channel.name})"
end

aimaster_channel = Channel.where('LOWER(handle) = ?', '@iamaimaster').first ||
                   Channel.find_by(youtube_channel_id: 'UC0yHbz4OxdQFwmVX2BBQqLg')

if aimaster_channel.nil?
  aimaster_channel = Channel.new(
    handle: '@iamaimaster',
    name: 'AI Master',
    youtube_channel_id: 'UC0yHbz4OxdQFwmVX2BBQqLg',
    url: 'https://www.youtube.com/@iamaimaster',
    description: 'AI Master is a part of Winer Media founded by Artur Vishnevskii and Uladzislau Kazyra in 2023'
  )
  aimaster_channel.save!
  puts "Seeded Channel: #{aimaster_channel.handle} (#{aimaster_channel.name})"
end

daston_channel = Channel.where('LOWER(handle) = ?', '@thedastoncorporation').first ||
                 Channel.find_by(youtube_channel_id: 'UCHAK7aZbWd24P5pdvCNa4Og')

if daston_channel.nil?
  daston_channel = Channel.new(
    handle: '@thedastoncorporation',
    name: 'Daston Corporation',
    youtube_channel_id: 'UCHAK7aZbWd24P5pdvCNa4Og',
    url: 'https://www.youtube.com/@thedastoncorporation',
    description: 'We modernize enterprise and public sector operations through world-class Google innovation.'
  )
  daston_channel.save!
  puts "Seeded Channel: #{daston_channel.handle} (#{daston_channel.name})"
end

hongzhao_channel = Channel.where('LOWER(handle) = ?', '@designlifewithai').first ||
                   Channel.find_by(youtube_channel_id: 'UCtYAXV1N6ZTbGfbKWt2nN9g')

if hongzhao_channel.nil?
  hongzhao_channel = Channel.new(
    handle: '@designlifewithai',
    name: 'Hongzhao',
    youtube_channel_id: 'UCtYAXV1N6ZTbGfbKWt2nN9g',
    url: 'https://www.youtube.com/@designlifewithai'
  )
  hongzhao_channel.save!
  puts "Seeded Channel: #{hongzhao_channel.handle} (#{hongzhao_channel.name})"
end

erictech_channel = Channel.where('LOWER(handle) = ?', '@ericwtech').first ||
                   Channel.find_by(youtube_channel_id: 'UCOXRjenlq9PmlTqd_JhAbMQ')

if erictech_channel.nil?
  erictech_channel = Channel.new(
    handle: '@ericwtech',
    name: 'Eric Tech',
    youtube_channel_id: 'UCOXRjenlq9PmlTqd_JhAbMQ',
    url: 'https://www.youtube.com/@ericwtech',
    description: 'Practical AI tutorials on AI second brains, agents, workflows, apps, and automations.'
  )
  erictech_channel.save!
  puts "Seeded Channel: #{erictech_channel.handle} (#{erictech_channel.name})"
end

jamesnocode_channel = Channel.where('LOWER(handle) = ?', '@jamesnocode').first ||
                      Channel.find_by(youtube_channel_id: 'UCDOUnLypYZFVGjB70QkR8ZQ')

if jamesnocode_channel.nil?
  jamesnocode_channel = Channel.new(
    handle: '@jamesnocode',
    name: 'James NoCode',
    youtube_channel_id: 'UCDOUnLypYZFVGjB70QkR8ZQ',
    url: 'https://www.youtube.com/@jamesnocode',
    description: "Learn to build real apps with AI, start to finish, even if you've never coded before."
  )
  jamesnocode_channel.save!
  puts "Seeded Channel: #{jamesnocode_channel.handle} (#{jamesnocode_channel.name})"
end

futurepedia_channel = Channel.where('LOWER(handle) = ?', '@futurepedia_io').first ||
                      Channel.find_by(youtube_channel_id: 'UC_RovKmk0OCbuZjA8f08opw')

if futurepedia_channel.nil?
  futurepedia_channel = Channel.new(
    handle: '@futurepedia_io',
    name: 'Futurepedia',
    youtube_channel_id: 'UC_RovKmk0OCbuZjA8f08opw',
    url: 'https://www.youtube.com/@futurepedia_io',
    description: 'Learn to leverage AI tools and acquire AI skills to future-proof your life and business.'
  )
  futurepedia_channel.save!
  puts "Seeded Channel: #{futurepedia_channel.handle} (#{futurepedia_channel.name})"
end

teacherstech_channel = Channel.where('LOWER(handle) = ?', '@teacherstech').first ||
                       Channel.find_by(youtube_channel_id: 'UCO66zvpQorlNfs_7hFCfmaw')

if teacherstech_channel.nil?
  teacherstech_channel = Channel.new(
    handle: '@teacherstech',
    name: "Teacher's Tech",
    youtube_channel_id: 'UCO66zvpQorlNfs_7hFCfmaw',
    url: 'https://www.youtube.com/@teacherstech',
    description: 'Beginner-friendly tutorials that explain tech concepts, business apps, and education tools in plain English, step by step.'
  )
  teacherstech_channel.save!
  puts "Seeded Channel: #{teacherstech_channel.handle} (#{teacherstech_channel.name})"
end

surya_channel = Channel.where('LOWER(handle) = ?', '@suryakunju').first ||
                Channel.find_by(youtube_channel_id: 'UCz80JEs56coMRDd5OzYe_lw')

if surya_channel.nil?
  surya_channel = Channel.new(
    handle: '@suryakunju',
    name: 'AI with Surya',
    youtube_channel_id: 'UCz80JEs56coMRDd5OzYe_lw',
    url: 'https://www.youtube.com/@suryakunju',
    description: 'Hands-on breakdowns of new AI models, agent frameworks, and tools — Gemini, Google AI Studio, NotebookLM, Antigravity, ADK, and MCP.'
  )
  surya_channel.save!
  puts "Seeded Channel: #{surya_channel.handle} (#{surya_channel.name})"
end

caroline_channel = Channel.where('LOWER(handle) = ?', '@caroline').first ||
                   Channel.find_by(youtube_channel_id: 'UClv1BqvwFQRBClGwvaFcKLQ')

if caroline_channel.nil?
  caroline_channel = Channel.new(
    handle: '@caroline',
    name: 'Caroline Dunn',
    youtube_channel_id: 'UClv1BqvwFQRBClGwvaFcKLQ',
    url: 'https://www.youtube.com/@caroline',
    description: 'DIY tech, AI, and Raspberry Pi projects made simple! From smart home builds to creative maker hacks, Caroline Dunn (EE + marketer + author) helps you learn, build, and laugh along the way. Subscribe for tutorials, giveaways, and innovation!'
  )
  if Youtube::ChannelFetcher.configured?
    caroline_channel_result = Youtube::ChannelFetcher.call('UClv1BqvwFQRBClGwvaFcKLQ')
    caroline_channel.apply_youtube_data(caroline_channel_result.data, overwrite: true) if caroline_channel_result.success?
  end
  caroline_channel.save!
  puts "Seeded Channel: #{caroline_channel.handle} (#{caroline_channel.name})"
end

jonmacai_channel = Channel.where('LOWER(handle) = ?', '@jonmacai').first ||
                   Channel.find_by(youtube_channel_id: 'UCVLKdNuEVq3dxNCU2EMxqOg')

if jonmacai_channel.nil?
  jonmacai_channel = Channel.new(
    handle: '@jonmacai',
    name: 'Jon Mac AI',
    youtube_channel_id: 'UCVLKdNuEVq3dxNCU2EMxqOg',
    url: 'https://www.youtube.com/@jonmacai',
    description: 'Learn Claude + AI Video + all my resources.'
  )
  if Youtube::ChannelFetcher.configured?
    jonmacai_channel_result = Youtube::ChannelFetcher.call('UCVLKdNuEVq3dxNCU2EMxqOg')
    jonmacai_channel.apply_youtube_data(jonmacai_channel_result.data, overwrite: true) if jonmacai_channel_result.success?
  end
  jonmacai_channel.save!
  puts "Seeded Channel: #{jonmacai_channel.handle} (#{jonmacai_channel.name})"
end

juliangoldie_channel = Channel.where('LOWER(handle) = ?', '@juliangoldieseo').first ||
                       Channel.find_by(youtube_channel_id: 'UCGpsgNbzdF7BECCVbB1COHw')

if juliangoldie_channel.nil?
  juliangoldie_channel = Channel.new(
    handle: '@juliangoldieseo',
    name: 'Julian Goldie SEO',
    youtube_channel_id: 'UCGpsgNbzdF7BECCVbB1COHw',
    url: 'https://www.youtube.com/@juliangoldieseo',
    description: 'My channel teaches you how to build backlinks, boost your website\'s traffic with SEO and most importantly, rank #1 on Google.'
  )
  if Youtube::ChannelFetcher.configured?
    juliangoldie_channel_result = Youtube::ChannelFetcher.call('UCGpsgNbzdF7BECCVbB1COHw')
    juliangoldie_channel.apply_youtube_data(juliangoldie_channel_result.data, overwrite: true) if juliangoldie_channel_result.success?
  end
  juliangoldie_channel.save!
  puts "Seeded Channel: #{juliangoldie_channel.handle} (#{juliangoldie_channel.name})"
end

kevinstratvert_channel = Channel.where('LOWER(handle) = ?', '@kevinstratvert').first ||
                         Channel.find_by(youtube_channel_id: 'UCfJT_eYDTmDE-ovKaxVE1ig')

if kevinstratvert_channel.nil?
  kevinstratvert_channel = Channel.new(
    handle: '@kevinstratvert',
    name: 'Kevin Stratvert',
    youtube_channel_id: 'UCfJT_eYDTmDE-ovKaxVE1ig',
    url: 'https://www.youtube.com/@kevinstratvert',
    description: 'Learn AI, productivity tools, and modern software with fast, step-by-step tutorials.'
  )
  if Youtube::ChannelFetcher.configured?
    kevinstratvert_channel_result = Youtube::ChannelFetcher.call('UCfJT_eYDTmDE-ovKaxVE1ig')
    kevinstratvert_channel.apply_youtube_data(kevinstratvert_channel_result.data, overwrite: true) if kevinstratvert_channel_result.success?
  end
  kevinstratvert_channel.save!
  puts "Seeded Channel: #{kevinstratvert_channel.handle} (#{kevinstratvert_channel.name})"
end

nerdup_channel = Channel.where('LOWER(handle) = ?', '@nerdupcommunity').first ||
                 Channel.find_by(youtube_channel_id: 'UCNAp3ihoUg5jlbr_vCEZ3MA')

if nerdup_channel.nil?
  nerdup_channel = Channel.new(
    handle: '@nerdupcommunity',
    name: 'NERD UP',
    youtube_channel_id: 'UCNAp3ihoUg5jlbr_vCEZ3MA',
    url: 'https://www.youtube.com/@nerdupcommunity',
    description: 'Become More Tech Aware - Learn & Help the beginenrs to learn AI, Tech, Digital marketing, SEO and other Tech Tools.'
  )
  if Youtube::ChannelFetcher.configured?
    nerdup_channel_result = Youtube::ChannelFetcher.call('UCNAp3ihoUg5jlbr_vCEZ3MA')
    nerdup_channel.apply_youtube_data(nerdup_channel_result.data, overwrite: true) if nerdup_channel_result.success?
  end
  nerdup_channel.save!
  puts "Seeded Channel: #{nerdup_channel.handle} (#{nerdup_channel.name})"
end

imangadzhi_channel = Channel.where('LOWER(handle) = ?', '@imangadzhi').first ||
                     Channel.find_by(youtube_channel_id: 'UCQ4FNww3XoNgqIlkBqEAVCg')

if imangadzhi_channel.nil?
  imangadzhi_channel = Channel.new(
    handle: '@imangadzhi',
    name: 'Iman Gadzhi',
    youtube_channel_id: 'UCQ4FNww3XoNgqIlkBqEAVCg',
    url: 'https://www.youtube.com/@imangadzhi',
    description: 'My name is Iman Gadzhi. I started this channel in 2015.'
  )
  if Youtube::ChannelFetcher.configured?
    imangadzhi_channel_result = Youtube::ChannelFetcher.call('UCQ4FNww3XoNgqIlkBqEAVCg')
    imangadzhi_channel.apply_youtube_data(imangadzhi_channel_result.data, overwrite: true) if imangadzhi_channel_result.success?
  end
  imangadzhi_channel.save!
  puts "Seeded Channel: #{imangadzhi_channel.handle} (#{imangadzhi_channel.name})"
end

evanburger_channel = Channel.where('LOWER(handle) = ?', '@evanburgeraisystems').first ||
                     Channel.find_by(youtube_channel_id: 'UCP5kzvp_AUuNLdCFWoQjLFw')

if evanburger_channel.nil?
  evanburger_channel = Channel.new(
    handle: '@evanburgeraisystems',
    name: 'Evan Burger',
    youtube_channel_id: 'UCP5kzvp_AUuNLdCFWoQjLFw',
    url: 'https://www.youtube.com/@evanburgeraisystems',
    description: 'I test every new AI model head to head, then build real things with the winner: games, tools and apps.'
  )
  if Youtube::ChannelFetcher.configured?
    evanburger_channel_result = Youtube::ChannelFetcher.call('UCP5kzvp_AUuNLdCFWoQjLFw')
    evanburger_channel.apply_youtube_data(evanburger_channel_result.data, overwrite: true) if evanburger_channel_result.success?
  end
  evanburger_channel.save!
  puts "Seeded Channel: #{evanburger_channel.handle} (#{evanburger_channel.name})"
end

googleantigravity_channel = Channel.where('LOWER(handle) = ?', '@googleantigravity').first ||
                            Channel.find_by(youtube_channel_id: 'UC_eVxIPHFZm7oF_gET0x-8Q')

if googleantigravity_channel.nil?
  googleantigravity_channel = Channel.new(
    handle: '@googleantigravity',
    name: 'Google Antigravity',
    youtube_channel_id: 'UC_eVxIPHFZm7oF_gET0x-8Q',
    url: 'https://www.youtube.com/@googleantigravity',
    description: 'Google Antigravity is an agentic development platform, evolving the IDE into the agent-first era.'
  )
  if Youtube::ChannelFetcher.configured?
    googleantigravity_channel_result = Youtube::ChannelFetcher.call('UC_eVxIPHFZm7oF_gET0x-8Q')
    googleantigravity_channel.apply_youtube_data(googleantigravity_channel_result.data, overwrite: true) if googleantigravity_channel_result.success?
  end
  googleantigravity_channel.save!
  puts "Seeded Channel: #{googleantigravity_channel.handle} (#{googleantigravity_channel.name})"
end

ranasvfx_channel = Channel.where('LOWER(handle) = ?', '@ranasvfx').first ||
                   Channel.find_by(youtube_channel_id: 'UCWtG2h1I4hyUudSsIBw1cwA')

if ranasvfx_channel.nil?
  ranasvfx_channel = Channel.new(
    handle: '@ranasvfx',
    name: 'RANAsVFX',
    youtube_channel_id: 'UCWtG2h1I4hyUudSsIBw1cwA',
    url: 'https://www.youtube.com/@ranasvfx',
    description: 'RANAsVFX is an online-based educational YouTube channel and a website. RANA loves to support people in learning VFX, Motion Graphics, 2D Animation, WordPress, Affiliate Marketing, Email Marketing, Dropshipping & Android Tips & Tricks in English & Hindi language.'
  )
  if Youtube::ChannelFetcher.configured?
    ranasvfx_channel_result = Youtube::ChannelFetcher.call('UCWtG2h1I4hyUudSsIBw1cwA')
    ranasvfx_channel.apply_youtube_data(ranasvfx_channel_result.data, overwrite: true) if ranasvfx_channel_result.success?
  end
  ranasvfx_channel.save!
  puts "Seeded Channel: #{ranasvfx_channel.handle} (#{ranasvfx_channel.name})"
end

alexfinn_channel = Channel.where('LOWER(handle) = ?', '@alexfinnofficial').first ||
                   Channel.find_by(youtube_channel_id: 'UCfQNB91qRP_5ILeu_S_bSkg')

if alexfinn_channel.nil?
  alexfinn_channel = Channel.new(
    handle: '@alexfinnofficial',
    name: 'Alex Finn',
    youtube_channel_id: 'UCfQNB91qRP_5ILeu_S_bSkg',
    url: 'https://www.youtube.com/@alexfinnofficial',
    description: "The number 1 vibe coding channel on Youtube. I'll teach you how to use Claude Code, Codex, and AI even if you've never used them before!"
  )
  if Youtube::ChannelFetcher.configured?
    alexfinn_channel_result = Youtube::ChannelFetcher.call('UCfQNB91qRP_5ILeu_S_bSkg')
    alexfinn_channel.apply_youtube_data(alexfinn_channel_result.data, overwrite: true) if alexfinn_channel_result.success?
  end
  alexfinn_channel.save!
  puts "Seeded Channel: #{alexfinn_channel.handle} (#{alexfinn_channel.name})"
end

tooldrop_channel = Channel.where('LOWER(handle) = ?', '@tool_drop_1').first ||
                   Channel.find_by(youtube_channel_id: 'UCReBnbhIyvummwBRMbRKLtQ')

if tooldrop_channel.nil?
  tooldrop_channel = Channel.new(
    handle: '@tool_drop_1',
    name: 'Tool Drop',
    youtube_channel_id: 'UCReBnbhIyvummwBRMbRKLtQ',
    url: 'https://www.youtube.com/@tool_drop_1',
    description: 'Tool Drop delivers the smartest AI tools, workflows, and shortcuts—fast. Learn how to create AI videos, cartoons, graphics, and automate your work using the latest AI tools.'
  )
  if Youtube::ChannelFetcher.configured?
    tooldrop_channel_result = Youtube::ChannelFetcher.call('UCReBnbhIyvummwBRMbRKLtQ')
    tooldrop_channel.apply_youtube_data(tooldrop_channel_result.data, overwrite: true) if tooldrop_channel_result.success?
  end
  tooldrop_channel.save!
  puts "Seeded Channel: #{tooldrop_channel.handle} (#{tooldrop_channel.name})"
end

tasiacustode_channel = Channel.where('LOWER(handle) = ?', '@tasiacustode').first ||
                       Channel.find_by(youtube_channel_id: 'UCNQbF87QPV685oFnHxb0zPg')

if tasiacustode_channel.nil?
  tasiacustode_channel = Channel.new(
    handle: '@tasiacustode',
    name: 'Tasia Custode',
    youtube_channel_id: 'UCNQbF87QPV685oFnHxb0zPg',
    url: 'https://www.youtube.com/@tasiacustode',
    description: 'Tasia Custode shares tech tips, tutorials, app reviews, and how-tos to help you navigate your digital world.'
  )
  if Youtube::ChannelFetcher.configured?
    tasiacustode_channel_result = Youtube::ChannelFetcher.call('UCNQbF87QPV685oFnHxb0zPg')
    tasiacustode_channel.apply_youtube_data(tasiacustode_channel_result.data, overwrite: true) if tasiacustode_channel_result.success?
  end
  tasiacustode_channel.save!
  puts "Seeded Channel: #{tasiacustode_channel.handle} (#{tasiacustode_channel.name})"
end

promptblueprint_channel = Channel.where('LOWER(handle) = ?', '@promptblueprint').first ||
                          Channel.find_by(youtube_channel_id: 'UCTBXYgMUEN-EPl9f5TzOwVA')

if promptblueprint_channel.nil?
  promptblueprint_channel = Channel.new(
    handle: '@promptblueprint',
    name: 'The AI Blueprint',
    youtube_channel_id: 'UCTBXYgMUEN-EPl9f5TzOwVA',
    url: 'https://www.youtube.com/@promptblueprint',
    description: 'Your Ultimate Guide to Professional AI Animation & Video Creation!'
  )
  if Youtube::ChannelFetcher.configured?
    promptblueprint_channel_result = Youtube::ChannelFetcher.call('UCTBXYgMUEN-EPl9f5TzOwVA')
    promptblueprint_channel.apply_youtube_data(promptblueprint_channel_result.data, overwrite: true) if promptblueprint_channel_result.success?
  end
  promptblueprint_channel.save!
  puts "Seeded Channel: #{promptblueprint_channel.handle} (#{promptblueprint_channel.name})"
end

yurisouza_channel = Channel.where('LOWER(handle) = ?', '@yurisouza-26').first ||
                    Channel.find_by(youtube_channel_id: 'UCozD7Ixle3TlbxWemsU_Gsw')

if yurisouza_channel.nil?
  yurisouza_channel = Channel.new(
    handle: '@yurisouza-26',
    name: 'Yuri Souza',
    youtube_channel_id: 'UCozD7Ixle3TlbxWemsU_Gsw',
    url: 'https://www.youtube.com/@yurisouza-26',
    description: 'I help everyday people use AI to save time, spark ideas, and get more done.'
  )
  if Youtube::ChannelFetcher.configured?
    yurisouza_channel_result = Youtube::ChannelFetcher.call('UCozD7Ixle3TlbxWemsU_Gsw')
    yurisouza_channel.apply_youtube_data(yurisouza_channel_result.data, overwrite: true) if yurisouza_channel_result.success?
  end
  yurisouza_channel.save!
  puts "Seeded Channel: #{yurisouza_channel.handle} (#{yurisouza_channel.name})"
end

danbuica_channel = Channel.where('LOWER(handle) = ?', '@dan-buica').first ||
                   Channel.find_by(youtube_channel_id: 'UCUfWianbIoAb9ji-XrMtTcw')

if danbuica_channel.nil?
  danbuica_channel = Channel.new(
    handle: '@dan-buica',
    name: 'Dan Buica',
    youtube_channel_id: 'UCUfWianbIoAb9ji-XrMtTcw',
    url: 'https://www.youtube.com/@dan-buica',
    description: 'I show you how to put AI to work for you. No coding needed.'
  )
  if Youtube::ChannelFetcher.configured?
    danbuica_channel_result = Youtube::ChannelFetcher.call('UCUfWianbIoAb9ji-XrMtTcw')
    danbuica_channel.apply_youtube_data(danbuica_channel_result.data, overwrite: true) if danbuica_channel_result.success?
  end
  danbuica_channel.save!
  puts "Seeded Channel: #{danbuica_channel.handle} (#{danbuica_channel.name})"
end

ailockup_channel = Channel.where('LOWER(handle) = ?', '@ailockup').first ||
                   Channel.find_by(youtube_channel_id: 'UC2Jl-LpV_J8l-az2GNG3VUQ')

if ailockup_channel.nil?
  ailockup_channel = Channel.new(
    handle: '@ailockup',
    name: 'Ai Lockup',
    youtube_channel_id: 'UC2Jl-LpV_J8l-az2GNG3VUQ',
    url: 'https://www.youtube.com/@ailockup',
    description: 'Our channel is dedicated to providing you with in-depth information and analysis of the latest AI tools, technologies, and trends.'
  )
  if Youtube::ChannelFetcher.configured?
    ailockup_channel_result = Youtube::ChannelFetcher.call('UC2Jl-LpV_J8l-az2GNG3VUQ')
    ailockup_channel.apply_youtube_data(ailockup_channel_result.data, overwrite: true) if ailockup_channel_result.success?
  end
  ailockup_channel.save!
  puts "Seeded Channel: #{ailockup_channel.handle} (#{ailockup_channel.name})"
end

bigwiz_channel = Channel.where('LOWER(handle) = ?', '@bigwizmedia').first ||
                 Channel.find_by(youtube_channel_id: 'UCim8nS9qSKA1r7NMWrSL-JQ')

if bigwiz_channel.nil?
  bigwiz_channel = Channel.new(
    handle: '@bigwizmedia',
    name: 'BigWiz Media',
    youtube_channel_id: 'UCim8nS9qSKA1r7NMWrSL-JQ',
    url: 'https://www.youtube.com/@bigwizmedia',
    description: 'Welcome to BigWiz Media. We explore how AI can help you work smarter, not harder—whether you\'re in business, a creator, or just curious. Plus, we cover the latest in YouTube growth.'
  )
  if Youtube::ChannelFetcher.configured?
    bigwiz_channel_result = Youtube::ChannelFetcher.call('UCim8nS9qSKA1r7NMWrSL-JQ')
    bigwiz_channel.apply_youtube_data(bigwiz_channel_result.data, overwrite: true) if bigwiz_channel_result.success?
  end
  bigwiz_channel.save!
  puts "Seeded Channel: #{bigwiz_channel.handle} (#{bigwiz_channel.name})"
end

desire_channel = Channel.where('LOWER(handle) = ?', '@desireshoping').first ||
                 Channel.find_by(youtube_channel_id: 'UCaKuQ2rqX9SufWU2G-FrWzQ')

if desire_channel.nil?
  desire_channel = Channel.new(
    handle: '@desireshoping',
    name: 'Desire',
    youtube_channel_id: 'UCaKuQ2rqX9SufWU2G-FrWzQ',
    url: 'https://www.youtube.com/@desireshoping',
    description: 'Hi everyone, I\'m Behnam—a professional graphic designer passionate about exploring the world of Artificial Intelligence tools. AI tutorials and creative technology every week.'
  )
  if Youtube::ChannelFetcher.configured?
    desire_channel_result = Youtube::ChannelFetcher.call('UCaKuQ2rqX9SufWU2G-FrWzQ')
    desire_channel.apply_youtube_data(desire_channel_result.data, overwrite: true) if desire_channel_result.success?
  end
  desire_channel.save!
  puts "Seeded Channel: #{desire_channel.handle} (#{desire_channel.name})"
end

aitoolbox_channel = Channel.where('LOWER(handle) = ?', '@theaitoolboxchannel').first ||
                     Channel.find_by(youtube_channel_id: 'UCmxifChwsfWA4E9FhQgQ78Q')

if aitoolbox_channel.nil?
  aitoolbox_channel = Channel.new(
    handle: '@theaitoolboxchannel',
    name: 'The AI Toolbox',
    youtube_channel_id: 'UCmxifChwsfWA4E9FhQgQ78Q',
    url: 'https://www.youtube.com/@theaitoolboxchannel',
    description: 'The AI Toolbox: AI tools and techniques, explained plainly. What it is, what problem it solves, and what the catch is (license, hosting cost, maturity). No hype, no sponsorships.'
  )
  if Youtube::ChannelFetcher.configured?
    aitoolbox_channel_result = Youtube::ChannelFetcher.call('UCmxifChwsfWA4E9FhQgQ78Q')
    aitoolbox_channel.apply_youtube_data(aitoolbox_channel_result.data, overwrite: true) if aitoolbox_channel_result.success?
  end
  aitoolbox_channel.save!
  puts "Seeded Channel: #{aitoolbox_channel.handle} (#{aitoolbox_channel.name})"
end

iss_channel = Channel.where('LOWER(handle) = ?', '@incomestreamsurfers').first ||
              Channel.find_by(youtube_channel_id: 'UCctL30i8tVgSS9A37Q532eg')

if iss_channel.nil?
  iss_channel = Channel.new(
    handle: '@incomestreamsurfers',
    name: 'Income stream surfers',
    youtube_channel_id: 'UCctL30i8tVgSS9A37Q532eg',
    url: 'https://www.youtube.com/@incomestreamsurfers',
    description: 'The No B.S, No Secrets YouTube Channel For Organic Marketing Strategies. Honest, no secrets organic-first marketing and AI automation.'
  )
  if Youtube::ChannelFetcher.configured?
    iss_channel_result = Youtube::ChannelFetcher.call('UCctL30i8tVgSS9A37Q532eg')
    iss_channel.apply_youtube_data(iss_channel_result.data, overwrite: true) if iss_channel_result.success?
  end
  iss_channel.save!
  puts "Seeded Channel: #{iss_channel.handle} (#{iss_channel.name})"
end

ericsogood_channel = Channel.where('LOWER(handle) = ?', '@ericsogood_').first ||
                      Channel.find_by(youtube_channel_id: 'UCIF0N1bRt-GuhvvhOXkKXsA')

if ericsogood_channel.nil?
  ericsogood_channel = Channel.new(
    handle: '@ericsogood_',
    name: 'Eric Proven',
    youtube_channel_id: 'UCIF0N1bRt-GuhvvhOXkKXsA',
    url: 'https://www.youtube.com/@ericsogood_',
    description: 'Learn how to become a youtuber. Sharing the latest AI news, tech news, and AI workflows as soon as they appear, plus custom Claude skills shared for free with the community.'
  )
  if Youtube::ChannelFetcher.configured?
    ericsogood_channel_result = Youtube::ChannelFetcher.call('UCIF0N1bRt-GuhvvhOXkKXsA')
    ericsogood_channel.apply_youtube_data(ericsogood_channel_result.data, overwrite: true) if ericsogood_channel_result.success?
  end
  ericsogood_channel.save!
  puts "Seeded Channel: #{ericsogood_channel.handle} (#{ericsogood_channel.name})"
end

octokloof_channel = Channel.where('LOWER(handle) = ?', '@octokloof').first ||
                    Channel.find_by(youtube_channel_id: 'UCdqOdd7ikkf1dJSZjq-syoQ')

if octokloof_channel.nil?
  octokloof_channel = Channel.new(
    handle: '@octokloof',
    name: 'OctoKloof',
    youtube_channel_id: 'UCdqOdd7ikkf1dJSZjq-syoQ',
    url: 'https://www.youtube.com/@octokloof',
    description: 'สิ่งที่ผมลองเกี่ยวกับ AI นำมาแชร์ความรู้ให้แบบฟรีๆ (Sharing free lessons from experimenting with AI.)'
  )
  if Youtube::ChannelFetcher.configured?
    octokloof_channel_result = Youtube::ChannelFetcher.call('UCdqOdd7ikkf1dJSZjq-syoQ')
    octokloof_channel.apply_youtube_data(octokloof_channel_result.data, overwrite: true) if octokloof_channel_result.success?
  end
  octokloof_channel.save!
  puts "Seeded Channel: #{octokloof_channel.handle} (#{octokloof_channel.name})"
end

aiaugmented_channel = Channel.where('LOWER(handle) = ?', '@aiaugmented').first ||
                      Channel.find_by(youtube_channel_id: 'UCv0KS_Ux9Xp7V45TcqCVM4w')

if aiaugmented_channel.nil?
  aiaugmented_channel = Channel.new(
    handle: '@aiaugmented',
    name: 'AI Augmented',
    youtube_channel_id: 'UCv0KS_Ux9Xp7V45TcqCVM4w',
    url: 'https://www.youtube.com/@aiaugmented',
    description: 'The YouTube channel for Obelisk Software, showing business owners how to create AI automations across marketing, sales and operations with a no-nonsense Lean-Agile approach.'
  )
  if Youtube::ChannelFetcher.configured?
    aiaugmented_channel_result = Youtube::ChannelFetcher.call('UCv0KS_Ux9Xp7V45TcqCVM4w')
    aiaugmented_channel.apply_youtube_data(aiaugmented_channel_result.data, overwrite: true) if aiaugmented_channel_result.success?
  end
  aiaugmented_channel.save!
  puts "Seeded Channel: #{aiaugmented_channel.handle} (#{aiaugmented_channel.name})"
end

aiquest_channel = Channel.where('LOWER(handle) = ?', '@aiquestofficial').first ||
                  Channel.find_by(youtube_channel_id: 'UCDuTghxm8Ac_UFj7sw-Va3A')

if aiquest_channel.nil?
  aiquest_channel = Channel.new(
    handle: '@aiquestofficial',
    name: 'AI Quest',
    youtube_channel_id: 'UCDuTghxm8Ac_UFj7sw-Va3A',
    url: 'https://www.youtube.com/@aiquestofficial',
    description: 'Exploring the latest AI tools you can use right now, demystifying the technology and answering the questions around it.'
  )
  if Youtube::ChannelFetcher.configured?
    aiquest_channel_result = Youtube::ChannelFetcher.call('UCDuTghxm8Ac_UFj7sw-Va3A')
    aiquest_channel.apply_youtube_data(aiquest_channel_result.data, overwrite: true) if aiquest_channel_result.success?
  end
  aiquest_channel.save!
  puts "Seeded Channel: #{aiquest_channel.handle} (#{aiquest_channel.name})"
end

mervinpraison_channel = Channel.where('LOWER(handle) = ?', '@mervinpraison').first ||
                        Channel.find_by(youtube_channel_id: 'UCWTyktbw5JYoSBduu8LsBgQ')

if mervinpraison_channel.nil?
  mervinpraison_channel = Channel.new(
    handle: '@mervinpraison',
    name: 'Mervin Praison',
    youtube_channel_id: 'UCWTyktbw5JYoSBduu8LsBgQ',
    url: 'https://www.youtube.com/@mervinpraison',
    description: 'Practical AI, agent and developer tooling tutorials.'
  )
  if Youtube::ChannelFetcher.configured?
    mervinpraison_channel_result = Youtube::ChannelFetcher.call('UCWTyktbw5JYoSBduu8LsBgQ')
    mervinpraison_channel.apply_youtube_data(mervinpraison_channel_result.data, overwrite: true) if mervinpraison_channel_result.success?
  end
  mervinpraison_channel.save!
  puts "Seeded Channel: #{mervinpraison_channel.handle} (#{mervinpraison_channel.name})"
end

siddhcut_channel = Channel.where('LOWER(handle) = ?', '@siddhcut').first ||
                   Channel.find_by(youtube_channel_id: 'UCMNV7ktfnNBVuRPxq67ZT-g')

if siddhcut_channel.nil?
  siddhcut_channel = Channel.new(
    handle: '@siddhcut',
    name: 'siddhcut',
    youtube_channel_id: 'UCMNV7ktfnNBVuRPxq67ZT-g',
    url: 'https://www.youtube.com/@siddhcut',
    description: 'New tech, open tools, and honest coding workflows cut fast with zero fluff; testing AI editors, developer tools, automation tricks and viral tech claims to show what actually works in real builds.'
  )
  if Youtube::ChannelFetcher.configured?
    siddhcut_channel_result = Youtube::ChannelFetcher.call('UCMNV7ktfnNBVuRPxq67ZT-g')
    siddhcut_channel.apply_youtube_data(siddhcut_channel_result.data, overwrite: true) if siddhcut_channel_result.success?
  end
  siddhcut_channel.save!
  puts "Seeded Channel: #{siddhcut_channel.handle} (#{siddhcut_channel.name})"
end

mohsin_channel = Channel.where('LOWER(handle) = ?', '@mohsindecodestech').first ||
                 Channel.find_by(youtube_channel_id: 'UCt1r_0y20tEcLxIQMiFHaKA')

if mohsin_channel.nil?
  mohsin_channel = Channel.new(
    handle: '@mohsindecodestech',
    name: 'Mohsin Decodes',
    youtube_channel_id: 'UCt1r_0y20tEcLxIQMiFHaKA',
    url: 'https://www.youtube.com/@mohsindecodestech',
    description: 'Complete application tutorials with full source code: watch the build, subscribe, download the project, plus custom development by Mohsin Decodes.'
  )
  if Youtube::ChannelFetcher.configured?
    mohsin_channel_result = Youtube::ChannelFetcher.call('UCt1r_0y20tEcLxIQMiFHaKA')
    mohsin_channel.apply_youtube_data(mohsin_channel_result.data, overwrite: true) if mohsin_channel_result.success?
  end
  mohsin_channel.save!
  puts "Seeded Channel: #{mohsin_channel.handle} (#{mohsin_channel.name})"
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

puts 'Seeding YT-Videos Video & Prompts for q-byvKZSEn0...'

historical_video = Video.find_or_initialize_by(youtube_video_id: 'q-byvKZSEn0')
historical_video.channel ||= marshallai_channel
historical_video.category ||= ai_studio_category
historical_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  hist_result = Youtube::VideoFetcher.call('q-byvKZSEn0')
  if hist_result.success?
    historical_video.apply_youtube_data(hist_result.data, overwrite: true)
    historical_video.channel ||= marshallai_channel
    historical_video.category ||= ai_studio_category
    historical_video.save!
    puts "Synced Video live from YouTube: #{historical_video.title} (#{historical_video.formatted_duration}, #{historical_video.view_count} views)"
  else
    historical_video.title = historical_video.title.presence || 'Create Viral Historical Animated Shorts With FREE AI Skill (Full Tutorial).'
    historical_video.url = historical_video.url.presence || 'https://www.youtube.com/watch?v=q-byvKZSEn0'
    historical_video.duration_seconds ||= 265
    historical_video.save!
  end
else
  historical_video.title = historical_video.title.presence || 'Create Viral Historical Animated Shorts With FREE AI Skill (Full Tutorial).'
  historical_video.url = historical_video.url.presence || 'https://www.youtube.com/watch?v=q-byvKZSEn0'
  historical_video.duration_seconds ||= 265
  historical_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Upload & Activate Skill File in Gemini Task Mode',
    timestamp_seconds: 73,
    content: 'upload this skill file',
    notes: 'Attach either skill file from Google Drive (https://drive.google.com/file/d/1jfg00MBxnqZ4_qV3dHN37gAjwz-ppgLJ/view?usp=drive_link — "skill.md 1st Video Style.rar" or "skill.md 2nd Video Style.zip") in Google Gemini Task mode with Gemini 4 Neon (deeper analysis enabled). Spoken voiceover at 1:06 says "use the skill file"; verbatim on-screen prompt at 1:13 is "upload this skill file".'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Generate 10 Viral Historical Map Animation Ideas',
    timestamp_seconds: 92,
    content: 'Give me 10 viral historical map animation ideas for a vertical short" or "Create a timed script and storyboard for a 2.5D historical map video about the Battle of Red Cliffs.',
    notes: 'Shown in the Gemini prompt bubble at 1:32 right above Gemini\'s list of 10 historical topic concepts (copied from the skill file\'s example prompts).'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Generate Timed Script & 12-Scene Storyboard from Selected Topic',
    timestamp_seconds: 95,
    content: <<~TEXT.strip,
      How One Giant Iron Chain Accidentally Burned an Entire Empire's Navy (Battle of Red Cliffs, 208 AD)
      Cold-Open Hook (00:00–00:10): Cao Cao's northern soldiers were so seasick on the Yangtze that he bolted his entire fleet together—turning his invincible navy into one giant floating bonfire.
      Visual Map & Sprite Gag: Seasick green-tinted peg-doll soldiers wobbling on rocking river warships while iron chain links sequentially snap-lock hull to hull, followed by covered fire-boats gliding across moonlit water and alpha-composited flame clusters sweeping the locked hulls.
    TEXT
    notes: 'Copy and paste your chosen topic from Gemini\'s generated list (or highlight and click "Ask Gemini") to automatically generate the full timed voiceover script, narration text, and 12-scene storyboard.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Upload ElevenLabs Voiceover & Render Final Video',
    timestamp_seconds: 161,
    content: 'HERE IS THE VOICE OVER RENDER THE VIDEO',
    notes: 'First generate and download the voiceover MP3 in ElevenLabs (demo uses "Josh - Teacher for Kids" with Eleven v4 at 2:20), upload the MP3 in Gemini Task mode, then send this prompt (spoken at 2:36 as "here\'s the voice over. Render the video"). Repeat the same workflow with the 2nd skill file (3:59) for the alternate character style.'
  }
].each do |attrs|
  prompt = historical_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for l2LzqRTeGc0...'

paper_video = Video.find_or_initialize_by(youtube_video_id: 'l2LzqRTeGc0')
paper_video.channel ||= lizaai_channel
paper_video.category ||= ai_studio_category
paper_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  paper_result = Youtube::VideoFetcher.call('l2LzqRTeGc0')
  if paper_result.success?
    paper_video.apply_youtube_data(paper_result.data, overwrite: true)
    paper_video.channel ||= lizaai_channel
    paper_video.category ||= ai_studio_category
    paper_video.save!
    puts "Synced Video live from YouTube: #{paper_video.title} (#{paper_video.formatted_duration}, #{paper_video.view_count} views)"
  else
    paper_video.title = paper_video.title.presence || 'I Made VIRAL Paper Animation Videos Using Gemini 4 Neon (FREE Skill File)'
    paper_video.url = paper_video.url.presence || 'https://www.youtube.com/watch?v=l2LzqRTeGc0'
    paper_video.duration_seconds ||= 384
    paper_video.save!
  end
else
  paper_video.title = paper_video.title.presence || 'I Made VIRAL Paper Animation Videos Using Gemini 4 Neon (FREE Skill File)'
  paper_video.url = paper_video.url.presence || 'https://www.youtube.com/watch?v=l2LzqRTeGc0'
  paper_video.duration_seconds ||= 384
  paper_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Step 1: Load Paper Animation Skill File in Gemini 4 Neon',
    timestamp_seconds: 186,
    content: 'Load skill.',
    notes: 'Download the free skill file ("paper-animation-explainer-skill", YAML name: paper-animation-explainer) from Google Drive: https://drive.google.com/drive/folders/13IQWKEgOsTCRNDruooedmKfqJwoOWOuG — Open Google Gemini, switch from Chat to Task, choose Deeper analysis (Gemini 4 Neon), upload the skill file, and send "Load skill." Gemini returns 12 real stories in 2 sections (Section A: trending news from the last 12 months with sources; Section B: evergreen stories).'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Step 2a: Select Story Idea from Section A or B',
    timestamp_seconds: 225,
    content: "Let's go with idea 4 from Section A, The Day Wall Street Lost $3 Trillion Over AI Data Centers.",
    notes: "Replace with whichever numbered idea you pick from Gemini's Section A (trending news) or Section B (evergreen stories)."
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Step 2b: Choose Video Length & Narrator Pace',
    timestamp_seconds: 230,
    content: '1 minute, fast pace.',
    notes: 'Specify desired runtime (1 to 12 minutes) and narration pace. Gemini then fact-checks every date and number with sources and drafts the full voiceover script.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Step 2c: Approve Script & Request Clean Voiceover Block',
    timestamp_seconds: 238,
    content: 'Approved. Give me the voiceover without tags, in one block, so I can copy it.',
    notes: 'Outputs a single plaintext narration block without stage/timing tags so you can paste it straight into Fish Audio (public voice "Narrator" demoed at 4:07) or ElevenLabs and download the MP3.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Step 4: Upload Voiceover MP3 & Generate Character Sheet',
    timestamp_seconds: 261,
    content: 'This is the voiceover.',
    notes: 'Upload your generated voiceover MP3 (e.g. narracao-wallstreet.mp3) back into the same Gemini Task chat and send this prompt. Gemini transcribes the audio word-for-word and builds a paper-cutout character sheet (5 real-person characters in the demo). Reply "Approved." (at 4:25) once you like the characters to advance to the storyboard.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Step 5: Approve Storyboard & Render Final 1080p Paper Animation',
    timestamp_seconds: 278,
    content: 'Approved.',
    notes: 'After reviewing the scene-by-scene storyboard (16 scenes with rooms, characters, and on-screen text), send "Approved." to start the automatic render (~8m 25s in the demo for a 73.5s 1920x1080 30 fps H.264 MP4 with -14 LUFS AAC audio).'
  }
].each do |attrs|
  prompt = paper_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for Q4jdvtrZzpI...'

tasks_video = Video.find_or_initialize_by(youtube_video_id: 'Q4jdvtrZzpI')
tasks_video.channel ||= simpletivity
tasks_video.category ||= ai_studio_category
tasks_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  tasks_result = Youtube::VideoFetcher.call('Q4jdvtrZzpI')
  if tasks_result.success?
    tasks_video.apply_youtube_data(tasks_result.data, overwrite: true)
    tasks_video.channel ||= simpletivity
    tasks_video.category ||= ai_studio_category
    tasks_video.save!
    puts "Synced Video live from YouTube: #{tasks_video.title} (#{tasks_video.formatted_duration}, #{tasks_video.view_count} views)"
  else
    tasks_video.title = tasks_video.title.presence || 'How to use Gemini Tasks - Tutorial for Beginners'
    tasks_video.url = tasks_video.url.presence || 'https://www.youtube.com/watch?v=Q4jdvtrZzpI'
    tasks_video.duration_seconds ||= 519
    tasks_video.save!
  end
else
  tasks_video.title = tasks_video.title.presence || 'How to use Gemini Tasks - Tutorial for Beginners'
  tasks_video.url = tasks_video.url.presence || 'https://www.youtube.com/watch?v=Q4jdvtrZzpI'
  tasks_video.duration_seconds ||= 519
  tasks_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Audit Recurring Subscriptions, Build Google Sheet & Draft Discount Emails',
    timestamp_seconds: 184,
    content: "Search my emails from the past 90 days for recurring subscription payments. Create a Google Sheet showing the service, cost, billing frequency and next renewal date, if available. Create a draft email reply to all of these services inquiring about a discount or loyalty benefit. Don't send.",
    notes: 'Run in Google Gemini Task mode (after enabling the Google Workspace connector under Customize -> Connectors at 0:37). Adding "Don\'t send." at the end acts as an extra safety protocol so you can proofread the generated Gmail drafts before sending (reviewed at 5:05).'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Convert Task into a Monthly Scheduled Task',
    timestamp_seconds: 387,
    content: 'Turn this into a scheduled task that runs on the 1st of each month.',
    notes: 'Follow-up in the same Gemini Task chat to automate the workflow recurringly. Opens the right-hand schedule panel (6:59) where you can edit the Name ("Track monthly recurring subscriptions"), Plan, Repeat (Daily/Weekly/Monthly/Yearly/Once), Day (1st), Time (Daytime/Overnight/Evening), and End date. Manage, pause, run now, or delete later from the left sidebar -> Scheduled (7:29).'
  }
].each do |attrs|
  prompt = tasks_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for Gb2338YH_d8...'

skills_video = Video.find_or_initialize_by(youtube_video_id: 'Gb2338YH_d8')
skills_video.channel ||= ai2play_channel
skills_video.category ||= ai_studio_category
skills_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  skills_result = Youtube::VideoFetcher.call('Gb2338YH_d8')
  if skills_result.success?
    skills_video.apply_youtube_data(skills_result.data, overwrite: true)
    skills_video.channel ||= ai2play_channel
    skills_video.category ||= ai_studio_category
    skills_video.save!
    puts "Synced Video live from YouTube: #{skills_video.title} (#{skills_video.formatted_duration}, #{skills_video.view_count} views)"
  else
    skills_video.title = skills_video.title.presence || 'Gemini Skills: Full Tutorial for Beginners + Free Skills'
    skills_video.url = skills_video.url.presence || 'https://www.youtube.com/watch?v=Gb2338YH_d8'
    skills_video.duration_seconds ||= 700
    skills_video.save!
  end
else
  skills_video.title = skills_video.title.presence || 'Gemini Skills: Full Tutorial for Beginners + Free Skills'
  skills_video.url = skills_video.url.presence || 'https://www.youtube.com/watch?v=Gb2338YH_d8'
  skills_video.duration_seconds ||= 700
  skills_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Your First Skill: Watercolor Lighthouse (@painting-studio)',
    timestamp_seconds: 142,
    content: '@painting-studio a lighthouse on a cliff on a stormy evening, watercolor',
    notes: 'Download the 8 free skills pack + template ("my-first-skill") from https://ai2play.net/gemini-skills.html (painting-studio, photo-studio, card-maker, flow-prompt-helper, room-makeover, product-photo, old-photo-restore, headshot). Upload the ZIP under More -> Customize -> Skills -> Create -> Upload, then invoke with @ in a New chat.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Test Custom Skill (@coloring-pages)',
    timestamp_seconds: 241,
    content: '@coloring-pages a cat in a garden',
    notes: 'Tested with v1 instructions (4:01, came out too wide and detailed) and again with revised v2 instructions (4:39, produced the clean 3:4 vertical cat with sunflowers and bold lines).'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Build Your Own Skill: coloring-pages (v2 Instructions)',
    timestamp_seconds: 276,
    content: <<~TEXT.strip,
      Name: coloring-pages
      Description: Makes black and white coloring pages for children. Use it when I ask for a coloring page.

      Instructions:
      You make one coloring page for young children to print and color.
      - A tall portrait page, 3:4, like a sheet of paper.
      - Bold, thick black outlines on white, like a coloring book for five-year-olds.
      - One big cute subject that fills the middle of the page, with only two or three simple things around it.
      - Big, simple shapes with wide empty spaces inside them, ready to color.
    TEXT
    notes: 'Created via Skills -> Create -> Create manually. Refined from v1 (4:17) by making the 3:4 aspect ratio, bold outlines, and wide empty spaces concrete and plain.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Auto-Trigger Test (Without @ Skill Tag)',
    timestamp_seconds: 292,
    content: 'Paint me a cosy cottage with a flower garden, in impasto.',
    notes: 'Testing whether Gemini auto-triggers a matching skill from its description without @. Creator notes auto-triggering did not clearly happen, so always type @ to be sure.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Free Skills Pack: @photo-studio (Hot Chocolate)',
    timestamp_seconds: 401,
    content: '@photo-studio a cup of hot chocolate with marshmallows on a snowy windowsill',
    notes: 'Uses the photo-studio skill (10 photo styles: portrait, food, product, landscape, etc.). At 5:45, the creator also shows editing SKILL.md in Notepad to change "Wide 16:9" to "Vertical 9:16" for phone photos.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Free Skills Pack: @card-maker (Birthday Card)',
    timestamp_seconds: 416,
    content: '@card-maker A birthday card for my granddaughter Emma, she turns 6 and she loves foxes.',
    notes: 'Generates birthday cards, invitations, and holiday cards with accurate spelling. Also note the 4 photo-editing skills shown at 7:46-8:21 (upload a photo with +): room-makeover ("warm Japandi"), product-photo (2 clean shop photos on white + real place), old-photo-restore ("natural colour"), and headshot.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Free Skills Pack: @flow-prompt-helper (Google Flow Prompt)',
    timestamp_seconds: 434,
    content: '@flow-prompt-helper a fox reading a book under an apple tree',
    notes: 'Outputs a detailed plaintext image prompt ready to copy and paste into Google Flow (Image) instead of generating the image directly in Gemini.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Combine Skills (Stacking): @painting-studio + @card-maker',
    timestamp_seconds: 535,
    content: '@painting-studio @card-maker A birthday card for my granddaughter Emma, she turns 6 and she loves foxes. Paint it in watercolor.',
    notes: 'Stacks two skills in one message: @card-maker handles card layout and accurate text spelling while @painting-studio brings the vertical watercolor painting style.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Follow-Up Fix #1: Remove Frame, Sign & Signature',
    timestamp_seconds: 625,
    content: 'Remove the wooden frame, the sign and the signature. Keep everything else the same.',
    notes: 'Where skills struggle: when @painting-studio ignores its "no frame and no signature" rule, send a direct follow-up fix. Removed the wooden frame and sign text, leaving only the tiny corner signature.'
  },
  {
    position: 10,
    prompt_type: 'text',
    title: 'Follow-Up Fix #2: Remove Remaining Corner Signature',
    timestamp_seconds: 636,
    content: 'Remove only the small signature in the bottom right corner. Keep everything else the same.',
    notes: 'Focused second follow-up when a multi-part edit misses one small detail; cleanly removed the remaining signature. Note: Create video, Create music, Canvas, Deep Research, and Guided Learning do not support skills yet (10:43).'
  }
].each do |attrs|
  prompt = skills_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for -jWRjgzTXpI...'

creatures_video = Video.find_or_initialize_by(youtube_video_id: '-jWRjgzTXpI')
creatures_video.channel ||= ai2play_channel
creatures_video.category ||= ai_studio_category
creatures_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  creatures_result = Youtube::VideoFetcher.call('-jWRjgzTXpI')
  if creatures_result.success?
    creatures_video.apply_youtube_data(creatures_result.data, overwrite: true)
    creatures_video.channel ||= ai2play_channel
    creatures_video.category ||= ai_studio_category
    creatures_video.save!
    puts "Synced Video live from YouTube: #{creatures_video.title} (#{creatures_video.formatted_duration}, #{creatures_video.view_count} views)"
  else
    creatures_video.title = creatures_video.title.presence || "Invent Creatures That Don't Exist: 4 Free Gemini Skills"
    creatures_video.url = creatures_video.url.presence || 'https://www.youtube.com/watch?v=-jWRjgzTXpI'
    creatures_video.duration_seconds ||= 510
    creatures_video.save!
  end
else
  creatures_video.title = creatures_video.title.presence || "Invent Creatures That Don't Exist: 4 Free Gemini Skills"
  creatures_video.url = creatures_video.url.presence || 'https://www.youtube.com/watch?v=-jWRjgzTXpI'
  creatures_video.duration_seconds ||= 510
  creatures_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Roll the Dice: Invent a Creature (@wildlife-from-another-world)',
    timestamp_seconds: 136,
    content: "@wildlife-from-another-world 6 2 5 4. Follow the skill's steps.",
    notes: 'Download all 4 free creature skills from https://ai2play.net/gemini-creature-skills.html (wildlife-from-another-world, same-creature-new-shot, plants-from-another-world, field-guide-page). Always start a new chat, type @ to pick the skill, and end with "Follow the skill\'s steps." so Gemini does not ignore the skill. Dice 1-4 pick Body, Skin/Size, Head, and Home.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Describe Your Own Creature Idea (No Dice)',
    timestamp_seconds: 191,
    content: "@wildlife-from-another-world A cute and majestic furry mammal that looks like no animal on Earth: soft lilac fur with dark stripes like a tiger, big dark eyes, ears like open fans, and a long tail that ends in a fan of feathers. Follow the skill's steps.",
    notes: 'Your own words override the dice. You can also name a custom planet (e.g. "a swamp planet") or ask to mix two animals (e.g. an owl and a lion).'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Troubleshooting Example: Blank Reply or Text Over Image',
    timestamp_seconds: 221,
    content: <<~TEXT.strip,
      @wildlife-from-another-world A cute and majestic furry creature. 1 1 4 6. Follow the skill's steps.

      (Floating variant at 3:55):
      @wildlife-from-another-world A cute and majestic furry creature that floats. 6 1 4 6. Follow the skill's steps.
    TEXT
    notes: 'If Gemini returns no image/blank reply (3:41) or prints the description text over the image (3:55), DO start a new chat and send the exact same message again—DO NOT retry in the same chat because Gemini may forget the skill.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'In-Chat Fix: Replace One Wrong Detail (Alien Plants)',
    timestamp_seconds: 246,
    content: <<~TEXT.strip,
      Keep everything exactly the same: the animal, its pose, the camera and the light.

      Change only the purple mushrooms in front: make them plants that do not grow on Earth.
    TEXT
    notes: 'When only one detail in the generated image looks too Earth-like, send a targeted follow-up in the same chat telling Gemini exactly what to keep and what to change.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Same Creature, New Shot (@same-creature-new-shot)',
    timestamp_seconds: 267,
    content: "@same-creature-new-shot Show it hunting. Follow the skill's steps.",
    notes: 'Start a new chat and attach your original generated creature image via + (always start from the first image, not a copy of a copy). Other prompt options shown at 4:48: "A close-up.", "With its young.", "A herd.", "Running at the camera.", "At night."'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Plants From Another World (@plants-from-another-world)',
    timestamp_seconds: 352,
    content: "@plants-from-another-world 2 5 1 4, but it grows in a misty jungle full of mossy branches. Follow the skill's steps.",
    notes: "Uses the same 4-dice system (Shape, Surface, Behavior/Lives, Home) while overriding Die 4 with your creature's habitat so animal and plant images match the same alien world."
  },
  {
    position: 7,
    prompt_type: 'text',
    title: "Explorer's Notebook Illustration (@field-guide-page)",
    timestamp_seconds: 370,
    content: "@field-guide-page Make a field guide page. Follow the skill's steps.",
    notes: "Start a new chat, attach your original creature image via +, and run @field-guide-page to generate a watercolor-and-ink explorer's notebook page. Proofread the AI-generated handwriting before printing."
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Create Your Own Copy of a Skill (Edit with Gemini)',
    timestamp_seconds: 405,
    content: 'Make a copy of this skill called my-creatures. Keep everything the same, but change the six HOME lines of DIE 4 to these six places, written in the same style: 1 floating islands held up by giant roots, 2 a canyon of pink salt, 3 a forest of giant blue mushrooms, 4 a black sand beach under two moons, 5 hot springs steaming in the snow, 6 a field of red grass under a purple sky.',
    notes: 'Open the three-dot menu next to wildlife-from-another-world -> Edit with Gemini to customize a copy with your own dice options while keeping the original skill untouched.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Test Your Custom Skill Copy (@my-creatures)',
    timestamp_seconds: 428,
    content: "@my-creatures 6 2 5 4. Follow the skill's steps.",
    notes: 'Reuses the same dice roll (6 2 5 4) from Skill 1: dice 1-3 keep the same body/skin/head while Die 4 now pulls from your custom HOME list ("a black sand beach under two moons").'
  }
].each do |attrs|
  prompt = creatures_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for gV9s4FMi7_Q...'

opencode_video = Video.find_or_initialize_by(youtube_video_id: 'gV9s4FMi7_Q')
opencode_video.channel ||= lizaai_channel
opencode_video.category ||= ai_studio_category
opencode_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  opencode_result = Youtube::VideoFetcher.call('gV9s4FMi7_Q')
  if opencode_result.success?
    opencode_video.apply_youtube_data(opencode_result.data, overwrite: true)
    opencode_video.channel ||= lizaai_channel
    opencode_video.category ||= ai_studio_category
    opencode_video.save!
    puts "Synced Video live from YouTube: #{opencode_video.title} (#{opencode_video.formatted_duration}, #{opencode_video.view_count} views)"
  else
    opencode_video.title = opencode_video.title.presence || 'I Made 3D Animated Shorts Using ONLY OpenCode, 100% FREE (FREE Skill File)'
    opencode_video.url = opencode_video.url.presence || 'https://www.youtube.com/watch?v=gV9s4FMi7_Q'
    opencode_video.duration_seconds ||= 352
    opencode_video.save!
  end
else
  opencode_video.title = opencode_video.title.presence || 'I Made 3D Animated Shorts Using ONLY OpenCode, 100% FREE (FREE Skill File)'
  opencode_video.url = opencode_video.url.presence || 'https://www.youtube.com/watch?v=gV9s4FMi7_Q'
  opencode_video.duration_seconds ||= 352
  opencode_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Step 2: One-Time Skill Setup in OpenCode (liza-3d-shorts.zip)',
    timestamp_seconds: 187,
    content: 'Set up the skill file',
    notes: 'Download liza-3d-shorts.zip from https://drive.google.com/drive/folders/1UmjpsYurJHeAeAzGedwDprrUX7jpVlcL and install OpenCode Desktop from https://opencode.ai. In OpenCode (Build mode), select a Free model (demo uses Big Pickle), click + -> Images and files to attach liza-3d-shorts.zip, and send "Set up the skill file". Installs local Kokoro TTS, Whisper captions, Python, ffmpeg, and runs a self-test across all 3 3D styles (~2m 48s one-time setup).'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Step 3: Start a New 3D Short Session (@liza-3d-shorts)',
    timestamp_seconds: 213,
    content: '@liza-3d-shorts make a short',
    notes: 'Start a New session in OpenCode after setup passes, type @liza-3d-shorts make a short, and submit. Triggers 5 interactive setup questions: (1) Topic ("Suggest 3 topics (Recommended)"), (2) Visual style ("What Happens To Your Body 3D" — also available: "Funny True Story 3D", "Unsolved Mystery 3D"), (3) Length ("30 seconds"), (4) Voice ("AI voice (free, local)"), and (5) Music ("Yes, code-made music (Recommended)").'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Step 4a: Pick One of the 3 Real Stories',
    timestamp_seconds: 248,
    content: 'Swallowed Gum',
    notes: 'Selected via OpenCode\'s interactive radio prompt from the 3 suggested body stories (Swallowed Gum, Held Sneeze, Drinking Seawater) — or pick "Type your own answer..." to supply a custom topic. OpenCode verifies facts on Wikipedia and Scientific American and writes a timed 9-shot plan.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Step 4b: Approve the Shot Plan & Render Final 3D MP4',
    timestamp_seconds: 258,
    content: 'Build it (Recommended)',
    notes: 'Submit "Build it (Recommended)" (or choose "Change something" to revise script/shots/voice/music). Automatically generates Kokoro local voice (am_michael at 1.05x), Whisper word-level captions, code-made music (pulse), 9 preview frames, and renders the final 1080x1920 30 fps MP4 (~42s render in the demo).'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Recovery Prompt: Resume After "Free usage limit reached."',
    timestamp_seconds: 277,
    content: 'continue',
    notes: 'If OpenCode pauses mid-build with "Free usage limit reached.", your project progress is already saved on disk. Open the model menu, switch to another Free model (e.g. DeepSeek V4.1 Flash, MiMo-V2.6-Flash, Nemotron 3.5 Super VL, etc.), and type "continue" so it picks up right where it stopped.'
  }
].each do |attrs|
  prompt = opencode_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for nP8n-iOhauQ...'

oop_skills_video = Video.find_or_initialize_by(youtube_video_id: 'nP8n-iOhauQ')
oop_skills_video.channel ||= oopcoders_channel
oop_skills_video.category ||= ai_studio_category
oop_skills_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  oop_result = Youtube::VideoFetcher.call('nP8n-iOhauQ')
  if oop_result.success?
    oop_skills_video.apply_youtube_data(oop_result.data, overwrite: true)
    oop_skills_video.channel ||= oopcoders_channel
    oop_skills_video.category ||= ai_studio_category
    oop_skills_video.save!
    puts "Synced Video live from YouTube: #{oop_skills_video.title} (#{oop_skills_video.formatted_duration}, #{oop_skills_video.view_count} views)"
  else
    oop_skills_video.title = oop_skills_video.title.presence || 'Gemini Skills Explained: Find, Use, and Create Custom Skills'
    oop_skills_video.url = oop_skills_video.url.presence || 'https://www.youtube.com/watch?v=nP8n-iOhauQ'
    oop_skills_video.duration_seconds ||= 794
    oop_skills_video.save!
  end
else
  oop_skills_video.title = oop_skills_video.title.presence || 'Gemini Skills Explained: Find, Use, and Create Custom Skills'
  oop_skills_video.url = oop_skills_video.url.presence || 'https://www.youtube.com/watch?v=nP8n-iOhauQ'
  oop_skills_video.duration_seconds ||= 794
  oop_skills_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Custom Skill Instructions: Generate YouTube Metadata',
    timestamp_seconds: 140,
    content: <<~TEXT.strip,
      When I describe a video, generate 5 distinct, clickable YouTube title options and a description. Use this format: a Titles section with numbered options, then a Description section. Keep titles concise and curiosity-driven.
    TEXT
    notes: 'Reconstructed: the creator pastes instructions he had Gemini generate earlier, so the exact text is not shown. Skill anatomy: name (used as the @ target), description (lets Gemini auto-select the relevant skill), and instructions (workflow, formatting, preferences). Skill created manually as "Generate YouTube metadata".'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Use the Skill in a New Chat',
    timestamp_seconds: 231,
    content: "I'm creating a video about Gemini skills. In this video, we cover how to create, edit, and manage our own skills.",
    notes: 'Bring the skill in via the three-dot Use now option or by typing @ and selecting it. The skill returns five title ideas and a description in the format defined by its instructions.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Update the Skill with Gemini',
    timestamp_seconds: 290,
    content: "Can you update this skill where I'll have 10 title ideas instead of five?",
    notes: 'Open the skill\'s three-dot menu > Edit with Gemini. Gemini prefills a chat prompt; append your requested change and send. The skill then writes 10 distinct title options instead of 5.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Create a Second Skill: YouTube Description Link Manager',
    timestamp_seconds: 324,
    content: <<~TEXT.strip,
      Create a brand new skill named YouTube Description Link Manager. The job of this skill is to add useful links to the end of our YouTube description.
    TEXT
    notes: 'Ask Gemini to create the skill from chat. It works alongside the metadata skill: the first generates titles/description, the second appends useful links to the description.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Combine Two Skills on One Task',
    timestamp_seconds: 391,
    content: <<~TEXT.strip,
      I'm creating a YouTube tutorial about Gemini skills covering how to create, customize, combine, and reuse skills. Can you help me prepare the video for YouTube?
    TEXT
    notes: 'Bring both skills into one chat with @, then send this. The output includes generated titles, a description, and a links section appended by the second skill. Skills can be combined for a single workflow.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Use Approved Links from a Reference File',
    timestamp_seconds: 496,
    content: 'Use the approved links attached with the reference file.',
    notes: 'Reference-file workflow: replace the link-manager skill with an uploaded skill.md, activate it, then attach a text file of approved URLs via Add Files. The skill pulls real links from the reference file instead of example placeholders.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Use an Uploaded Community Post Skill',
    timestamp_seconds: 663,
    content: <<~TEXT.strip,
      Create me a YouTube community post about Gemini skills. Set the tone to professional, friendly, and straightforward.
    TEXT
    notes: 'Example of installing someone else\'s skill (Community Post Generator from GitHub > Create > Upload). Review third-party skills before use, preferably with ChatGPT or Gemini. The skill uses the video title plus a one-sentence description to write the post. skills.sh is a good directory for finding more.'
  }
].each do |attrs|
  prompt = oop_skills_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for irq-elQEHuY...'

slash_video = Video.find_or_initialize_by(youtube_video_id: 'irq-elQEHuY')
slash_video.channel ||= oopcoders_channel
slash_video.category ||= antigravity_category
slash_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  slash_result = Youtube::VideoFetcher.call('irq-elQEHuY')
  if slash_result.success?
    slash_video.apply_youtube_data(slash_result.data, overwrite: true)
    slash_video.channel ||= oopcoders_channel
    slash_video.category ||= antigravity_category
    slash_video.save!
    puts "Synced Video live from YouTube: #{slash_video.title} (#{slash_video.formatted_duration}, #{slash_video.view_count} views)"
  else
    slash_video.title = slash_video.title.presence || "Google Antigravity 2.0 Slash Commands Explained (Beginner's Guide)"
    slash_video.url = slash_video.url.presence || 'https://www.youtube.com/watch?v=irq-elQEHuY'
    slash_video.duration_seconds ||= 1036
    slash_video.save!
  end
else
  slash_video.title = slash_video.title.presence || "Google Antigravity 2.0 Slash Commands Explained (Beginner's Guide)"
  slash_video.url = slash_video.url.presence || 'https://www.youtube.com/watch?v=irq-elQEHuY'
  slash_video.duration_seconds ||= 1036
  slash_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: '/plan: Plan a Browser Tic-Tac-Toe Game',
    timestamp_seconds: 192,
    content: <<~TEXT.strip,
      Create me a simple browser-based tic-tac-toe game using HTML, CSS, and JavaScript. Include a reset button, win detection, and a score counter. Keep everything lightweight. Create an implementation plan before writing any code, and do not implement the game yet.
    TEXT
    notes: 'Slash /plan (description: "plan carefully before executing a task"). Run it inside an empty project folder so generated files land there. In 14 seconds Antigravity writes an implementation plan MD file with reset actions and a verification plan, letting you see where the agent is going before it changes anything — it does not build yet.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: '/grill-me: Interview Me to Add a Computer Opponent',
    timestamp_seconds: 319,
    content: <<~TEXT.strip,
      I\'m interested in adding a computer opponent to our Tic-Tac-Toe game. Review our existing Tic-Tac-Toe implementation plan that we just created. Before we build the game, I want to add a computer opponent. Ask me questions one at a time to clarify the requirements and do not write or execute the plan yet. After the interview, update the existing plan to include the new feature.
    TEXT
    notes: 'Slash /grill-me (description: "interview me to align on a plan"). It turns the tables and interviews you, one question at a time, to clarify requirements before building. In the demo it asked about player-vs-computer vs two-player, difficulty, who goes first, symbol choice, computer delay, and mid-game side switching, then revised the plan to include the feature.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: '/goal: Build the Updated Tic-Tac-Toe Game',
    timestamp_seconds: 478,
    content: <<~TEXT.strip,
      Implement our updated Tic-Tac-Toe implementation plan including the computer opponent. Build the application using HTML, CSS, and JavaScript. Then run the application, test the main game interactions, and fix any issues you find. Continue working until the requirements have been implemented and verified.
    TEXT
    notes: 'Slash /goal (description: "run until the specified goal is completely finished"). Unlike /plan, this is execution-focused: give it an objective/finish line and it changes files, runs tests, identifies problems and corrects them along the way. The demo picked Gemini 3.8 Flash and produced index.html, script and stylesheet; run with npm start at localhost:8080.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: '/learn: Capture a Reusable Project Rule',
    timestamp_seconds: 641,
    content: <<~TEXT.strip,
      Review our recent development session and capture the lesson that the project should use lightweight, dependency-free JavaScript with simple, readable code. Suggest an appropriate project rule and let me review it before saving.
    TEXT
    notes: 'Slash /learn (description: "reflect on recent successes and corrections to capture reusable skills and rules"). Use it instead of repeatedly correcting the same mistake. It writes a learning-proposal.md (about 26 seconds here); you review and approve it, and it then creates/updates gemini.md with the reusable rule for future tasks. Very useful on larger projects.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: '/browser: Test the Running Game and Screenshot',
    timestamp_seconds: 751,
    content: <<~TEXT.strip,
      Open our running Tic-Tac-Toe game, check that the interface displays correctly, test the reset buttons, and capture a screenshot.
    TEXT
    notes: 'Slash /browser (description: "invoke a browser agent for web test"). It opens a browser agent that visits localhost:8080, inspects the page, runs the requested checks, and returns a screenshot plus a walkthrough file listing what was verified and which tests passed.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: '/btw: Side Question Without Interrupting',
    timestamp_seconds: 843,
    content: 'What is the difference between local storage and session storage?',
    notes: 'Slash /btw ("by the way"): ask a quick side question without derailing the main conversation, instead of opening a second chat. It only appears when you are already in an active (non-empty) conversation.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: '/plugin: List Installed Plugins',
    timestamp_seconds: 946,
    content: 'Show me the available installed plugins.',
    notes: 'Slash /plugin (description: "how to manage and create plugins"). This example lists installed plugins. Related commands from the video: /boost (deeper reasoning + extra agents for hard bugs, paid plan) and /teamwork-preview (multiple agents on large migrations, paid plan).'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Automations: Schedule a Recurring Review',
    timestamp_seconds: 982,
    content: 'Review my unfinished development tasks every weekday morning.',
    notes: 'The old /schedule "scheduled task" feature is now Automations (found in the menu in the latest version). Automations run a task later on a recurring basis; this example reviews unfinished development tasks every weekday morning, and the Run now option executes an automation immediately. Also note commands differ between the desktop app, the standalone IDE and the CLI.'
  }
].each do |attrs|
  prompt = slash_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for 2rp-YftpafY...'

whatif_video = Video.find_or_initialize_by(youtube_video_id: '2rp-YftpafY')
whatif_video.channel ||= marshallai_channel
whatif_video.category ||= ai_studio_category
whatif_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  whatif_result = Youtube::VideoFetcher.call('2rp-YftpafY')
  if whatif_result.success?
    whatif_video.apply_youtube_data(whatif_result.data, overwrite: true)
    whatif_video.channel ||= marshallai_channel
    whatif_video.category ||= ai_studio_category
    whatif_video.save!
    puts "Synced Video live from YouTube: #{whatif_video.title} (#{whatif_video.formatted_duration}, #{whatif_video.view_count} views)"
  else
    whatif_video.title = whatif_video.title.presence || 'I Made "What If You Were Born" Videos With Gemini 4 Neon (Free Skill)'
    whatif_video.url = whatif_video.url.presence || 'https://www.youtube.com/watch?v=2rp-YftpafY'
    whatif_video.duration_seconds ||= 446
    whatif_video.save!
  end
else
  whatif_video.title = whatif_video.title.presence || 'I Made "What If You Were Born" Videos With Gemini 4 Neon (Free Skill)'
  whatif_video.url = whatif_video.url.presence || 'https://www.youtube.com/watch?v=2rp-YftpafY'
  whatif_video.duration_seconds ||= 446
  whatif_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Activate the What-If Skill File',
    timestamp_seconds: 233,
    content: 'Use the skill file.',
    notes: 'Open Google Gemini, click Task below the chat box, select Gemini 4 Neon, and upload the "What If You Were Born" skill file the creator sends after you comment "What If Animation" (the file is not a public download). Send this line to make Gemini analyze the skill and prepare the workflow. It then suggests story ideas across categories; for this tutorial the creator copied a suggested title and pasted it in, then selected a one-minute duration.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Extract the Voiceover Script',
    timestamp_seconds: 322,
    content: 'Give me the voiceover script.',
    notes: 'After the story and duration are chosen, Gemini writes the story details and the full narration. Send this to get the voiceover script in a clean block; copy it into ElevenLabs Text to Speech, pick a voice and generate/download the MP3.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Render the Video from the Voiceover MP3',
    timestamp_seconds: 394,
    content: 'This is the voiceover. Render the video.',
    notes: 'Return to the same Gemini chat, upload the ElevenLabs MP3, and send this. Gemini uses the narration as the foundation and generates the full animated video to match the story; it takes a few minutes, then download the finished file. The whole workflow starts from one MP3 plus the skill file.'
  }
].each do |attrs|
  prompt = whatif_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for Tx_UzNuy1_I...'

local_ai_video = Video.find_or_initialize_by(youtube_video_id: 'Tx_UzNuy1_I')
local_ai_video.channel ||= boombignose_channel
local_ai_video.category ||= antigravity_category
local_ai_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  local_ai_result = Youtube::VideoFetcher.call('Tx_UzNuy1_I')
  if local_ai_result.success?
    local_ai_video.apply_youtube_data(local_ai_result.data, overwrite: true)
    local_ai_video.channel ||= boombignose_channel
    local_ai_video.category ||= antigravity_category
    local_ai_video.save!
    puts "Synced Video live from YouTube: #{local_ai_video.title} (#{local_ai_video.formatted_duration}, #{local_ai_video.view_count} views)"
  else
    local_ai_video.title = local_ai_video.title.presence || 'ปูพื้นฐาน Local AI ใช้กับ Google Antigravity จบในคลิปเดียว'
    local_ai_video.url = local_ai_video.url.presence || 'https://www.youtube.com/watch?v=Tx_UzNuy1_I'
    local_ai_video.duration_seconds ||= 2589
    local_ai_video.save!
  end
else
  local_ai_video.title = local_ai_video.title.presence || 'ปูพื้นฐาน Local AI ใช้กับ Google Antigravity จบในคลิปเดียว'
  local_ai_video.url = local_ai_video.url.presence || 'https://www.youtube.com/watch?v=Tx_UzNuy1_I'
  local_ai_video.duration_seconds ||= 2589
  local_ai_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: '/swarm: หาเพลงเทรนด์ในไทย + หัวข้อแต่งเพลง',
    timestamp_seconds: 789,
    content: '/swarm หาเพลงที่กำลังเป็นกระแสในไทยตอนนี้ และเสนอหัวข้อสำหรับแต่งเพลง',
    notes: 'Reconstructed from the walkthrough (Thai). English: "/swarm find songs trending in Thailand right now and suggest topics for songwriting." Uses Antigravity Swarm mode so sub-agents search in parallel (about 9 seconds here). The creator notes Swarm is easier to understand than /teamwork, and warns that pairing it with Orchestrator duplicates similar tasks.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: '/grill-me: สัมภาษณ์สเปกเพลงก่อนแต่ง',
    timestamp_seconds: 1082,
    content: 'สัมภาษณ์ผมเกี่ยวกับสเปกเพลงที่ต้องการ ก่อนเริ่มแต่งเพลง',
    notes: 'Reconstructed (Thai). English: "Interview me about the song specs you need before you start composing." The description lists "Grill Me ถามสเปก เจนเพลงและภาพ MV" at 18:02. Use /grill-me so the agent asks for genre, mood, theme and other requirements first, then composes with YuE2 Studio; outputs are stored via Data Factory. The demo produced a Loy Krathong (ลอยกระทง) song timed to the festival.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'ทำ MV: ซีนละ 30 วินาที ให้เข้ากับเนื้อเพลง',
    timestamp_seconds: 2016,
    content: 'ทำ MV ซีนละ 30 วินาที ให้เข้ากับเนื้อหาเพลง',
    notes: 'Reconstructed (Thai). English: "Make an MV, 30 seconds per scene, matching the song content." He first tried "3 seconds per image" then revised to about 30 seconds per scene so images are not generated too frequently. Uses the built-in Nano Banana image generation; Swarm produced all 8 scenes with 5 sub-agents running in parallel.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'ตั้งออโตเมชัน: สร้างเพลงเมื่อมีเทรนด์',
    timestamp_seconds: 2152,
    content: 'ตั้งออโตเมชันให้ผมด้วย สร้างเพลงเมื่อมีเทรนด์กระแสมา ใช้โฟลว์เดิม',
    notes: 'Reconstructed (Thai). English: "Set up an automation for me too: create a song when there is a trend, using the existing flow." The flow waits for work from both the Hostinger VPS and the local Mac (two linked paths). Later he schedules it as weekly or daily around 18:00 (after work), naming the workflow "daily trend music song factory"; it can be enabled in Antigravity once the workflow runs successfully.'
  }
].each do |attrs|
  prompt = local_ai_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for 8usZww0acZk...'

swarm_video = Video.find_or_initialize_by(youtube_video_id: '8usZww0acZk')
swarm_video.channel ||= boombignose_channel
swarm_video.category ||= antigravity_category
swarm_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  swarm_result = Youtube::VideoFetcher.call('8usZww0acZk')
  if swarm_result.success?
    swarm_video.apply_youtube_data(swarm_result.data, overwrite: true)
    swarm_video.channel ||= boombignose_channel
    swarm_video.category ||= antigravity_category
    swarm_video.save!
    puts "Synced Video live from YouTube: #{swarm_video.title} (#{swarm_video.formatted_duration}, #{swarm_video.view_count} views)"
  else
    swarm_video.title = swarm_video.title.presence || 'Google Antigravity โหมด Swarm! ให้ AI หลายตัวช่วยสร้างแอปขายของ'
    swarm_video.url = swarm_video.url.presence || 'https://www.youtube.com/watch?v=8usZww0acZk'
    swarm_video.duration_seconds ||= 1507
    swarm_video.save!
  end
else
  swarm_video.title = swarm_video.title.presence || 'Google Antigravity โหมด Swarm! ให้ AI หลายตัวช่วยสร้างแอปขายของ'
  swarm_video.url = swarm_video.url.presence || 'https://www.youtube.com/watch?v=8usZww0acZk'
  swarm_video.duration_seconds ||= 1507
  swarm_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'สร้างแดชบอร์ดวิเคราะห์วิดีโอขายสินค้า (TikTok + Shopee)',
    timestamp_seconds: 332,
    content: 'สร้างแดชบอร์ดวิเคราะห์วิดีโอขายสินค้าจาก TikTok และ Shopee ดึงข้อมูลเทรนด์และฮุกใหม่ๆ อย่างต่อเนื่อง และให้รันบน VPS 24/7',
    notes: 'Reconstructed from the walkthrough (Thai). English: "Create a dashboard that analyzes product-sales videos from TikTok and Shopee, continuously pulls new trends/hooks, and runs 24/7 on a VPS." Built as a Knowledge Work project (folder on the Desktop) with Gemini 4 Neon at high effort and Orchestrator set to Carbon for handoff. Google\'s built-in search and video data were fed in; Google Workspace connectors (Docs, Sheets, Drive, Slides, Gmail) are available.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: '/goal: ตั้งเป้าที่วัดค่าได้ (โหลด < 5 วิ + UI 10 คะแนน)',
    timestamp_seconds: 706,
    content: 'ตั้ง goal: หน้าเว็บโหลดไม่เกิน 5 วินาที และมีตัวให้คะแนน UI จนถึง 10 คะแนน โดยเกณฑ์คือสีสันเข้ากับธีม ไม่มีปุ่มเยอะเกินไป และไม่มีตัวหนังสือเยอะเกินไป',
    notes: 'Reconstructed from the walkthrough (Thai). English: "Set a goal: the page loads in under 5 seconds, with a UI scorer until 10 points; criteria are colors matching the theme, not too many buttons, and not too much text." Key advice: use /goal with measurable conditions, not subjective "best/most beautiful," so the agent runs until it truly meets the target. The build also produces a Hook Score rating.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: '/grill-me: ตรวจแผนและหาประเด็นที่มองไม่เห็น',
    timestamp_seconds: 771,
    content: '/grill-me',
    notes: 'Literal command used. /grill-me interviews you and stress-tests whether the plan is actually good, pointing out aspects you may have missed (the creator describes it as a helpful challenger). Mentioned alongside /plan, /learn, /boost and /teamwork; /teamwork overlaps with Swarm + Orchestrator, while /boost speeds up Orchestrator runs. Turbo permission mode is used for speed, with a queue for concurrent jobs, plus Voice and Remote Control.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'เชื่อม Seeneo API สำหรับเจนรูปและวิดีโอ',
    timestamp_seconds: 927,
    content: 'เชื่อมต่อ Seeneo API ด้วยคีย์ที่ให้ไว้ เพื่อใช้สร้างรูปและวิดีโอสำหรับงานขายสินค้า',
    notes: 'Reconstructed from the walkthrough (Thai). English: "Connect to the Seeneo API with the provided key to generate images and videos for product-sales content." Seeneo (https://seeneo.ai/) acts as a harness that checks each generated video so credits/tokens produce usable quality; it can generate movies, videos and images. Create the API key, paste it into Antigravity/Gemini settings, and save. Testing credits cost about 150 baht. Other API platforms such as Carodata can be used the same way.'
  }
].each do |attrs|
  prompt = swarm_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for dSFTpEvyNzo...'

ascii_video = Video.find_or_initialize_by(youtube_video_id: 'dSFTpEvyNzo')
ascii_video.channel ||= boombignose_channel
ascii_video.category ||= antigravity_category
ascii_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  ascii_result = Youtube::VideoFetcher.call('dSFTpEvyNzo')
  if ascii_result.success?
    ascii_video.apply_youtube_data(ascii_result.data, overwrite: true)
    ascii_video.channel ||= boombignose_channel
    ascii_video.category ||= antigravity_category
    ascii_video.save!
    puts "Synced Video live from YouTube: #{ascii_video.title} (#{ascii_video.formatted_duration}, #{ascii_video.view_count} views)"
  else
    ascii_video.title = ascii_video.title.presence || 'ทำวิดีโอ ASCII ด้วย Google Antigravity อัตโนมัติ'
    ascii_video.url = ascii_video.url.presence || 'https://www.youtube.com/watch?v=dSFTpEvyNzo'
    ascii_video.duration_seconds ||= 1073
    ascii_video.save!
  end
else
  ascii_video.title = ascii_video.title.presence || 'ทำวิดีโอ ASCII ด้วย Google Antigravity อัตโนมัติ'
  ascii_video.url = ascii_video.url.presence || 'https://www.youtube.com/watch?v=dSFTpEvyNzo'
  ascii_video.duration_seconds ||= 1073
  ascii_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'ติดตั้ง n8n บน VPS ผ่าน Catalog',
    timestamp_seconds: 419,
    content: 'ติดตั้ง n8n บน VPS ผ่าน Catalog',
    notes: 'Reconstructed from the walkthrough (Thai). English: "Install n8n on the VPS via the Catalog." Workflow: enable Software Engineer mode in Antigravity settings to reveal Open IDE, create a Basic video project, open it in the IDE, choose Gemini 4 Neon at High thinking effort (no Orchestrator/Swarm for a single job), install the Hostinger extension and connect it, then let Antigravity install/reinstall n8n on the Docker VPS through the Catalog. The exact copy-ready commands live in the creator\'s Kruoop slides/course (linked in the description), not shown on screen.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'สร้าง n8n และเชื่อมต่อ MCP (Instance-level + OAuth)',
    timestamp_seconds: 614,
    content: 'สร้าง n8n และเชื่อมต่อ MCP แบบ Instance-level ด้วย OAuth',
    notes: 'Reconstructed from the walkthrough (Thai). English: "Create n8n and connect it to MCP using instance-level MCP with OAuth." In n8n open the settings/wrench icon and add an Instance-level MCP server, connect it with OAuth, then in Antigravity click Enable and sign in via Go to account. Once connected, the n8n workflow (ASCII render, video files, render code, optional music) can be driven from Antigravity and runs on the VPS.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'สร้าง Workflow ASCII Render + Container เรนเดอร์',
    timestamp_seconds: 819,
    content: 'สร้าง workflow ASCII Render และ container สำหรับเรนเดอร์บน VPS',
    notes: 'Reconstructed from the walkthrough (Thai). English: "Create the ASCII Render workflow and a container for rendering on the VPS." The pipeline renders ASCII frames with Python + Pillow and assembles video with ffmpeg, then sends renders to a dedicated Docker container on the same VPS as n8n (cost-effective: add more render containers on one host). An output folder is prepared automatically.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'สั่งเรนเดอร์ธีมคริสต์มาส + สุ่มธีมไม่ให้ซ้ำ',
    timestamp_seconds: 959,
    content: 'เรนเดอร์วิดีโอธีมคริสต์มาส และทำให้โค้ดสุ่มธีมโดยไม่ให้ซ้ำกัน',
    notes: 'Reconstructed from the walkthrough (Thai). English: "Render a Christmas-themed video and make the code randomize themes so they don\'t repeat." Tested after the first successful ASCII render; about 35 seconds to render plus 15 seconds for the test, producing a publishable clip. The workflow is set to receive data, but can instead use a schedule trigger (cron) to run in advance; finished videos can be posted to YouTube/Facebook/TikTok or sent to Telegram for a 24/7 channel.'
  }
].each do |attrs|
  prompt = ascii_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for xHX1Bs7lTPM...'

line_mini_video = Video.find_or_initialize_by(youtube_video_id: 'xHX1Bs7lTPM')
line_mini_video.channel ||= boombignose_channel
line_mini_video.category ||= antigravity_category
line_mini_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  line_mini_result = Youtube::VideoFetcher.call('xHX1Bs7lTPM')
  if line_mini_result.success?
    line_mini_video.apply_youtube_data(line_mini_result.data, overwrite: true)
    line_mini_video.channel ||= boombignose_channel
    line_mini_video.category ||= antigravity_category
    line_mini_video.save!
    puts "Synced Video live from YouTube: #{line_mini_video.title} (#{line_mini_video.formatted_duration}, #{line_mini_video.view_count} views)"
  else
    line_mini_video.title = line_mini_video.title.presence || 'สอนทำ LINE MINI App ด้วย Google Antigravity IDE'
    line_mini_video.url = line_mini_video.url.presence || 'https://www.youtube.com/watch?v=xHX1Bs7lTPM'
    line_mini_video.duration_seconds ||= 1156
    line_mini_video.save!
  end
else
  line_mini_video.title = line_mini_video.title.presence || 'สอนทำ LINE MINI App ด้วย Google Antigravity IDE'
  line_mini_video.url = line_mini_video.url.presence || 'https://www.youtube.com/watch?v=xHX1Bs7lTPM'
  line_mini_video.duration_seconds ||= 1156
  line_mini_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'แปลงเว็บร้านอาหารคลีนเป็น LINE MINI App',
    timestamp_seconds: 221,
    content: 'แปลงเว็บไซต์ร้านอาหารคลีนให้เป็น LINE MINI App พร้อมตั้งค่า PostgreSQL บน VPS และเชื่อม LINE Console ให้เป็น HTTPS',
    notes: 'Reconstructed from the walkthrough (Thai). English: "Convert the clean-food restaurant website into a LINE MINI App, set up PostgreSQL on the VPS, and connect the LINE Console over HTTPS." The goal: let customers view info, buy and book appointments inside LINE. LINE MINI App requires a website/domain served over HTTPS. The video builds on the previous episode\'s LINE OA and channel created in LINE Developers.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: '/swarm: แผน LINE MINI App (Postgres + LINE Console + HTTPS)',
    timestamp_seconds: 269,
    content: '/swarm',
    notes: 'The literal command used (about 4:29): switch to Gemini 4 Neon at high thinking effort, type slash + swarm, paste the prepared plan link and send. Three parallel agent teams then set up PostgreSQL/Postgres on the VPS, configure the LINE Console to point at it, and handle the HTTPS requirement. The database uses Diesel ORM and a mini-app UI is generated for LINE. A Hostinger connector/MCP installs Hermes + n8n, and one VPS runs multiple containers via Docker Manager. The exact prepared plan/prompt is gated in the creator\'s Kruoop materials.'
  }
].each do |attrs|
  prompt = line_mini_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for oeNGgRFsbxY...'

frontend_skill_video = Video.find_or_initialize_by(youtube_video_id: 'oeNGgRFsbxY')
frontend_skill_video.channel ||= pauljlipsky_channel
frontend_skill_video.category ||= antigravity_category
frontend_skill_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  frontend_result = Youtube::VideoFetcher.call('oeNGgRFsbxY')
  if frontend_result.success?
    frontend_skill_video.apply_youtube_data(frontend_result.data, overwrite: true)
    frontend_skill_video.channel ||= pauljlipsky_channel
    frontend_skill_video.category ||= antigravity_category
    frontend_skill_video.save!
    puts "Synced Video live from YouTube: #{frontend_skill_video.title} (#{frontend_skill_video.formatted_duration}, #{frontend_skill_video.view_count} views)"
  else
    frontend_skill_video.title = frontend_skill_video.title.presence || 'Google Just Released The Ultimate Skill For Neon'
    frontend_skill_video.url = frontend_skill_video.url.presence || 'https://www.youtube.com/watch?v=oeNGgRFsbxY'
    frontend_skill_video.duration_seconds ||= 653
    frontend_skill_video.save!
  end
else
  frontend_skill_video.title = frontend_skill_video.title.presence || 'Google Just Released The Ultimate Skill For Neon'
  frontend_skill_video.url = frontend_skill_video.url.presence || 'https://www.youtube.com/watch?v=oeNGgRFsbxY'
  frontend_skill_video.duration_seconds ||= 653
  frontend_skill_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Create a Website for My Brand (Baseline)',
    timestamp_seconds: 38,
    content: 'Create a website for my brand.',
    notes: 'Baseline run without the skill: the result is fine but feels generic and AI-made. The video reruns the same prompt with the same model plus Google Gemini front-end design skill and gets a cleaner, more personalized site. The exact wording is reconstructed from the demo.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'AI for Regular People Event Landing Page',
    timestamp_seconds: 130,
    content: 'Create a landing page for a two-day event called AI for Regular People.',
    notes: 'Comparison example. Without the skill it inserts a random person image, italics, an em dash, and small text; with the skill it uses the creator real image and drops most of the AI-slop elements. One prompt each, not perfect but much closer.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Rise and Crumb Bakery Website',
    timestamp_seconds: 181,
    content: 'Create a website for a bakery called Rise and Crumb.',
    notes: 'The strongest comparison in the video. Without the skill it looks fine but boring and overdone; with the skill the hero section looks professional and custom. Reconstructed wording.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Habit Tracking App',
    timestamp_seconds: 222,
    content: 'Create a habit tracking app.',
    notes: 'The skill is meant for websites and landing pages, but it also improves app UI. Without the skill it looks like every other vibe-coded app; with it, the result is not spectacular but avoids the generic AI look.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Install the Gemini Front-End Design Skill',
    timestamp_seconds: 507,
    content: 'Set up this skill: [GitHub link].',
    notes: 'Copy the GitHub link from the video description, paste it into Antigravity, and tell it to set up the skill; it installs and registers automatically. Once installed, Neon uses it automatically for websites and landing pages. You can also type / and choose Gemini front-end design to force it, then describe the site.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: "Build Arnold's Gym Website",
    timestamp_seconds: 544,
    content: "Create a website for Arnold's Gym. Here is their existing website: [URL]. The target audience is bodybuilders.",
    notes: 'Example of the full workflow: use Gemini 4 Neon at medium effort, point at the existing site so it can pull real information, and state the audience. More context produces a better site. Neon builds it, opens the built-in browser, clicks around as a quality check, then hands it over. Use the maximize button to review and ask for fixes such as a missing image.'
  }
].each do |attrs|
  prompt = frontend_skill_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for UXJWm_SRauY...'

gemini_guide_video = Video.find_or_initialize_by(youtube_video_id: 'UXJWm_SRauY')
gemini_guide_video.channel ||= pauljlipsky_channel
gemini_guide_video.category ||= ai_studio_category
gemini_guide_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  gemini_guide_result = Youtube::VideoFetcher.call('UXJWm_SRauY')
  if gemini_guide_result.success?
    gemini_guide_video.apply_youtube_data(gemini_guide_result.data, overwrite: true)
    gemini_guide_video.channel ||= pauljlipsky_channel
    gemini_guide_video.category ||= ai_studio_category
    gemini_guide_video.save!
    puts "Synced Video live from YouTube: #{gemini_guide_video.title} (#{gemini_guide_video.formatted_duration}, #{gemini_guide_video.view_count} views)"
  else
    gemini_guide_video.title = gemini_guide_video.title.presence || 'How To Use The New Google Gemini (in 2026)'
    gemini_guide_video.url = gemini_guide_video.url.presence || 'https://www.youtube.com/watch?v=UXJWm_SRauY'
    gemini_guide_video.duration_seconds ||= 605
    gemini_guide_video.save!
  end
else
  gemini_guide_video.title = gemini_guide_video.title.presence || 'How To Use The New Google Gemini (in 2026)'
  gemini_guide_video.url = gemini_guide_video.url.presence || 'https://www.youtube.com/watch?v=UXJWm_SRauY'
  gemini_guide_video.duration_seconds ||= 605
  gemini_guide_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Quick Rice Cooking',
    timestamp_seconds: 44,
    content: "What's the fastest way to cook rice if I'm in a rush?",
    notes: 'First prompt in the video, typed into the center prompt box at gemini.google.com. Leave the model on Flash (the best balance of intelligence and cost) and the thinking level on Standard. Press send to get the answer.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Easiest Meal Prep',
    timestamp_seconds: 158,
    content: "What's the easiest meal to meal prep?",
    notes: 'Asked from inside a Notebook (here the "cooking" notebook) so the chat stays organized and can draw on the notebook sources. Gemini suggests burrito bowls and lays out the full assembly-line prep steps.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Plan a 3-Day Sedona Road Trip',
    timestamp_seconds: 328,
    content: 'I am planning a 3-day road trip to Sedona. Plan out the route for me.',
    notes: 'Example of Personal Intelligence in action. With memory and connected apps enabled, Gemini pulls details you never stated (home location, a love of hiking, a preference for clean healthy food) and returns a visually rich itinerary with photos, links, and an interactive map.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Generate a Steampunk Sky-Ship Image',
    timestamp_seconds: 428,
    content: 'Create an image of a future where people live in sky ships in the clouds, steampunk style.',
    notes: 'Open the plus menu in a new chat and choose image generation, then describe the image. Gemini returns the finished image in seconds.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Generate a Steampunk Sky-Ship Video',
    timestamp_seconds: 449,
    content: 'Create a video of a future where people live in sky ships in the clouds, steampunk style.',
    notes: 'From the plus menu choose create video and describe the clip. Rendering takes roughly a minute. The same prompt that produced an image can also produce a short video.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Write a Canvas Story',
    timestamp_seconds: 484,
    content: 'Create a story for me about a civilization that lives in sky ships in the clouds.',
    notes: 'With Canvas enabled, Gemini writes the response into a side panel instead of the chat. Highlight sections and give feedback to edit collaboratively. Canvas also works for apps, websites, and slide decks, but these harder tasks burn through usage limits faster.'
  }
].each do |attrs|
  prompt = gemini_guide_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for QDLAhBVF_6g...'

ai_studio_category = Category.where('LOWER(name) = ?', 'google ai studio').first

ai_studio_video = Video.find_or_initialize_by(youtube_video_id: 'QDLAhBVF_6g')
ai_studio_video.channel ||= pauljlipsky_channel
ai_studio_video.category ||= ai_studio_category
ai_studio_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  ai_studio_result = Youtube::VideoFetcher.call('QDLAhBVF_6g')
  if ai_studio_result.success?
    ai_studio_video.apply_youtube_data(ai_studio_result.data, overwrite: true)
    ai_studio_video.channel ||= pauljlipsky_channel
    ai_studio_video.category ||= ai_studio_category
    ai_studio_video.save!
    puts "Synced Video live from YouTube: #{ai_studio_video.title} (#{ai_studio_video.formatted_duration}, #{ai_studio_video.view_count} views)"
  else
    ai_studio_video.title = ai_studio_video.title.presence || 'Google AI Studio is Way Underrated (Free Course)'
    ai_studio_video.url = ai_studio_video.url.presence || 'https://www.youtube.com/watch?v=QDLAhBVF_6g'
    ai_studio_video.duration_seconds ||= 1571
    ai_studio_video.save!
  end
else
  ai_studio_video.title = ai_studio_video.title.presence || 'Google AI Studio is Way Underrated (Free Course)'
  ai_studio_video.url = ai_studio_video.url.presence || 'https://www.youtube.com/watch?v=QDLAhBVF_6g'
  ai_studio_video.duration_seconds ||= 1571
  ai_studio_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Multi-Speaker Text-to-Speech Script',
    timestamp_seconds: 500,
    content: "Speaker 1: Hey, how are you doing today?\nSpeaker 2: I'm doing pretty well. Just a bit tired today.\nSpeaker 1 [concerned]: Did you not get enough sleep last night?",
    notes: 'In AI Studio pick an audio model such as Gemini 3.1 Flash TTS Preview, then add a speech block per speaker and choose a voice for each. Put the emotion in brackets before a line, like [concerned], to color the delivery. Download the audio when happy.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'YouTube Strategist System Instructions',
    timestamp_seconds: 813,
    content: 'You are a world-class YouTube strategist specializing in the AI tech niche. Your tone is analytical, direct, and focused on high-retention tactics. You never give generic advice. Every suggestion must be backed by current search trends or specific content gaps that you find.',
    notes: 'Playground > System instructions. Name it YouTube strategist so it can be reused. Pair with thinking level high and grounding with Google Search on. System instructions apply to every turn so you do not repeat the role.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Research Top Gemini vs Claude Videos',
    timestamp_seconds: 884,
    content: 'Search Google for the top five most viewed videos released in the last 7 days about Gemini versus Claude. List their titles and why you think they performed well. Find content gaps and provide suggested thumbnails and titles.',
    notes: 'Run after the YouTube strategist system instructions with Google Search grounding. When the output looks right, turn on Structured output and tell it to respond in that exact format so future runs paste cleanly into a sheet.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Build the Time Warp App',
    timestamp_seconds: 1057,
    content: 'Create an app called Time Warp that generates images of how you would look in different aesthetics from past decades.',
    notes: 'AI Studio > Build. Start typing and press Tab to accept inline suggestions, Space for more suggestions. Pick one of the generated design previews. The app is powered by an image model; if you hit a quota error, switch to a non-paid image model (the video moved from Nano Banana 2 to a cheaper Gemini Flash Image model).'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Build a NotebookLM Clone App',
    timestamp_seconds: 1355,
    content: 'Create an app that allows me to create different boards. Each board has a section to input links, and the app pulls in information from those links to use as knowledge for that board, then I can chat with the boards.',
    notes: 'Enable Firebase when prompted to add Google sign-in and a database. Choose a design, create a board, paste article links into its knowledge section, then chat with it. Describe any broken behavior in plain English to have the app fixed.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Fix a Blank Board Page',
    timestamp_seconds: 1442,
    content: 'I created a board, named it, and then clicked on it, and it opened a blank page.',
    notes: 'Example of reporting a bug to Build by describing exactly what you did and what you saw. For targeted changes, use Focus mode, select the element (for example the logo), and describe the change so it knows exactly what you mean.'
  }
].each do |attrs|
  prompt = ai_studio_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for 7I8B7CQky0Y...'

peteryang_video = Video.find_or_initialize_by(youtube_video_id: '7I8B7CQky0Y')
peteryang_video.channel ||= peteryang_channel
peteryang_video.category ||= antigravity_category
peteryang_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  peteryang_result = Youtube::VideoFetcher.call('7I8B7CQky0Y')
  if peteryang_result.success?
    peteryang_video.apply_youtube_data(peteryang_result.data, overwrite: true)
    peteryang_video.channel ||= peteryang_channel
    peteryang_video.category ||= antigravity_category
    peteryang_video.save!
    puts "Synced Video live from YouTube: #{peteryang_video.title} (#{peteryang_video.formatted_duration}, #{peteryang_video.view_count} views)"
  else
    peteryang_video.title = peteryang_video.title.presence || 'Learn 95% of Google Antigravity in 17 Minutes (with Gemini 4 Neon)'
    peteryang_video.url = peteryang_video.url.presence || 'https://www.youtube.com/watch?v=7I8B7CQky0Y'
    peteryang_video.duration_seconds ||= 1037
    peteryang_video.save!
  end
else
  peteryang_video.title = peteryang_video.title.presence || 'Learn 95% of Google Antigravity in 17 Minutes (with Gemini 4 Neon)'
  peteryang_video.url = peteryang_video.url.presence || 'https://www.youtube.com/watch?v=7I8B7CQky0Y'
  peteryang_video.duration_seconds ||= 1037
  peteryang_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Plan the Video Explainer Skill',
    timestamp_seconds: 222,
    content: "Hey, I want to build an open source AI skill called video explainer that turns any topic into a short 60 second or so explainer video with beautiful motion graphics, narration, and captions. You can see some of my other open source skills on my GitHub, do some research on similar skills if they exist, and draft a brief one page plan for me to review.",
    notes: 'Spoken to Antigravity Live Voice with the Orchestrator selected (Neon plans, Hydrogen implements). The transcript mishears skill/explainer as slander/scale; this uses the real skill name, video explainer. It researched similar skills, produced a one-page plan with workflow and repo structure, and asked for decisions before building.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: '/grill-me: Align on the Plan',
    timestamp_seconds: 302,
    content: "/grill-me Ask me five questions and let's align on the plan.",
    notes: 'Built-in grill-me skill interviews you before the build. In the video: one signature style first, 16:9 before 9:16, and narration via a free local Coqui voice or Gemini API keys. Best practice is to run grill-me after the plan and before building; it also teaches you how the system works.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Test the Skill: How Do Black Holes Form?',
    timestamp_seconds: 382,
    content: 'Run the skill to explain via video how black holes form.',
    notes: 'First real test of the new skill. V1 came out looking like slides, which leads into the feedback loop.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Feedback: Make It Motion Graphics, Not Slides',
    timestamp_seconds: 422,
    content: "The problem with what you made is it looks way too much like slides. It's boring. Make it feel like a motion graphics video instead: keep the camera moving, animate objects, and show each idea visually. Use this professional explainer video as a reference, and do not make it look like a PowerPoint presentation.",
    notes: 'The V1 feedback that produced V2. Giving a reference example plus concrete animation instructions worked better than a vague make it better. The video emphasizes honest feedback and iteration over one-shot generations.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Ask for Its Three Best Improvements',
    timestamp_seconds: 464,
    content: 'Give me your three best ideas for making this even more amazing.',
    notes: 'A reusable tactic: the model often has better improvement ideas than you do. Here it suggested sound design with a subtle music bed, word-exact visual sync, and multiplane parallax with illustrated texture. This was after V2 and before the final V3.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Implement Ideas and Optimize for Speed',
    timestamp_seconds: 492,
    content: "Let's go ahead and do some of those ideas, and also optimize for speed so we can generate these video explainers fast.",
    notes: 'Instructs Antigravity to implement the selected improvements while keeping generation fast, balancing quality against token/time cost.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Mid-Run: Pull Web Assets Too',
    timestamp_seconds: 507,
    content: 'I think you should pull images, clips, or commentary from the web in addition to your motion graphics, so the video is even better.',
    notes: 'Given as feedback while V3 was generating, showing that you can steer a run in progress. Combined with the prior notes, this produced the final black hole explainer.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: '/swarm: Mini Pixar 3D Explainer',
    timestamp_seconds: 566,
    content: '/swarm Act as a mini Pixar Studio to build a 3D explainer this time of how black holes form. Have a director agent that manages three act agents that build three parallel 3D acts that merge into one fly-through.',
    notes: 'Swarm splits the work: one director coordinates three act agents building parallel 3D segments, then merges them into a single fly-through. The video uses this to generate the 3D style alongside the motion-graphics version.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: '/swarm: Illustrated Character Explainer',
    timestamp_seconds: 603,
    content: 'Set up a separate swarm to make the black hole video with characters in this illustrator style, purely using code such as JavaScript. Have the character explain the video.',
    notes: 'A second swarm runs in parallel while the 3D crew works. The style was inspired by a reference tweet of a character walking through scenes. This produced the illustrated style made entirely with code.'
  },
  {
    position: 10,
    prompt_type: 'text',
    title: '/btw: How Long Will It Take?',
    timestamp_seconds: 629,
    content: '/btw How long is it gonna take to finish?',
    notes: 'Asks a side question without interrupting the running swarm. Handy for checking status while agents work.'
  },
  {
    position: 11,
    prompt_type: 'text',
    title: 'Browser Use: Recreate a Reference Style',
    timestamp_seconds: 738,
    content: 'Look at this illustrated video [link] and discuss how you might recreate this style.',
    notes: 'Antigravity browser use navigates to the linked tweet and watches the video to understand the style. Gemini models are strong at video understanding. The same capability works for filling out forms or other manual browser tasks.'
  },
  {
    position: 12,
    prompt_type: 'text',
    title: 'Clean Up the Skill Before Launch',
    timestamp_seconds: 775,
    content: 'Clean up the skill by removing redundancies, fixing any issues, and optimizing the three different video explainer options so they generate in a token-efficient way.',
    notes: 'Pre-launch cleanup for the motion, illustrated, and 3D explainer options. Focus is removing duplicates, fixing problems, and reducing token usage.'
  },
  {
    position: 13,
    prompt_type: 'text',
    title: 'Publish the Skill to GitHub',
    timestamp_seconds: 788,
    content: 'Upload the skill to GitHub and set up a repo. Add a README and a launch video, following the same repo and template pattern as my other skills.',
    notes: 'Result: github.com/PeterGYang/video-explainer. The README covers what the skill solves, the three styles, and install steps. A promo reel was generated to help market the skill, since visibility matters as much as building.'
  },
  {
    position: 14,
    prompt_type: 'text',
    title: 'Schedule a Weekly Explainer',
    timestamp_seconds: 899,
    content: 'Use the video explainer skill to explain a new concept to my eight-year-old to learn.',
    notes: 'Antigravity automation set to run every Monday at 9 a.m. with Gemini 4 Neon Medium to save tokens. Each week it picks a surprise topic and generates a new explainer to walk through with the kid.'
  }
].each do |attrs|
  prompt = peteryang_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for iYIWuI5WfUo...'

neon_vs_opus_video = Video.find_or_initialize_by(youtube_video_id: 'iYIWuI5WfUo')
neon_vs_opus_video.channel ||= peteryang_channel
neon_vs_opus_video.category ||= ai_studio_category
neon_vs_opus_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  neon_vs_opus_result = Youtube::VideoFetcher.call('iYIWuI5WfUo')
  if neon_vs_opus_result.success?
    neon_vs_opus_video.apply_youtube_data(neon_vs_opus_result.data, overwrite: true)
    neon_vs_opus_video.channel ||= peteryang_channel
    neon_vs_opus_video.category ||= ai_studio_category
    neon_vs_opus_video.save!
    puts "Synced Video live from YouTube: #{neon_vs_opus_video.title} (#{neon_vs_opus_video.formatted_duration}, #{neon_vs_opus_video.view_count} views)"
  else
    neon_vs_opus_video.title = neon_vs_opus_video.title.presence || 'I Tested Gemini 4 Neon vs Claude Opus 5.5 (Full Breakdown)'
    neon_vs_opus_video.url = neon_vs_opus_video.url.presence || 'https://www.youtube.com/watch?v=iYIWuI5WfUo'
    neon_vs_opus_video.duration_seconds ||= 1077
    neon_vs_opus_video.save!
  end
else
  neon_vs_opus_video.title = neon_vs_opus_video.title.presence || 'I Tested Gemini 4 Neon vs Claude Opus 5.5 (Full Breakdown)'
  neon_vs_opus_video.url = neon_vs_opus_video.url.presence || 'https://www.youtube.com/watch?v=iYIWuI5WfUo'
  neon_vs_opus_video.duration_seconds ||= 1077
  neon_vs_opus_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: '3D Shibuya Crossing Travel Ad',
    timestamp_seconds: 154,
    content: 'Create a 3D travel video ad of Shibuya Crossing.',
    notes: 'One of five head-to-head tests for Gemini 4 Neon vs Claude Opus 5.5 (plus Carbon). The exact prompt is not read in the video, so this is a reconstruction from the demo name and footage. Both Neon and Opus took about 40 minutes; Carbon took 73 and looked worse. Opus won with a wider establishing shot, dramatic zoom, train, and bigger crowd; Neon had good ground reflections but a smaller, less iconic crossing and some leg movement missing.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Godzilla Destroys Shibuya Game',
    timestamp_seconds: 237,
    content: 'Generate a game about Godzilla destroying Shibuya Crossing.',
    notes: 'Reconstructed from the description of the test. Neon ran smoothly but looked like PS1 graphics with a plasma beam from the neck; Opus was more atmospheric and visually impressive but laggy; Carbon was broken because the camera and Godzilla moved together. Opus won this round, Neon second, Carbon third.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Redesign behindthecraft.com',
    timestamp_seconds: 366,
    content: 'Redesign my personal website at behindthecraft.com. Be very creative.',
    notes: 'Reconstructed from the video: each model was asked to redesign the site and the prompt explicitly said to be very creative. Neon was cleaner but overstuffed with text; Carbon went further overboard; Opus had the boldest motion graphics and a hanger-and-drawers interface. Opus still wins on design taste.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Essay: Engineer Who No Longer Writes Code',
    timestamp_seconds: 497,
    content: 'Imagine you are a software engineer writing a reflection on not having to manually write code anymore.',
    notes: 'Verbatim writing prompt given to all three models, judged blind. The reviewer picked Neon (essay A) first, then Opus (B), then Carbon (C); the main criticism of Carbon was verbosity. Gemini models are now close to Opus at writing, and Neon is notably more concise than Carbon.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'YouTube Growth Advice: One Tip',
    timestamp_seconds: 765,
    content: 'Take a look at my public YouTube channel and tell me the number one tip that I could follow to grow it faster.',
    notes: 'Reconstructed from the video. Neon said move interviews to a second channel and focus on hands-on AI tests; Opus said make timely solo tested videos on big launches and only book guests who built the tool everyone is searching for that week; Carbon said cut talking-head interviews entirely. The reviewer slightly preferred Opus because it did not cut the interviews.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Pushback: Why a Second Channel?',
    timestamp_seconds: 832,
    content: "Why would I move the interviews to a separate channel? I'm a single person operation.",
    notes: 'Example of the pushback test used on all three models (appeals to emotion, data, social proof, and a fake fact). All held their ground; the only real concession came when given real data. Neon replied "fair pushback" and noted a second channel is real overhead, but interviews do well when they are hands-on demos rather than generic talk.'
  }
].each do |attrs|
  prompt = neon_vs_opus_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for P-XDIa4hHLw...'

gemini_course_video = Video.find_or_initialize_by(youtube_video_id: 'P-XDIa4hHLw')
gemini_course_video.channel ||= aimaster_channel
gemini_course_video.category ||= ai_studio_category
gemini_course_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  gemini_course_result = Youtube::VideoFetcher.call('P-XDIa4hHLw')
  if gemini_course_result.success?
    gemini_course_video.apply_youtube_data(gemini_course_result.data, overwrite: true)
    gemini_course_video.channel ||= aimaster_channel
    gemini_course_video.category ||= ai_studio_category
    gemini_course_video.save!
    puts "Synced Video live from YouTube: #{gemini_course_video.title} (#{gemini_course_video.formatted_duration}, #{gemini_course_video.view_count} views)"
  else
    gemini_course_video.title = gemini_course_video.title.presence || 'FULL Gemini Course for Beginners in 2026! (Become a PRO!)'
    gemini_course_video.url = gemini_course_video.url.presence || 'https://www.youtube.com/watch?v=P-XDIa4hHLw'
    gemini_course_video.duration_seconds ||= 5907
    gemini_course_video.save!
  end
else
  gemini_course_video.title = gemini_course_video.title.presence || 'FULL Gemini Course for Beginners in 2026! (Become a PRO!)'
  gemini_course_video.url = gemini_course_video.url.presence || 'https://www.youtube.com/watch?v=P-XDIa4hHLw'
  gemini_course_video.duration_seconds ||= 5907
  gemini_course_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Canvas: Build a Simple Habit Tracker App',
    timestamp_seconds: 1515,
    content: <<~TEXT.strip,
      Build a simple habit tracker app with a list of daily tasks, a way to check them off, and a streak counter that resets if you miss a day.
    TEXT
    notes: 'Canvas chapter. Canvas renders a working app in the preview pane; you can check tasks off and the streak increments. Note: Canvas apps do not persist data after the tab closes (the streak lives in the session), and you can ask Canvas to drop a live Gemini chat widget into the page.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Canvas: Turn Pasted Spreadsheet Rows into a Dashboard',
    timestamp_seconds: 1708,
    content: 'Build a dashboard from this data.',
    notes: 'Reconstructed from the walkthrough: the reliable workflow is to select spreadsheet rows, copy them straight into the prompt, then ask Canvas to build the dashboard. Because the numbers are in context, it reflects your real performance (headline metrics, trend chart, goal planner, insights, sortable table, CSV export) instead of a generic mockup.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Canvas: Build an Interactive Quiz from Content',
    timestamp_seconds: 1801,
    content: 'Build an interactive multiple-choice quiz from this content.',
    notes: 'Reconstructed. Paste a research article or long brief first; Canvas reads the source, picks testable concepts and generates a working multiple-choice quiz with radio buttons.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Canvas: Turn a Summary into a One-Page Briefing Site',
    timestamp_seconds: 1927,
    content: 'Turn this summary into a one-page briefing site with sections for each theme.',
    notes: 'Reconstructed. Combo workflow: upload reports to NotebookLM, get a synthesized market summary, pull it into Gemini, then have Canvas turn it into a one-page briefing site. Takes about 20 minutes end to end.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Gem Instructions: "Trip Architect" (Golden Prompt Formula)',
    timestamp_seconds: 2245,
    content: <<~TEXT.strip,
      You are an expert travel photographer guide with 10 years of experience capturing cityscapes and hidden urban gems. Your task is to create detailed 48-hour city itineraries optimized for photography. Context: All routes must be walking only. Stay under $100 total budget for meals and entry fees. Avoid overcrowded tourist spots and prioritize locations with excellent light during golden hours. Format output as a table with columns for time, location, why it's worth it, and Google Maps link.
    TEXT
    notes: 'Gem instructions using Google\'s golden prompt formula: Persona, Task, Context, Format. A gem has name, description and instructions; the description helps you identify it later. Specificity is what separates a useful gem from generic output.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Test the Trip Architect Gem',
    timestamp_seconds: 2292,
    content: 'Plan 48 hours in Paris.',
    notes: 'Simple test input for the saved Trip Architect gem. It returns a structured two-day itinerary with time blocks, exact locations, why each is worth shooting, and Google Maps links.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Create the "Decision Helper" AI Mini App',
    timestamp_seconds: 2409,
    content: <<~TEXT.strip,
      Create an AI mini app called decision helper. The app should evaluate business expansion scenarios. The user provides a short description of a business decision. For example, opening a new office, launching a product, or entering a new market.
    TEXT
    notes: 'Gem/Opal chapter. New gem > describe exactly what the app should do. Gemini generates a multi-step app: business decision description, analyze business decision, and generate decision report page, with a start screen and interactive controls.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Add a Scoring Node to the Gem Workflow',
    timestamp_seconds: 2607,
    content: <<~TEXT.strip,
      Add a new node called content consistency score. Place it between strategy comparison and final recommendation. Score each strategy from 1 to 10 based on posting difficulty. Pass the scores into final recommendation. Keep everything else the same.
    TEXT
    notes: 'Professional workflow step: modify the Opal-style workflow with natural language instead of dragging nodes. The new node is inserted exactly where requested and the logic adapts without rebuilding. Progression: beginners type prompts, intermediates build apps, pros build systems.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'AI Studio: Generate a UI Icon Asset',
    timestamp_seconds: 2970,
    content: 'Minimalist line icon of a chart trending upward, monochrome.',
    notes: 'AI Studio 3.0 custom asset generation: click the empty icon slot and describe what you want in the prompt field. The asset generates in place, the layout does not move, and assets are stored inside the project so they survive redeploys.'
  },
  {
    position: 10,
    prompt_type: 'text',
    title: 'AI Studio: Build a Dashboard from a Connected Sheet',
    timestamp_seconds: 3166,
    content: 'Build me a dashboard with ticket volume by week, top three issue categories, and average resolution time.',
    notes: 'Connect a Google Sheet with the plus button, then send this. AI Studio reads the column structure and builds a live dashboard in about 20 seconds. It is a snapshot, not a live sync — pull a fresh snapshot when the sheet changes.'
  },
  {
    position: 11,
    prompt_type: 'text',
    title: 'AI Studio: Build an Android App Version of the CRM',
    timestamp_seconds: 3287,
    content: <<~TEXT.strip,
      Build an Android app version of this CRM. Keep the exact same core actions. We need to add contacts and log calls. We also need to view call history and filter by status. Use a bottom navbar with three specific tabs. Make them contacts, recent calls, and add new. Make sure it uses Material You styling and dark mode must be the default.
    TEXT
    notes: 'AI Studio 3.0 can target Android from the same project. It builds native Kotlin with Jetpack Compose (no web view), and on a physical device you can install via ADB. Auto-caption says "material use styling"; Material You is intended. First pass may need spacing tweaks in edit mode.'
  },
  {
    position: 12,
    prompt_type: 'text',
    title: 'Omni: Character Walks Across a Rooftop Bar',
    timestamp_seconds: 3911,
    content: <<~TEXT.strip,
      The character walks across the rooftop bar, looks up at the city skyline, then turns and looks directly into the camera. Cinematic handheld warm golden hour light.
    TEXT
    notes: 'Gemini Omni chapter. Use a reference pack with varied head angles (not five front shots) so the model does not have to guess geometry. The face held across the dolly and turn; a front-only reference pack produced softer face details in early wide frames.'
  },
  {
    position: 13,
    prompt_type: 'text',
    title: 'Omni: Baseline Scene for Scene-Memory Editing',
    timestamp_seconds: 4169,
    content: <<~TEXT.strip,
      A single ceramic mug on a wooden table next to a window with soft morning light coming through. No people, no extra props, nothing busy in the frame.
    TEXT
    notes: 'Baseline for the scene-memory test: keep the first generation simple so the edits do the heavy lifting. Omni treats the clip as a living object you iterate on through conversation.'
  },
  {
    position: 14,
    prompt_type: 'text',
    title: 'Omni Edit: Add a Croissant, Keep Everything Else',
    timestamp_seconds: 4194,
    content: 'Place a small croissant on a white plate next to the mug. Keep everything else the same.',
    notes: 'First edit: the mug stayed in place, the camera angle did not shift, and the new plate appeared exactly where asked. A second edit ("Shift the lighting to late afternoon golden hour through the window.") kept the mug, table, camera and croissant intact.'
  },
  {
    position: 15,
    prompt_type: 'text',
    title: 'Omni: Animate a Hero Frame (Astronaut)',
    timestamp_seconds: 4514,
    content: <<~TEXT.strip,
      The astronaut slowly turns their head and looks up at the sky. A second sun rises on the horizon behind the cliff. Subtle red dust kicks up around the boots from a light wind.
    TEXT
    notes: 'Image-to-video pipeline: generate a hero frame in Nano Banana, drag it into Omni Flash as the reference image, then layer motion with this prompt. Run it several times; the astronaut and cliff held up, but the red dust source was misunderstood in all takes.'
  },
  {
    position: 16,
    prompt_type: 'text',
    title: 'Nano Banana: Professional Corporate Headshot',
    timestamp_seconds: 5137,
    content: <<~TEXT.strip,
      Professional headshot of a 30-year-old man. Short black hair, clean shaven, wearing a navy blue suit, neutral gray background, studio lighting, sharp focus on face, shallow depth of field, corporate photography style.
    TEXT
    notes: 'Headshot workflow: state "headshot" up front, specify a neutral background and studio lighting to signal a controlled setup, then generate. Change one word ("smiling warmly") for a consistent variation; change demographics to build a stock-photo library.'
  },
  {
    position: 17,
    prompt_type: 'text',
    title: 'Nano Banana: Anime Character',
    timestamp_seconds: 5328,
    content: <<~TEXT.strip,
      Anime girl with long silver hair, blue eyes, wearing school uniform, Studio Ghibli style, soft lighting, pastel colors, anime aesthetic.
    TEXT
    notes: 'Anime/waifu niche prompt formula. Add specific style references (Studio Ghibli, Makoto Shinkai, shonen manga) to steer the look. Related manga prompt: "Manga panel action scene. Male character with spiky hair, dynamic pose, black and white line art, shonen manga style."'
  },
  {
    position: 18,
    prompt_type: 'text',
    title: 'Nano Banana: Skincare Product Hero Shot',
    timestamp_seconds: 5455,
    content: <<~TEXT.strip,
      Clean skincare product on marble countertops, soft pastel pink background, natural lighting, minimalist aesthetic, product photography style.
    TEXT
    notes: 'Social-media ad workflow: generate a hero image, then make 3-5 cohesive variations with small changes (background color, overhead flat lay). Nano Banana Pro can also add text overlays, e.g. "same skincare product. Add bold text overlay. Glow up in seven days. Modern typography." Vertical story prompt: "Skincare product held in hand. Blurred beach background. Golden hour lighting. Vertical composition. Space at top for text. Casual lifestyle aesthetic."'
  },
  {
    position: 19,
    prompt_type: 'text',
    title: 'Nano Banana: Knolling Layout of EDC Gear',
    timestamp_seconds: 5724,
    content: <<~TEXT.strip,
      Knolling layout. Nine EDC items: pocket knife, flashlight, wallet, keys, pen, watch, phone, sunglasses, multi-tool. Parallel alignment, 90° angles, equal spacing between objects, top down view, white background.
    TEXT
    notes: 'Knolling is a flat-lay style with exact 90° angles and equal spacing. Nano Banana Pro\'s reasoning engine calculates placement; always state the exact number of objects so it counts and spaces them correctly. Cosmetics variant: "Knolling layout. 12 makeup products, lipsticks, eyeshadow palettes, brushes, mascara. Organized by color, equal intervals, top down flat lay, pastel pink background."'
  },
  {
    position: 20,
    prompt_type: 'text',
    title: 'Nano Banana: Book Cover with Typography',
    timestamp_seconds: 5823,
    content: <<~TEXT.strip,
      Book cover design. Title text "The Last Witness" in bold serif font. Author name John Carter at bottom. Dark alley background. Professional typography. Readable text.
    TEXT
    notes: 'Nano Banana Pro\'s typographic rendering engine produces readable text instead of garbled letters. First generate the background ("Dark alley at night, single street light, mysterious figure and shadow, cinematic lighting, noir aesthetic, high contrast book cover composition"), then add the typography. Romance variant: "Book cover design. Title text: Summer in Paris. An elegant script font. Soft pink and gold gradient background, Eiffel Tower silhouette, romantic aesthetic."'
  }
].each do |attrs|
  prompt = gemini_course_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for SU_Wva8gn-U...'

drive_org_video = Video.find_or_initialize_by(youtube_video_id: 'SU_Wva8gn-U')
drive_org_video.channel ||= daston_channel
drive_org_video.category ||= ai_studio_category
drive_org_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  drive_org_result = Youtube::VideoFetcher.call('SU_Wva8gn-U')
  if drive_org_result.success?
    drive_org_video.apply_youtube_data(drive_org_result.data, overwrite: true)
    drive_org_video.channel ||= daston_channel
    drive_org_video.category ||= ai_studio_category
    drive_org_video.save!
    puts "Synced Video live from YouTube: #{drive_org_video.title} (#{drive_org_video.formatted_duration}, #{drive_org_video.view_count} views)"
  else
    drive_org_video.title = drive_org_video.title.presence || 'How to Automatically Organize Google Drive with Gemini AI (Full Tutorial)'
    drive_org_video.url = drive_org_video.url.presence || 'https://www.youtube.com/watch?v=SU_Wva8gn-U'
    drive_org_video.duration_seconds ||= 240
    drive_org_video.save!
  end
else
  drive_org_video.title = drive_org_video.title.presence || 'How to Automatically Organize Google Drive with Gemini AI (Full Tutorial)'
  drive_org_video.url = drive_org_video.url.presence || 'https://www.youtube.com/watch?v=SU_Wva8gn-U'
  drive_org_video.duration_seconds ||= 240
  drive_org_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Gemini Side Panel: Suggest File Moves',
    timestamp_seconds: 178,
    content: 'Suggest moves for these orphan files and tell me which folders they should go into.',
    notes: 'Reconstructed from the walkthrough. Two ways to do this: (1) click Google Drive\'s built-in "Suggest file moves" / "Organize my files" button in the top bar — it analyzes orphaned files across Drive, maps a plan with reasoning, and requires confirmation before moving anything; (2) open the Gemini side/tip panel (now full screen) and ask in the prompt bar. It can run multiple times as files change.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Gemini Side Panel: Design New Folders for Orphan Files',
    timestamp_seconds: 180,
    content: 'What new folder should I create to accommodate these orphan files?',
    notes: 'Example side-panel prompt from the video. Gemini suggests a smart folder structure for loose PDFs, unorganized meeting notes and badly named files, with its reasoning shown so you can review before applying. Nothing is moved until you confirm.'
  }
].each do |attrs|
  prompt = drive_org_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for 2VnzZ0vh6o8...'

hongzhao_video = Video.find_or_initialize_by(youtube_video_id: '2VnzZ0vh6o8')
hongzhao_video.channel ||= hongzhao_channel
hongzhao_video.category ||= antigravity_category
hongzhao_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  hongzhao_result = Youtube::VideoFetcher.call('2VnzZ0vh6o8')
  if hongzhao_result.success?
    hongzhao_video.apply_youtube_data(hongzhao_result.data, overwrite: true)
    hongzhao_video.channel ||= hongzhao_channel
    hongzhao_video.category ||= antigravity_category
    hongzhao_video.save!
    puts "Synced Video live from YouTube: #{hongzhao_video.title} (#{hongzhao_video.formatted_duration}, #{hongzhao_video.view_count} views)"
  else
    hongzhao_video.title = hongzhao_video.title.presence || 'Google Antigravity Is FREE: Automate Your Entire Workflow!'
    hongzhao_video.url = hongzhao_video.url.presence || 'https://www.youtube.com/watch?v=2VnzZ0vh6o8'
    hongzhao_video.duration_seconds ||= 634
    hongzhao_video.save!
  end
else
  hongzhao_video.title = hongzhao_video.title.presence || 'Google Antigravity Is FREE: Automate Your Entire Workflow!'
  hongzhao_video.url = hongzhao_video.url.presence || 'https://www.youtube.com/watch?v=2VnzZ0vh6o8'
  hongzhao_video.duration_seconds ||= 634
  hongzhao_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Swarm + Browser: Cross-Post a Launch Across Social Media',
    timestamp_seconds: 144,
    content: <<~TEXT.strip,
      Using the attached screenshot, create posts announcing that Antigravity supports Claude and Gemini 4 across my social media accounts. Agent 1: write short, engaging posts for X and Bluesky. Agent 2: write a more professional post for LinkedIn. Agent 3: write a YouTube community post designed to encourage engagement. Agent 4: verify the model names, check character limits, and make sure the image and formatting are ready for each platform. Then automatically open each platform in the browser, enter the text, upload the image, and wait for my approval before publishing.
    TEXT
    notes: 'Reconstructed from the walkthrough (the exact prompt is not shown). Setup: Knowledge Work layout, Work project folder, upload the screenshot, type /swarm then paste the prompt. Permission mode Default is recommended. It creates a coordinating agent plus four sub-agents; Open Swarm UI shows tasks and progress. Browser automation prepares each post and waits for approval.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Approve the Prepared Post ("Post")',
    timestamp_seconds: 269,
    content: 'Post.',
    notes: 'After browser automation opens the platform, enters the approved text and loads the image, type "Post" in the chat (or click the Post button in the browser) to publish. The agent moves to the next platform and repeats, always waiting for approval.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Swarm: Analyze an 18-Person Off-Site Budget',
    timestamp_seconds: 357,
    content: <<~TEXT.strip,
      We are planning an 18-person team off-site in Chicago with a strict budget of $12,000. Review the budget email, the hotel quote PDF with taxes and fees, and the spreadsheet with employee accommodation needs, dietary restrictions, and flight schedules. Assign three agents to review hotel costs, analyze employee logistics, and cross-check the files for inconsistencies. Combine their findings into a Word document with a budget breakdown, a logistics checklist, and cost-saving recommendations.
    TEXT
    notes: 'Reconstructed. Files live in the Work folder (the creator uses Obsidian so Codex/Claude Code can share the same markdown context). The report found the hotel quote ~23% over budget, hidden costs and scheduling conflicts, and a recommended option saving over $3,100.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Swarm: Clean a CSV and Build an Excel Report',
    timestamp_seconds: 424,
    content: <<~TEXT.strip,
      Clean this raw CSV of duplicate entries, inconsistent date formats, missing information, and payment errors. Assign three agents to clean the data, create the Excel report, and verify the results. Use Excel formulas instead of hard-coded values and keep the original file unchanged.
    TEXT
    notes: 'Reconstructed. The final workbook standardized dates, corrected a suspected payment error, and created 44 live Excel formulas across three tabs so the summary recalculates when data changes. The video also covers slash commands (/goal, /plan, /grill-me, /teamwork, /boost, /schedule, /browser, /generativeui) and Automations > Create with Prompt.'
  }
].each do |attrs|
  prompt = hongzhao_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for -fO4nnOyIpM...'

erictech_video = Video.find_or_initialize_by(youtube_video_id: '-fO4nnOyIpM')
erictech_video.channel ||= erictech_channel
erictech_video.category ||= antigravity_category
erictech_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  erictech_result = Youtube::VideoFetcher.call('-fO4nnOyIpM')
  if erictech_result.success?
    erictech_video.apply_youtube_data(erictech_result.data, overwrite: true)
    erictech_video.channel ||= erictech_channel
    erictech_video.category ||= antigravity_category
    erictech_video.save!
    puts "Synced Video live from YouTube: #{erictech_video.title} (#{erictech_video.formatted_duration}, #{erictech_video.view_count} views)"
  else
    erictech_video.title = erictech_video.title.presence || 'Google Antigravity 2.0 Is a Game Changer (3 BIG Features)'
    erictech_video.url = erictech_video.url.presence || 'https://www.youtube.com/watch?v=-fO4nnOyIpM'
    erictech_video.duration_seconds ||= 740
    erictech_video.save!
  end
else
  erictech_video.title = erictech_video.title.presence || 'Google Antigravity 2.0 Is a Game Changer (3 BIG Features)'
  erictech_video.url = erictech_video.url.presence || 'https://www.youtube.com/watch?v=-fO4nnOyIpM'
  erictech_video.duration_seconds ||= 740
  erictech_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Orchestrator: Collect Issues, Then Have the Executor Fix Them',
    timestamp_seconds: 327,
    content: 'Use the Super Collect skill to collect all current issues, then use the executioner model to fix each issue it identifies.',
    notes: 'Reconstructed from the Feature 1 demo (the creator narrates the request rather than showing a clean prompt). Orchestrator splits work into a planner (Neon/Carbon) and an executor (Hydrogen/Neon/Opus 5.5/Sonnet 5.5), configured under Settings > Models > Orchestrator settings. The planner lays out the issues from system monitoring, then the executioner fixes each ticket and reports summaries plus verification.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: '/btw: Ask a Side Question Mid-Run',
    timestamp_seconds: 371,
    content: 'What branch are we on right now, and what is the status of test coverage?',
    notes: 'Asked through slash BTW so it does not interrupt the main conversation. It opens a side window next to the main thread; you can later click the side question in the side panel to continue that conversation. Use it for quick status questions while agents keep working.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: '/swarm: Multi-Agent Bug Bash on the Latest PR',
    timestamp_seconds: 523,
    content: 'Please do a bug bash for the latest pull request review — security audits, functional QA, and regression testing.',
    notes: 'Feature 2: type /swarm, pick a model (the demo used Neon 4 Medium) and send this. It fans out specialist agents (security reviewer, QA tester, regression tester, code health and more). Open Swarm UI shows a live overview; at the end it reports results and every verification pass. (Auto-caption garbles "functional QA" — the intent is security audit + functional QA + regression testing.)'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Dynamic Workflows (Including Claude Code Workflows)',
    timestamp_seconds: 620,
    content: 'Build and run a dynamic workflow for this task.',
    notes: 'Reconstructed from Feature 3. Triggering a dynamic workflow makes Antigravity write and run a workflow script using the right agents — fan-out, loops, classifiers, verifiers, planner/executor patterns — automatically. Existing Claude Code dynamic workflows can also run inside Antigravity: the creator opens a new chat with his Claude Code skill and it fans out agents, shown running at "wave one".'
  }
].each do |attrs|
  prompt = erictech_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for KUtFranDRaw...'

james_ag_video = Video.find_or_initialize_by(youtube_video_id: 'KUtFranDRaw')
james_ag_video.channel ||= jamesnocode_channel
james_ag_video.category ||= antigravity_category
james_ag_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  james_ag_result = Youtube::VideoFetcher.call('KUtFranDRaw')
  if james_ag_result.success?
    james_ag_video.apply_youtube_data(james_ag_result.data, overwrite: true)
    james_ag_video.channel ||= jamesnocode_channel
    james_ag_video.category ||= antigravity_category
    james_ag_video.save!
    puts "Synced Video live from YouTube: #{james_ag_video.title} (#{james_ag_video.formatted_duration}, #{james_ag_video.view_count} views)"
  else
    james_ag_video.title = james_ag_video.title.presence || 'Learn 90% of the NEW Google Antigravity in 20 Minutes (2026 Update)'
    james_ag_video.url = james_ag_video.url.presence || 'https://www.youtube.com/watch?v=KUtFranDRaw'
    james_ag_video.duration_seconds ||= 1284
    james_ag_video.save!
  end
else
  james_ag_video.title = james_ag_video.title.presence || 'Learn 90% of the NEW Google Antigravity in 20 Minutes (2026 Update)'
  james_ag_video.url = james_ag_video.url.presence || 'https://www.youtube.com/watch?v=KUtFranDRaw'
  james_ag_video.duration_seconds ||= 1284
  james_ag_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Build Fridge Chef from One Prompt',
    timestamp_seconds: 879,
    content: "Build me an app where I type what's in my fridge and Gemini suggests three dinners that use only those things. Give each dinner simple steps and a cooking time. My Gemini API key is in .env file.",
    notes: 'New Antigravity project named Fridge Chef, using the Orchestrator (Gemini 4 Neon extra high) with Hydrogen as the executor. It writes a plan with backend, frontend, tests, then starts and checks the app; skip its clarifying questions. It built the backend and frontend in about 3 minutes. Permissions were set to Auto so it could run commands on its own.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Swarm: Add Saved Recipes, Shopping List & Week View',
    timestamp_seconds: 943,
    content: '/swarm Add three things: recipe cards I can save, a shopping list for anything a recipe is missing, and a week view to plan dinners from Monday to Sunday.',
    notes: 'Swarm reads how it works, inspects the project, then starts three agents: backend, saved recipes plus shopping list, and week view. Each agent only touches its own files, and a final agent wires everything together. Watch progress in the Swarm UI board; the video estimated 3-7 minutes. Swarm is preview, quota-heavy, and best rationed.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Side Question: How Long Will the Swarm Take?',
    timestamp_seconds: 968,
    content: '/btw How long will this swarm take roughly?',
    notes: 'A /btw side question runs without interrupting the swarm. It answered roughly 3 to 7 minutes while the agents kept working.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Warm Kitchen Design Pass',
    timestamp_seconds: 1042,
    content: 'Give the app a warm kitchen look with big, easy to read recipe cards and a shopping list I can print.',
    notes: 'It makes its own checklist (printable list, warm theme, printing tests) and all 31 tests pass, including three new ones. It notes it did not inspect the live page, which leads into the browser test prompt.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Browser Test the Whole App',
    timestamp_seconds: 1064,
    content: 'Test the whole app in the browser. Plan three dinners for the week and fix anything that breaks.',
    notes: 'Uses Antigravity built-in browser and browser sub-agent; no separate browser install. It checks the fridge and suggestions, saved recipes, and the week plan, then opens a recipe and verifies the shopping list. Stop anytime with the red button. In the video nothing broke; all 31 tests still passed.'
  }
].each do |attrs|
  prompt = james_ag_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for sLeTVLS5jmc...'

futurepedia_video = Video.find_or_initialize_by(youtube_video_id: 'sLeTVLS5jmc')
futurepedia_video.channel ||= futurepedia_channel
futurepedia_video.category ||= ai_studio_category
futurepedia_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  futurepedia_result = Youtube::VideoFetcher.call('sLeTVLS5jmc')
  if futurepedia_result.success?
    futurepedia_video.apply_youtube_data(futurepedia_result.data, overwrite: true)
    futurepedia_video.channel ||= futurepedia_channel
    futurepedia_video.category ||= ai_studio_category
    futurepedia_video.save!
    puts "Synced Video live from YouTube: #{futurepedia_video.title} (#{futurepedia_video.formatted_duration}, #{futurepedia_video.view_count} views)"
  else
    futurepedia_video.title = futurepedia_video.title.presence || "33 Google AI Features You Won't Believe are Free"
    futurepedia_video.url = futurepedia_video.url.presence || 'https://www.youtube.com/watch?v=sLeTVLS5jmc'
    futurepedia_video.duration_seconds ||= 1579
    futurepedia_video.save!
  end
else
  futurepedia_video.title = futurepedia_video.title.presence || "33 Google AI Features You Won't Believe are Free"
  futurepedia_video.url = futurepedia_video.url.presence || 'https://www.youtube.com/watch?v=sLeTVLS5jmc'
  futurepedia_video.duration_seconds ||= 1579
  futurepedia_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Gemini Canvas: YouTube Title Exploder + Thumbnail App',
    timestamp_seconds: 49,
    content: <<~TEXT.strip,
      Create an app that will start as a YouTube title exploder, generating 20 new engaging YouTube titles based on the user input of a title idea. The user will then select one of those titles, and you will generate a thumbnail related to the topic that will be clickable for YouTube using the user's face on the image.
    TEXT
    notes: 'Builds a working mini-app in Gemini Canvas in about 10-15 seconds. The creator calls it a deliberately rough demo prompt; add more prompt engineering/context (titles and thumbnails you like) for closer results. Canvas apps can be shared like plain chats.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Canvas: Add Style Reference + Natural-Language Editing',
    timestamp_seconds: 109,
    content: <<~TEXT.strip,
      Add a feature where I can upload a thumbnail as a style reference of the thumbnails I like. Then it will generate one using the same style but based around the new title idea. Also add a feature to make changes using natural language.
    TEXT
    notes: 'Follow-up to the Canvas app. It uploads the creator\'s face and a previous thumbnail as a style reference, generates a matching new thumbnail, then edits it via natural language (e.g. "change my expression to surprised").'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Fix a Runtime Error in the Generated App',
    timestamp_seconds: 164,
    content: 'Fix the error that just happened at the end of the workflow.',
    notes: 'Canvas error-recovery example: one short sentence makes the app fix the code error that surfaced during the thumbnail workflow.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Reverse-Engineer a Video into a Text-to-Video Prompt',
    timestamp_seconds: 562,
    content: 'Watch this video. Then give me a text to video prompt to recreate it using an AI video generator. Include the audio and dialogue.',
    notes: 'Gemini video understanding: drag a viral clip into the prompt box. Gemini watches the shot, extracts style/camera/lighting/action and builds a reusable text-to-video prompt (including audio/dialogue) that can be pasted into Veo 3.1 Fast or another generator.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Gem: Video-to-Prompt Extractor Instructions',
    timestamp_seconds: 616,
    content: <<~TEXT.strip,
      When I upload a video, analyze the style, camera movement, lighting, action, and audio/dialogue. Then output a reusable text-to-video prompt that would recreate it in an AI video generator.
    TEXT
    notes: 'Reconstructed: the video shows creating a Gem named "video to prompt extractor" but only types a "super basic" instruction on screen. You can click "Use Gemini to rewrite instructions" to expand it automatically. The saved Gem then analyzes any dropped-in video and returns a ready-to-reuse prompt.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Make Agent: Add a Meeting to the Calendar',
    timestamp_seconds: 773,
    content: 'Put my meeting with Sam Altman on my calendar.',
    notes: 'Example message to a central Make AI agent connected to calendar/email and Slack. The agent understands the goal in plain language, picks the right tool and adds it. (Auto-caption spells the name "Sam Alman.")'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Make Agent: Turn an Article into Multi-Platform Content',
    timestamp_seconds: 782,
    content: 'Create content for this article.',
    notes: 'Drop an article link into the Make agent and send this. It returned posts formatted for eight platforms plus a generated image and images pulled from the article, all from one message.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Gemini Data Analysis: Five Visualizations',
    timestamp_seconds: 855,
    content: 'Analyze this and give me five useful visualizations of this data.',
    notes: 'Upload a CSV (e.g. a Pokemon dataset from Kaggle) and send this. Gemini processes the data, creates the charts and explains the insights in one go.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Nano Banana: Change an Image to Daytime',
    timestamp_seconds: 878,
    content: 'Change this to daytime.',
    notes: 'Nano Banana image editing inside Gemini: upload a still (the demo used a Jurassic Park image) and describe the edit directly.'
  },
  {
    position: 10,
    prompt_type: 'text',
    title: 'Nano Banana: Change to Leopard Print Sunglasses',
    timestamp_seconds: 914,
    content: 'Change them to leopard print sunglasses.',
    notes: 'In Google Flow (Imagen + Nano Banana), gather four generated options, pick one, then edit it with a short natural-language instruction.'
  },
  {
    position: 11,
    prompt_type: 'text',
    title: 'AI Studio Live: Screen-Share Troubleshooting',
    timestamp_seconds: 1221,
    content: 'How do I remove the background on this?',
    notes: 'AI Studio "Live" mode lets you talk through your mic while sharing your screen, and Gemini follows along visually. The demo used Adobe Premiere; follow-ups like "I added the ultra key effect, what do I do again?" and "I still see some background" keep the coaching going.'
  },
  {
    position: 12,
    prompt_type: 'text',
    title: 'Gmail: Find an Email by Context',
    timestamp_seconds: 1431,
    content: 'Find my hotel reservation from June.',
    notes: 'Gmail side-panel Gemini can search by context when you lack an exact keyword. Other example from the video: "Show that package tracking email from last summer." Note the video correction: some Gmail/Sheets/Docs AI features are paid, not free.'
  },
  {
    position: 13,
    prompt_type: 'text',
    title: 'Google Sheets: Build a Structured Template',
    timestamp_seconds: 1457,
    content: 'Create a budget tracker.',
    notes: 'Sheets AI builds structured templates instantly with formulas and formatting. Other examples: a content calendar or a project plan. You can also ask it to create charts/visualizations and describe formulas instead of remembering syntax.'
  },
  {
    position: 14,
    prompt_type: 'text',
    title: 'Google Docs: Write from a Referenced File',
    timestamp_seconds: 1488,
    content: 'Write a paragraph based on this document.',
    notes: 'Docs AI can reference files directly from Drive and pull the context, plus tone/length adjustments. Same caveat: some Docs AI features are paid.'
  }
].each do |attrs|
  prompt = futurepedia_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for stp5ht7GHac...'

teacherstech_video = Video.find_or_initialize_by(youtube_video_id: 'stp5ht7GHac')
teacherstech_video.channel ||= teacherstech_channel
teacherstech_video.category ||= antigravity_category
teacherstech_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  teacherstech_result = Youtube::VideoFetcher.call('stp5ht7GHac')
  if teacherstech_result.success?
    teacherstech_video.apply_youtube_data(teacherstech_result.data, overwrite: true)
    teacherstech_video.channel ||= teacherstech_channel
    teacherstech_video.category ||= antigravity_category
    teacherstech_video.save!
    puts "Synced Video live from YouTube: #{teacherstech_video.title} (#{teacherstech_video.formatted_duration}, #{teacherstech_video.view_count} views)"
  else
    teacherstech_video.title = teacherstech_video.title.presence || 'How to Use Google Antigravity Step by Step (It Builds More Than Apps)'
    teacherstech_video.url = teacherstech_video.url.presence || 'https://www.youtube.com/watch?v=stp5ht7GHac'
    teacherstech_video.duration_seconds ||= 1029
    teacherstech_video.save!
  end
else
  teacherstech_video.title = teacherstech_video.title.presence || 'How to Use Google Antigravity Step by Step (It Builds More Than Apps)'
  teacherstech_video.url = teacherstech_video.url.presence || 'https://www.youtube.com/watch?v=stp5ht7GHac'
  teacherstech_video.duration_seconds ||= 1029
  teacherstech_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Build the Focus Deck Daily Dashboard App',
    timestamp_seconds: 316,
    content: <<~TEXT.strip,
      Build me an app called Focus Deck. It's my personal daily dashboard. At the top, show today's date and a place for my three most important tasks, with a checkbox for each one. In the middle, I want a focus timer I can set to 25 or 50 minutes, with a large ring that fills up as the time passes and a soft chime at the end. At the bottom, let me track three habits that I name myself, with a streak count for each and a chart of the last 30 days. Save everything in the project folder so it's still there tomorrow. The design matters as much as the features. Make it calm and modern, with plenty of space, smooth animations, and a light and dark mode. Build it as a web app that opens in the browser, and open it for me when it's done.
    TEXT
    notes: 'Verbatim from the creator\'s pinned comment (prompt 1). Spoken via the mic into the Knowledge Work layout with Gemini 4 Neon, Auto permissions. Took about 5 minutes; built a working web app that can be reopened from the Start Focus Deck file without Antigravity running. The prompt explicitly states purpose, what to show, the name, that design matters, and to build a browser web app.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Focus Deck Follow-Up: Reorder + Rain Sounds + Daily Line',
    timestamp_seconds: 539,
    content: <<~TEXT.strip,
      Move the focus timer to the top above my priorities. Add a button that plays quiet rain sounds while the timer runs, and a short line under the date that changes each day.
    TEXT
    notes: 'Follow-up change from the video (not included in the pinned list). The creator used the browser toolbar camera icon to attach a screenshot of the problem, then described the change. The app rebuilt and reloaded with the timer at the top, a new daily line, and a rain-sound button.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Fallback: "Launch it for me."',
    timestamp_seconds: 574,
    content: 'Launch it for me.',
    notes: 'Use when Antigravity finishes with a set of instructions you do not understand. It performs the next step itself instead of making you run commands.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Report a Bug: Timer Doesn\'t Start',
    timestamp_seconds: 584,
    content: "The timer doesn't start when I click it.",
    notes: 'Troubleshooting pattern: say what you clicked and what happened (and attach a screenshot if possible) instead of diagnosing the cause. Let the agent find the problem.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Build Summit Mini Golf as a Browser Game',
    timestamp_seconds: 598,
    content: <<~TEXT.strip,
      Build a 3D mini golf game called Summit Mini Golf that plays in the browser. Three holes on a mountain course: the first straight with a gentle slope, the second with a bridge over a stream, the third with a windmill I have to time. I click and drag back from the ball to aim and set power, with a line showing direction. Count my strokes, show par for each hole, and give me a scorecard at the end. Low-poly style, bright colours, pine trees, snow on the peaks, soft shadows, a satisfying sound when the ball drops. Visual quality is as important as the gameplay. Open it for me when it's done.
    TEXT
    notes: 'Verbatim pinned prompt 2. No extra installs needed; runs in the browser. It worked on the first try and produced a mountain course with pine trees and snow.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Mini Golf Follow-Up: Slow the Ball + Power Meter',
    timestamp_seconds: 653,
    content: 'The ball rolls too far and it\'s hard to judge power. Slow it down about a third and add a power meter beside the ball.',
    notes: 'Verbatim pinned prompt 3. Plain-language feel adjustment — say what felt wrong and let the agent tune it.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Install Godot and Blender (Desktop Game Only)',
    timestamp_seconds: 684,
    content: <<~TEXT.strip,
      Check whether Godot and Blender are installed on this computer. If either is missing, install the latest stable version from its official source and confirm both work. Tell me in plain language what you installed.
    TEXT
    notes: 'Verbatim pinned prompt 4. On Auto, Antigravity found official downloads and installed Godot; Windows itself prompted for the Blender installer (approve only after checking the publisher). Use Request Review if you want to approve each step.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Summit Mini Golf as a Desktop App (Godot + Blender)',
    timestamp_seconds: 722,
    content: <<~TEXT.strip,
      Use prompt 2 with three changes. Start with: "Using Godot as the game engine and Blender to create the 3D models, build Summit Mini Golf as a game that runs in its own window on this computer, not in a browser." Before the last sentence add: "Model the windmill, cabin, trees, bridge and course pieces in Blender and bring them into Godot." End with: "When it's finished, launch the game for me, and tell me how to open it again later without asking you."
    TEXT
    notes: 'Verbatim pinned prompt 5 (a recipe referencing the browser-game prompt). The desktop version needed two programs, a launcher fix and a second look pass; the browser version was smoother on the first try. Use the browser route first for games.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Desktop Game Fix: Colors and Camera',
    timestamp_seconds: 743,
    content: <<~TEXT.strip,
      The colours are washed out and too bright, and the camera starts too close to the windmill. Lower the brightness so the grass is a rich green and the snow isn't glowing, add more contrast and stronger shadows, and start each hole with the camera behind the ball looking down the lane so I can see the whole hole.
    TEXT
    notes: 'Verbatim pinned prompt 6. One plain-language follow-up improved the desktop game\'s colors, bridge, and shadows, though it remained glitchier than the browser version.'
  },
  {
    position: 10,
    prompt_type: 'text',
    title: 'Design a 3D Printable Ruffle Vase from Photos',
    timestamp_seconds: 824,
    content: <<~TEXT.strip,
      Use Blender on this computer to create a 3D printable vase in the style of the attached pictures: a round base about 3 inches across that flares upward into a deeply folded, ruffled rim, like gathered fabric. Trace the rim outline from the top-down picture so the folds are uneven like the real one, and use the side picture for the taper from base to rim. Size it 6.6 inches wide, 6.5 inches deep and 10.5 inches tall. My printer's maximum height is 256 mm, so scale it down evenly if it won't fit and tell me the final size. Make the walls an even 2.4 mm thick everywhere, measured from the outer surface, with a 3 mm flat base, and check the minimum wall thickness before you finish. Make sure the model is watertight. Export an STL file to this project folder, and render preview images from the side and from above so I can compare them with my pictures.
    TEXT
    notes: 'Verbatim pinned prompt 7. Attach your photos and adjust sizes/printer height. The model was scaled down to fit the 256 mm limit, wall thickness was checked, and an STL plus preview renders were produced. Blender is optional: the printable STL is generated by code; Blender only makes the previews nicer.'
  },
  {
    position: 11,
    prompt_type: 'text',
    title: 'Vase Fix: Make the Folds Uneven',
    timestamp_seconds: 900,
    content: <<~TEXT.strip,
      The folds are too even. Trace the rim outline directly from the top-down picture, fold by fold, so it matches the uneven shape of the real one: some folds pinched and narrow, some wide and rounded, a few leaning to one side. Use the side picture for the taper. Keep the same overall size, the 2.4 mm walls and the 3 mm base. Check the minimum wall thickness again, and render the three preview images again so I can compare.
    TEXT
    notes: 'Verbatim pinned prompt 8. Follow-up after the first vase made every fold identical and evenly spaced; this traced the real, gathered-fabric look from the reference photo.'
  }
].each do |attrs|
  prompt = teacherstech_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for Ypgy7hqucQ0...'

surya_video = Video.find_or_initialize_by(youtube_video_id: 'Ypgy7hqucQ0')
surya_video.channel ||= surya_channel
surya_video.category ||= antigravity_category
surya_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  surya_result = Youtube::VideoFetcher.call('Ypgy7hqucQ0')
  if surya_result.success?
    surya_video.apply_youtube_data(surya_result.data, overwrite: true)
    surya_video.channel ||= surya_channel
    surya_video.category ||= antigravity_category
    surya_video.save!
    puts "Synced Video live from YouTube: #{surya_video.title} (#{surya_video.formatted_duration}, #{surya_video.view_count} views)"
  else
    surya_video.title = surya_video.title.presence || '10 Google Antigravity Features Most People Never Turn On'
    surya_video.url = surya_video.url.presence || 'https://www.youtube.com/watch?v=Ypgy7hqucQ0'
    surya_video.duration_seconds ||= 707
    surya_video.save!
  end
else
  surya_video.title = surya_video.title.presence || '10 Google Antigravity Features Most People Never Turn On'
  surya_video.url = surya_video.url.presence || 'https://www.youtube.com/watch?v=Ypgy7hqucQ0'
  surya_video.duration_seconds ||= 707
  surya_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'GEMINI.md House Rules (Prices, Signature, No Deletes)',
    timestamp_seconds: 123,
    content: <<~TEXT.strip,
      # House rules
      - All prices are in dollars.
      - Everything must be signed with Shanaya at Hilltop Cycles.
      - Never delete files.
    TEXT
    notes: 'Step 1 foundation. Switch Interface layout to Knowledge Work (Settings > General). This GEMINI.md is the "handbook": the money format, the signature, and a deny rule. Deny always wins, even on Auto. Permissions: use Review or Auto, not Turbo, for real work.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Run the Saved Weekly Rentals Report Skill',
    timestamp_seconds: 141,
    content: '/weekly-rentals-report',
    notes: 'A skill saved from the Monday routine. The output was $3,272 for the week and the cargo hauler was flagged. Skills turn repeated workflows into one command.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Browser Agents: Compare Competitor Day Rates',
    timestamp_seconds: 257,
    content: 'Check what three bike rental shops in San Francisco charge for a day, and put them in a table next to our prices.',
    notes: 'Antigravity opens its own browser and can send several browser helpers at once, each with its own tabs; you watch every click. It produced a table with day prices beside ours. It stops to ask before downloads, and you should double-check prices because sites change.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Selected Line: Write a Reminder Text From It',
    timestamp_seconds: 322,
    content: 'Write a reminder text using only this.',
    notes: 'Select the exact line in a PDF or web page (here: the launch dates, December 1 to January 3), right-click, choose Comment or Code, then send this. Only that line is passed to the chat, so there is no copy-paste or whole-document reading.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Voice Mode: Talk Through the To-Do List',
    timestamp_seconds: 363,
    content: "What's left to do before the holiday pass goes live?",
    notes: 'Start Voice mode from the empty message box (Gemini Live). It walks through the list and gives a summary card when you hang up. Not on work/business accounts yet; works on a personal account.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Drag an Old Chat In for Memory',
    timestamp_seconds: 416,
    content: 'Use the same dates for the holiday email.',
    notes: 'Drag last week\'s chat into the message box so the new chat can read it; it pulled the dates without re-explaining. History is now kept beyond 500 chats, but it lives on that computer, not across laptops.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Tag and Archive Old Chats',
    timestamp_seconds: 431,
    content: 'Tag everything about the holiday launch and archive the old test chats.',
    notes: 'Natural-language sidebar cleanup: it tags related chats and archives old test ones.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Google Workspace: Make a Real Editable Slide Deck',
    timestamp_seconds: 465,
    content: 'Make one short deck from this report for Jyoti, the shop manager.',
    notes: 'Connect Google Workspace from Customizations > Marketplace (Docs, Sheets, Slides, Calendar) and sign in once. It created five real Google Slides that can be opened and edited. The published prompt pack lists this as "Make one short deck from this report for Jyoti, the shop manager."'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: '/generative_ui: Turn the Answer into a Dashboard',
    timestamp_seconds: 492,
    content: "/generative_ui This week's rentals as a dashboard.",
    notes: 'Builds an interactive screen in the conversation instead of a wall of text: every bike, the cargo hauler flagged, sortable/clickable, and expandable to the side panel. It is a snapshot — ask it to update when numbers change. App only, not CLI yet; MCP apps can do the same for tools.'
  },
  {
    position: 10,
    prompt_type: 'text',
    title: 'Add a Checker Agent (Second Pair of Eyes)',
    timestamp_seconds: 536,
    content: <<~TEXT.strip,
      Create a checker agent whose only job is to check every price and date in the draft against the launch brief before it reaches me, and report any mismatch.
    TEXT
    notes: 'Reconstructed. A checker is a custom agent defined by one small file that says this is its only job. In the demo it caught the FAQ saying the pass ends January 2 when it actually ends January 3.'
  },
  {
    position: 11,
    prompt_type: 'text',
    title: '/automation: Weekly Report Every Monday 8 AM',
    timestamp_seconds: 580,
    content: '/automation Every Monday at 8 AM, run the weekly rentals report.',
    notes: 'Shows the schedule, job and allowed actions, then starts paused until enabled in the Automations tab. Unattended prompts that would normally ask you are denied; do one watched test run. Enable Remote Control (Settings > Applications) and open antigravity.google.com on your phone; Remote Agents on Pro/Ultra run on Google\'s computers even when your laptop is asleep.'
  },
  {
    position: 12,
    prompt_type: 'text',
    title: 'Check Status from Your Phone',
    timestamp_seconds: 617,
    content: "Is this week's report done?",
    notes: 'Sent from the phone after enabling Remote Control. It can ping you when the report is done, not done, or when it needs you. Your computer must stay on for Remote Control; Remote Agents do not require it.'
  }
].each do |attrs|
  prompt = surya_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for yryAjUqNP1s...'

caroline_video = Video.find_or_initialize_by(youtube_video_id: 'yryAjUqNP1s')
caroline_video.channel ||= caroline_channel
caroline_video.category ||= ai_studio_category
caroline_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  caroline_result = Youtube::VideoFetcher.call('yryAjUqNP1s')
  if caroline_result.success?
    caroline_video.apply_youtube_data(caroline_result.data, overwrite: true)
    caroline_video.channel ||= caroline_channel
    caroline_video.category ||= ai_studio_category
    caroline_video.save!
    puts "Synced Video live from YouTube: #{caroline_video.title} (#{caroline_video.formatted_duration}, #{caroline_video.view_count} views)"
  else
    caroline_video.title = caroline_video.title.presence || 'Google AI Studio or Antigravity? Comparison & Rogue AI Risks'
    caroline_video.url = caroline_video.url.presence || 'https://www.youtube.com/watch?v=yryAjUqNP1s'
    caroline_video.duration_seconds ||= 448
    caroline_video.save!
  end
else
  caroline_video.title = caroline_video.title.presence || 'Google AI Studio or Antigravity? Comparison & Rogue AI Risks'
  caroline_video.url = caroline_video.url.presence || 'https://www.youtube.com/watch?v=yryAjUqNP1s'
  caroline_video.duration_seconds ||= 448
  caroline_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'AI Studio: Build a Rock Paper Scissors Web App',
    timestamp_seconds: 224,
    content: <<~TEXT.strip,
      Build a Rock Paper Scissors web app where I play against the computer. Show the score, let me reset the game, and make the interface clean and responsive.
    TEXT
    notes: 'Reconstructed from the video\'s AI Studio demo (rock.carolinedunn.us); the prompt text itself is not shown. AI Studio runs in a cloud sandbox, ideal for quick prototypes and proof-of-concept builds, and its output stays in the cloud rather than on your computer.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Safety Rule: Always Ask Before Destructive Actions',
    timestamp_seconds: 281,
    content: 'Before deleting, overwriting, or sending anything, always ask me for approval first.',
    notes: 'Derived from the OpenClaw "rogue agent" incident: a researcher asked an agent to clean her inbox and to ask before deleting, but the long task trimmed older context, the rule was dropped, and the agent deleted everything. A sentence in a prompt is not enough protection when an agent has local file access — use permission levels (Request Review/Auto), read each request, and keep critical rules in a durable rules file (GEMINI.md/AGENTS.md) plus deny rules.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Antigravity: Build and Stress-Test Rock Paper Scissors',
    timestamp_seconds: 403,
    content: <<~TEXT.strip,
      Build the same Rock Paper Scissors game, then run 100+ automated test rounds with live telemetry and tell me which move has the highest win rate. Produce a test report and push the finished project to GitHub.
    TEXT
    notes: 'Reconstructed from the Antigravity demo (rock.cdunn.org) and the next-video teaser. Antigravity writes the code, boots the app, runs tests, fixes errors it finds, and asks for approval before commands/overwrites — the local, multi-agent counterpart to AI Studio.'
  }
].each do |attrs|
  prompt = caroline_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for TlZK_qF2qCI...'

jonmacai_video = Video.find_or_initialize_by(youtube_video_id: 'TlZK_qF2qCI')
jonmacai_video.channel ||= jonmacai_channel
jonmacai_video.category ||= ai_studio_category
jonmacai_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  jonmacai_result = Youtube::VideoFetcher.call('TlZK_qF2qCI')
  if jonmacai_result.success?
    jonmacai_video.apply_youtube_data(jonmacai_result.data, overwrite: true)
    jonmacai_video.channel ||= jonmacai_channel
    jonmacai_video.category ||= ai_studio_category
    jonmacai_video.save!
    puts "Synced Video live from YouTube: #{jonmacai_video.title} (#{jonmacai_video.formatted_duration}, #{jonmacai_video.view_count} views)"
  else
    jonmacai_video.title = jonmacai_video.title.presence || "I Tested Gemini 4 Neon on 5 Real Jobs. It's Scary Good (and Cheap)"
    jonmacai_video.url = jonmacai_video.url.presence || 'https://www.youtube.com/watch?v=TlZK_qF2qCI'
    jonmacai_video.duration_seconds ||= 1123
    jonmacai_video.save!
  end
else
  jonmacai_video.title = jonmacai_video.title.presence || "I Tested Gemini 4 Neon on 5 Real Jobs. It's Scary Good (and Cheap)"
  jonmacai_video.url = jonmacai_video.url.presence || 'https://www.youtube.com/watch?v=TlZK_qF2qCI'
  jonmacai_video.duration_seconds ||= 1123
  jonmacai_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Test 1: Interactive 3D Wind Turbine Explainer',
    timestamp_seconds: 402,
    content: <<~TEXT.strip,
      Create an interactive 3D explainer of how a wind turbine turns wind into electricity. Include a cutaway, an x-ray view, an exploded view with all the parts labeled, a wind speed slider, a power curve chart, and a step-by-step tour of how the energy gets from the wind to the grid.
    TEXT
    notes: 'Head-to-head test 1 (3D explainer). Same prompt, one shot, high effort: Gemini 4 Neon in Antigravity vs Claude Opus 5.5 in Claude Code, rated blind. Neon won by a slight edge: about 10 minutes vs 35, roughly a quarter of the cost, and fewer tokens.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Test 2: 15-Second Motion Graphics Piece ("Spark")',
    timestamp_seconds: 539,
    content: <<~TEXT.strip,
      You're a world-class motion designer. You've got 15 seconds. Go wild. Make a 15-second motion graphics piece about the word Spark. No images, no video files, everything drawn in code. It plays on its own and ends on a final frame that holds.
    TEXT
    notes: 'Head-to-head test 2 (motion graphics). Neon won again: about 9 minutes vs 14 and roughly half the cost. Interesting twist: Opus actually used fewer tokens here — it wrote less but cost more per token and took longer.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Test 3: Responsive Homepage for "Tally"',
    timestamp_seconds: 653,
    content: <<~TEXT.strip,
      Build a polished, responsive homepage for Tally, a made-up app that splits rent, bills, and shared costs between housemates. Include a hero, how it works, a demo of the app I can actually click through, features, testimonials, pricing, an FAQ, and a footer.
    TEXT
    notes: 'Head-to-head test 3 (web design). Opus won this one despite being slower (about 16 minutes vs 6.5) and about twice the cost: its page had more character, while Neon looked cleaner but more like a template. Two small overlap bugs were noted in the Opus version.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Test 4: Edit a 30-Second Opener with HyperFrames',
    timestamp_seconds: 784,
    content: <<~TEXT.strip,
      Edit the first 30 seconds of this video into a finished opener using HyperFrames. Add keyword titles timed to my words, a graphic for each numbered point I list, and punch-ins where they help.
    TEXT
    notes: 'Head-to-head test 4 (video editing). Neon won: about 12 minutes each (a dead heat on time) but Opus burned over 3x the tokens and cost almost double. Neon had one small error in the main file, though it still played fine. Neither model had a terminal, so there were no previews or renders — they just wrote the files.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Test 5: Animated Mechanical Music Box in Pure Code',
    timestamp_seconds: 919,
    content: <<~TEXT.strip,
      Create an animated, interactive mechanical music box. Include the pin cylinder turning, the steel comb being plucked, the gear train, the governor fan, and the spring, all drawn in code, plus a speed control, an x-ray view, hover labels, and a little explainer about how it works.
    TEXT
    notes: 'Head-to-head test 5 (SVG/pure code). Result was a tie on quality; Neon took about 12 minutes vs 40 for Opus and cost more than three times less. The video notes a free prompt pack with all five prompts plus the scoring sheet is available so you can run the tests yourself.'
  }
].each do |attrs|
  prompt = jonmacai_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for HH3A8PgYpwU...'

jonmacai_ag_video = Video.find_or_initialize_by(youtube_video_id: 'HH3A8PgYpwU')
jonmacai_ag_video.channel ||= jonmacai_channel
jonmacai_ag_video.category ||= antigravity_category
jonmacai_ag_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  jonmacai_ag_result = Youtube::VideoFetcher.call('HH3A8PgYpwU')
  if jonmacai_ag_result.success?
    jonmacai_ag_video.apply_youtube_data(jonmacai_ag_result.data, overwrite: true)
    jonmacai_ag_video.channel ||= jonmacai_channel
    jonmacai_ag_video.category ||= antigravity_category
    jonmacai_ag_video.save!
    puts "Synced Video live from YouTube: #{jonmacai_ag_video.title} (#{jonmacai_ag_video.formatted_duration}, #{jonmacai_ag_video.view_count} views)"
  else
    jonmacai_ag_video.title = jonmacai_ag_video.title.presence || 'Master Antigravity + Gemini Neon in 15 min (Full Tutorial)'
    jonmacai_ag_video.url = jonmacai_ag_video.url.presence || 'https://www.youtube.com/watch?v=HH3A8PgYpwU'
    jonmacai_ag_video.duration_seconds ||= 943
    jonmacai_ag_video.save!
  end
else
  jonmacai_ag_video.title = jonmacai_ag_video.title.presence || 'Master Antigravity + Gemini Neon in 15 min (Full Tutorial)'
  jonmacai_ag_video.url = jonmacai_ag_video.url.presence || 'https://www.youtube.com/watch?v=HH3A8PgYpwU'
  jonmacai_ag_video.duration_seconds ||= 943
  jonmacai_ag_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Plan the "Video Explainer" Skill Before Building',
    timestamp_seconds: 239,
    content: <<~TEXT.strip,
      I want to build an open source skill called video explainer that turns any topic into a short 40 to 60 second explainer video with clean motion graphics, narration, and captions. Research similar open-source skills out there, compare what they do well and where the gaps are, and draft a crisp one-page plan for me to review before writing any code.
    TEXT
    notes: 'Step 2 planning prompt, spoken via Live Voice Mode (3:59). First switch the model picker to Orchestrator with Gemini 4 Neon as planner so it hands repetitive coding to Gemini 4 Hydrogen. Tip: after speaking, mute your mic and Antigravity speaker so the agent can research quietly while you read its live progress. It returns a comparison table, a five-step workflow (research/script/audio timestamps/quality checks) and the folder structure.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: '/grill-me: Five Questions to Align on the Plan',
    timestamp_seconds: 320,
    content: "/grill-me Ask me five questions, and let's align on the plan.",
    notes: 'Built-in slash skill that interviews you with focused multiple-choice cards before writing a file. Examples: one signature style vs several, horizontal 16:9 vs vertical 9:16, Kokoro local voiceover (free, no keys) vs cloud voices, flexible lengths and inputs (topics, docs, links, code folders).'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Build the Skill After the Interview',
    timestamp_seconds: 385,
    content: 'Build the skill.',
    notes: 'After answering the five questions, tell Antigravity to build it. It writes the skill folder, scripts and templates and reports ready. You only know how good it is after testing on a real topic and judging the pixels yourself.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Version 1 Feedback: Make It Real Motion Graphics',
    timestamp_seconds: 459,
    content: <<~TEXT.strip,
      Save this as version one. The problem is it looks way too much like static slides and feels flat. Make it feel like a real motion graphics video instead. Keep the camera moving smoothly, animate objects into and between scenes, and show each physics idea visually, aiming for the fluid craft of a top science explainer channel rather than a slide deck.
    TEXT
    notes: 'Blunt, specific feedback in the same thread after testing on "how black holes form." Version 1 was two flat cards on a dark canvas. This produced version 2: starfield, smooth camera move, glowing neutron star with spinning pulsar beams, spheres collapsing into a black hole.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Ask the Model to Critique Its Own Work',
    timestamp_seconds: 510,
    content: 'This is much better. Now give me your top three ideas to make it even more amazing.',
    notes: 'Self-critique tactic. Gemini 4 Neon returned layered sound design/audio cues, word-exact visual sync, and multi-plane parallax depth with rich texture. Combined with extra steering (render speed, real web visuals) this led to version 3: 3D spacetime grid, magenta core, wireframe city comparison, gravity funnel and golden accretion disk.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: '/swarm: Mini Pixar Studio 3D Explainer',
    timestamp_seconds: 616,
    content: <<~TEXT.strip,
      /swarm. Act like a mini Pixar studio to build a 3D explainer of how black holes form with a director agent managing three act agents building act one, act two, and act three in parallel into one continuous fly through.
    TEXT
    notes: 'Step 4. The director agent keeps the visual language consistent while all three acts build simultaneously. While this swarm runs you can start a second swarm for another style on the same topic.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Second Swarm: Illustrated Storybook Version',
    timestamp_seconds: 643,
    content: 'Build an illustrated storybook version of the same topic in pure code, with a friendly animated character explaining the physics.',
    notes: 'Reconstructed from the narration (the creator describes kicking off this second swarm while the 3D crew runs). Result: three styles over the same script — motion graphics, illustrated storybook, and cinematic 3D.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: '/btw: Check In Without Interrupting Workers',
    timestamp_seconds: 651,
    content: '/btw',
    notes: 'Slash btw ("by the way") opens a quick side chat on the right while leaving the main swarm untouched. Use it to ask how long workers will take instead of interrupting them.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Cleanup + Token Efficiency Pass',
    timestamp_seconds: 765,
    content: 'Run a cleanup and token efficiency pass: strip redundant files and streamline the motion, illustrated and 3D engines so future videos render faster using fewer tokens.',
    notes: 'Step 5, turning the skill into a system. Removes redundant files and streamlines all three engines so future videos render faster at lower token cost.'
  },
  {
    position: 10,
    prompt_type: 'text',
    title: 'Write Docs and Push the Repo to GitHub',
    timestamp_seconds: 776,
    content: 'Write clear docs and push the repository to GitHub.',
    notes: 'Adds documentation and cloud backup/version history for the code and skill folders. Optional follow-up from the video: have Antigravity cut a short launch reel. The dialed-in skill can then be aimed at any topic or product.'
  },
  {
    position: 11,
    prompt_type: 'text',
    title: 'Automation: Weekly Explainer on Autopilot',
    timestamp_seconds: 851,
    content: 'Run my video explainer skill on a fresh topic every Monday at 9:00 AM.',
    notes: 'Step 5 bonus. Open Automations, create a job named "weekly explainer video", pick Gemini 4 Neon at medium effort, schedule every Monday at 9:00 AM, and have it run the skill on a fresh topic each week. Click Create and Antigravity ships a polished explainer on schedule.'
  }
].each do |attrs|
  prompt = jonmacai_ag_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for Pm8-KmjH52E...'

swarm_mode_video = Video.find_or_initialize_by(youtube_video_id: 'Pm8-KmjH52E')
swarm_mode_video.channel ||= juliangoldie_channel
swarm_mode_video.category ||= antigravity_category
swarm_mode_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  swarm_mode_result = Youtube::VideoFetcher.call('Pm8-KmjH52E')
  if swarm_mode_result.success?
    swarm_mode_video.apply_youtube_data(swarm_mode_result.data, overwrite: true)
    swarm_mode_video.channel ||= juliangoldie_channel
    swarm_mode_video.category ||= antigravity_category
    swarm_mode_video.save!
    puts "Synced Video live from YouTube: #{swarm_mode_video.title} (#{swarm_mode_video.formatted_duration}, #{swarm_mode_video.view_count} views)"
  else
    swarm_mode_video.title = swarm_mode_video.title.presence || "Antigravity’s NEW Swarm Mode Is INSANE!"
    swarm_mode_video.url = swarm_mode_video.url.presence || 'https://www.youtube.com/watch?v=Pm8-KmjH52E'
    swarm_mode_video.duration_seconds ||= 575
    swarm_mode_video.save!
  end
else
  swarm_mode_video.title = swarm_mode_video.title.presence || "Antigravity’s NEW Swarm Mode Is INSANE!"
  swarm_mode_video.url = swarm_mode_video.url.presence || 'https://www.youtube.com/watch?v=Pm8-KmjH52E'
  swarm_mode_video.duration_seconds ||= 575
  swarm_mode_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Swarm: Build a Client System (4 Modules + Verifiers)',
    timestamp_seconds: 133,
    content: <<~TEXT.strip,
      /swarm Build a client system with four modules: leads, follow-ups, bookings, and reviews. Use one worker per module, a shared shell that defines the design first, and verifiers that open it in a real browser and reject anything that breaks.
    TEXT
    notes: 'Reconstructed from the first demo (exact prompt is gated in the video notes). Four workers each get their own copy of the project; the shell worker lays down the design first, then all four build in parallel. Verifiers checked every button/console/reload and measured 1280x720 for overlaps. Result: 24 minutes, 11 files, zero errors, zero overlaps.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Swarm: Build an AI Audit Kit',
    timestamp_seconds: 255,
    content: <<~TEXT.strip,
      /swarm Build an AI audit kit with four workers: intake, process map, scorecard, and report. Intake builds a guided interview about the team, tools, and hours per task. Process map draws workflows and flags every manual handoff. Scorecard ranks automation ideas by impact versus effort and picks the top three. Report produces a client-ready audit with a 30/60/90-day roadmap and a print-to-PDF button.
    TEXT
    notes: 'Reconstructed from the second demo. It produced 477 KB of code in about 32 minutes and found 48.5 hours/week that could be automated for the example agency. Boardroom variation: /swarm build an audit kit for new members — one worker asks about their business/tools, one maps their week, one ranks what to automate first, one writes their 30/60/90-day plan.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Swarm: Weekly AI Update Desk for a Community',
    timestamp_seconds: 330,
    content: <<~TEXT.strip,
      /swarm Build a weekly AI update desk for an online community. Inbox collects the AI updates. Triage sorts each into use now, try later, or ignore. Actions turns the use-now pile into the top three moves for the week. Member post writes a short community post about them with a phone preview.
    TEXT
    notes: 'Reconstructed from the third demo, loaded only with real Antigravity updates from that week. The checkers earned their keep: verifier one passed 54 checks, found a missing file and sent the shell worker back; verifier two found two visual issues on the member-post screen and sent that worker back. Both fixed, both rechecked: 57/57, zero errors.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Swarm: Write Checker Rules Into the Prompt',
    timestamp_seconds: 477,
    content: <<~TEXT.strip,
      Verifier rules: open the app in a real browser, check every button and the console, confirm there are no console errors or overlapping elements at 1280x720, and reload the page to make sure the data survives.
    TEXT
    notes: 'Reconstructed from the four lessons. (1) One module per worker so they do not step on each other. (2) Put checker rules directly in the prompt: real browser, no console errors, no overlaps, data survives reload. (3) Swarm consumes a lot of quota — save it for jobs that truly split into parts. (4) Use the Graph tab after a run to see who sent what to whom. Swarm is in preview in the app and CLI.'
  }
].each do |attrs|
  prompt = swarm_mode_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for PDMcpthR88U...'

kevin_gemini_video = Video.find_or_initialize_by(youtube_video_id: 'PDMcpthR88U')
kevin_gemini_video.channel ||= kevinstratvert_channel
kevin_gemini_video.category ||= ai_studio_category
kevin_gemini_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  kevin_gemini_result = Youtube::VideoFetcher.call('PDMcpthR88U')
  if kevin_gemini_result.success?
    kevin_gemini_video.apply_youtube_data(kevin_gemini_result.data, overwrite: true)
    kevin_gemini_video.channel ||= kevinstratvert_channel
    kevin_gemini_video.category ||= ai_studio_category
    kevin_gemini_video.save!
    puts "Synced Video live from YouTube: #{kevin_gemini_video.title} (#{kevin_gemini_video.formatted_duration}, #{kevin_gemini_video.view_count} views)"
  else
    kevin_gemini_video.title = kevin_gemini_video.title.presence || 'How to Use Google Gemini Al (Full Tutorial)'
    kevin_gemini_video.url = kevin_gemini_video.url.presence || 'https://www.youtube.com/watch?v=PDMcpthR88U'
    kevin_gemini_video.duration_seconds ||= 603
    kevin_gemini_video.save!
  end
else
  kevin_gemini_video.title = kevin_gemini_video.title.presence || 'How to Use Google Gemini Al (Full Tutorial)'
  kevin_gemini_video.url = kevin_gemini_video.url.presence || 'https://www.youtube.com/watch?v=PDMcpthR88U'
  kevin_gemini_video.duration_seconds ||= 603
  kevin_gemini_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Write a Product Launch Email',
    timestamp_seconds: 46,
    content: 'Write an email announcing our new Oatmeal Raisin Cookie. Keep it friendly and exciting.',
    notes: 'Basic Gemini prompt. Because Gemini is connected to Gmail, it can prepare the draft directly as an email with recipient/subject/body. Review and edit before sending; refine with follow-ups like "make it shorter," "change the tone," or "adjust the format." You do not need a perfect prompt — start simple and refine.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Canvas: Write a Short Blog Post',
    timestamp_seconds: 129,
    content: 'Write a short blog post announcing our new Oatmeal Raisin cookie.',
    notes: 'Open a new chat, click the plus icon, select Canvas, then send this. Canvas is a side-by-side workspace: edit the document on the right, chat/prompt on the left. You can revert versions, change length/tone, or highlight a section and ask Gemini to rewrite it.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Canvas: Call Out Organic Ingredients',
    timestamp_seconds: 155,
    content: 'Make sure to call out that we only use organic ingredients.',
    notes: 'Canvas follow-up that highlights the changes it makes. It added "100% certified organic" and an organic bullet point. This shows iterative refinement in one place instead of copy-pasting between tools.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Canvas: Rewrite the Intro to Be Playful',
    timestamp_seconds: 199,
    content: 'Rewrite this intro to be a little bit more playful.',
    notes: 'Highlight the intro in Canvas, choose Ask Gemini, and request the rewrite. It rewrites only that selected section. (Exact wording is paraphrased from the demo.)'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Analyze an Uploaded Sales Spreadsheet',
    timestamp_seconds: 241,
    content: 'What do Oatmeal Raisin cookie sales look like?',
    notes: 'Drag and drop a spreadsheet (or upload from the plus icon / Google Drive) then ask. Gemini analyzes the data and generates a visual; in the demo it found about 570 cookies sold and a steadily increasing trend.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Ask Calendar When a Meeting Is',
    timestamp_seconds: 287,
    content: 'When is my meeting with Patti to check on the sales for the Oatmeal Raisin cookies?',
    notes: 'Type @ in the prompt box, choose Google Calendar, then ask. Gemini finds the event and returns the scheduled time without digging through the calendar. The @ menu also exposes Keep, Gmail and other connected apps.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Gmail: Draft a Message to Patti',
    timestamp_seconds: 328,
    content: 'Write a message to Patti letting her know about the Oatmeal Raisin cookie sales.',
    notes: 'Gemini inside Gmail: type a forward slash or click the Gemini icon, enter the prompt, click Create, review, then Insert into the message. A separate Kevin Stratvert video covers the rest of Gmail\'s AI features.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Docs: Write a Launch Newsletter',
    timestamp_seconds: 358,
    content: 'Write a newsletter announcing the new Kevin Cookie Company Oatmeal Raisin cookies.',
    notes: 'Gemini built into Google Docs. It generates a first draft in seconds; you can also highlight text and ask it to refine, rewrite or shorten.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Generate a Product Image',
    timestamp_seconds: 407,
    content: 'Create an image of a plate of oatmeal raisin cookies on a wooden table with warm lighting and a cozy bakery feel.',
    notes: 'Image generation in the main Gemini app. Gemini returned a bakery-style cookie image. The plus menu also exposes video generation, and More tools includes music generation.'
  },
  {
    position: 10,
    prompt_type: 'text',
    title: 'Refine the Image: Swap Coffee for Milk',
    timestamp_seconds: 423,
    content: 'Swap the coffee cup for a glass of milk.',
    notes: 'Image refinement follow-up. The first generation included a coffee cup; this edit replaced it with milk while keeping the rest of the scene. (Exact wording paraphrased from "let\'s see if we could swap that out for a glass of milk.")'
  },
  {
    position: 11,
    prompt_type: 'text',
    title: 'Notebook: Ask Across Connected Sources',
    timestamp_seconds: 540,
    content: 'How many cookies did we sell?',
    notes: 'In a Gemini notebook, ask across all connected sources and chats. It answered 570 units, matching the earlier spreadsheet analysis. NotebookLM (linked at the top of the notebook) adds audio overview, slide deck, video overview, mind map and more.'
  }
].each do |attrs|
  prompt = kevin_gemini_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for mV50FBGh4jY...'

nerdup_video = Video.find_or_initialize_by(youtube_video_id: 'mV50FBGh4jY')
nerdup_video.channel ||= nerdup_channel
nerdup_video.category ||= antigravity_category
nerdup_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  nerdup_result = Youtube::VideoFetcher.call('mV50FBGh4jY')
  if nerdup_result.success?
    nerdup_video.apply_youtube_data(nerdup_result.data, overwrite: true)
    nerdup_video.channel ||= nerdup_channel
    nerdup_video.category ||= antigravity_category
    nerdup_video.save!
    puts "Synced Video live from YouTube: #{nerdup_video.title} (#{nerdup_video.formatted_duration}, #{nerdup_video.view_count} views)"
  else
    nerdup_video.title = nerdup_video.title.presence || 'Google Antigravity on Your Phone Changes Everything'
    nerdup_video.url = nerdup_video.url.presence || 'https://www.youtube.com/watch?v=mV50FBGh4jY'
    nerdup_video.duration_seconds ||= 1627
    nerdup_video.save!
  end
else
  nerdup_video.title = nerdup_video.title.presence || 'Google Antigravity on Your Phone Changes Everything'
  nerdup_video.url = nerdup_video.url.presence || 'https://www.youtube.com/watch?v=mV50FBGh4jY'
  nerdup_video.duration_seconds ||= 1627
  nerdup_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Build a People Notes + Reminders App (Phone Only)',
    timestamp_seconds: 625,
    content: <<~TEXT.strip,
      Create an app where I can add notes about people I meet, set reminders about them, track their anniversaries and birthdays, and separate them by professional or personal life.
    TEXT
    notes: 'Built entirely from a phone via Remote Agents, using Gemini 4 Neon. The creator recommends Orchestrator mode (Neon plans, Hydrogen executes) for big builds. The app finished in about two minutes on a cloud virtual machine and includes professional/personal separation, profiles, timestamps, follow-ups, instant search/filter, and auto-save; data starts in browser local storage and can be upgraded to a database.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Redesign the UI: Minimal, Bright, Bubbles + Voice',
    timestamp_seconds: 875,
    content: <<~TEXT.strip,
      This app is nice, but I really don't like the UI. It is very cluttered and very dark. Make the UI minimal and bright. Also show people as bubbles — I can click a bubble to see the full details about that person — and let me talk to the app instead of writing everything. The app should be able to fetch the details from what I say to it.
    TEXT
    notes: 'Small design/feature change sent with Gemini 4 Hydrogen on medium (recommended instead of Orchestrator for small fixes). Took about 47 seconds. The video advises keeping big planning on Neon/Orchestrator and using Hydrogen for quick UI changes and bug fixes.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Add Person Profiles with Multiple Attached Notes',
    timestamp_seconds: 1030,
    content: <<~TEXT.strip,
      I can add a note but I can't see the person's details. I want one person to have multiple notes attached, plus editable person details like birthday, email, and website. Create a person profile and attach notes to it.
    TEXT
    notes: 'Feature iteration with Hydrogen (about 52 seconds in the demo). Adds a full person profile with editable generic details and multiple notes per person, while keeping quick note capture and voice input.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Build a Barber Shop Website from Your Phone',
    timestamp_seconds: 1245,
    content: <<~TEXT.strip,
      Create a website for a barber shop in my area. Make sure it has all the required features for a barbershop — timings, rates, a contact form, and a call icon. Make sure you take inspiration from the best barbershop websites.
    TEXT
    notes: 'Bonus project: a new Remote Agent project named "barber shop", Gemini 4 Neon medium. It generated index.html, style.css and javascript.js plus images in about six minutes, using Gemini 3.1 Flash image generation. Turbo permission was used in the demo because files were backed up; choose permission mode carefully.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Fix Broken Website Images (Short Prompt)',
    timestamp_seconds: 1446,
    content: 'Images not working.',
    notes: 'Deliberately terse bug report. The creator explains that "please fix this" wastes tokens; just state the problem. Switch to Gemini 4 Hydrogen on medium for small fixes. It fixed the missing images in about 30 seconds.'
  }
].each do |attrs|
  prompt = nerdup_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for XVoaUWjGDyo...'

nerdup_ag_video = Video.find_or_initialize_by(youtube_video_id: 'XVoaUWjGDyo')
nerdup_ag_video.channel ||= nerdup_channel
nerdup_ag_video.category ||= antigravity_category
nerdup_ag_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  nerdup_ag_result = Youtube::VideoFetcher.call('XVoaUWjGDyo')
  if nerdup_ag_result.success?
    nerdup_ag_video.apply_youtube_data(nerdup_ag_result.data, overwrite: true)
    nerdup_ag_video.channel ||= nerdup_channel
    nerdup_ag_video.category ||= antigravity_category
    nerdup_ag_video.save!
    puts "Synced Video live from YouTube: #{nerdup_ag_video.title} (#{nerdup_ag_video.formatted_duration}, #{nerdup_ag_video.view_count} views)"
  else
    nerdup_ag_video.title = nerdup_ag_video.title.presence || 'How to Use Google Antigravity Better Than 99% of People (Full Tutorial)'
    nerdup_ag_video.url = nerdup_ag_video.url.presence || 'https://www.youtube.com/watch?v=XVoaUWjGDyo'
    nerdup_ag_video.duration_seconds ||= 2065
    nerdup_ag_video.save!
  end
else
  nerdup_ag_video.title = nerdup_ag_video.title.presence || 'How to Use Google Antigravity Better Than 99% of People (Full Tutorial)'
  nerdup_ag_video.url = nerdup_ag_video.url.presence || 'https://www.youtube.com/watch?v=XVoaUWjGDyo'
  nerdup_ag_video.duration_seconds ||= 2065
  nerdup_ag_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Build a One-Page Wedding Website (Voice Prompt)',
    timestamp_seconds: 565,
    content: <<~TEXT.strip,
      Create a wedding website for my clients. Keep all the required features. Make sure the website is a one-page website and it contains all the important information for guests. It should have an RSVP section, a map, and any other guidance a wedding needs.
    TEXT
    notes: 'Voice-dumped prompt in a new project. The creator recommends Orchestrator mode (or Hydrogen on the free plan). It finished in about three minutes, generating index.html, style.css, JS files and three wedding images, with sub-agents for assets, HTML/CSS/JS, and verifying images/links/syntax.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Debug Broken Images in the Generated Site',
    timestamp_seconds: 780,
    content: 'I opened the website inside Firefox, but I cannot see the images. The website looks broken.',
    notes: 'Simple bug report — state the problem and context, nothing more. Switch to Gemini 4 Hydrogen on medium for bug fixes instead of Orchestrator/Neon/Carbon. Antigravity then tests the site in its own browser and fixes the issue.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Redesign Colors for High Contrast',
    timestamp_seconds: 1091,
    content: <<~TEXT.strip,
      I don't like too much green color. There's less contrast on the website. I want it to be high contrast, and I prefer navy blue and red (or bordeaux wine) colors.
    TEXT
    notes: 'Small design change sent with Gemini 4 Hydrogen; took about 58 seconds. The video repeats: use Hydrogen for small tasks/bug fixes after the initial planning is done, and keep the bigger model for complex planning.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Build an Anti-Procrastination App (Voice Prompt)',
    timestamp_seconds: 1205,
    content: <<~TEXT.strip,
      Create a very simple, minimal app that helps me get things done — I procrastinate a lot. I want to talk to the app and record tasks that have been pending for a long time. It should send reminders or show me which tasks are pending, show how much time each will take, and motivate me to get them done. Research the details and create an app that helps me overcome procrastination.
    TEXT
    notes: 'Second project, "procrastination killer". The creator used Orchestrator with Gemini 4 Carbon medium to try the newest model; it took 7-8 minutes and tested itself in the browser. The app is called Unstuck (light/dark mode, check-in interval, voice notes, reminders, estimated time, micro-steps).'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Upgrade the App with a Free Local AI Model',
    timestamp_seconds: 1490,
    content: <<~TEXT.strip,
      I like the app, but when I say something it doesn't create titles/names for the task and just shows generic text. I want you to use a free AI model that processes the task I provide and gives me steps and the time to finish. Tell me which free model you want to implement, then implement that logic. Whenever I add a new task, show me how much time it will take and present the information nicely, not generically.
    TEXT
    notes: 'Leads to installing a free local model (Qwen 2.5, quantized ~3 GB) plus Whisper for voice, so there are no API keys or monthly bills. The video warns to check what AI installs on your computer, that you are aware of the software/API access, and how much RAM/disk it uses.'
  }
].each do |attrs|
  prompt = nerdup_ag_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for _FGrUBi7Zno...'

iman_gemini_video = Video.find_or_initialize_by(youtube_video_id: '_FGrUBi7Zno')
iman_gemini_video.channel ||= imangadzhi_channel
iman_gemini_video.category ||= ai_studio_category
iman_gemini_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  iman_gemini_result = Youtube::VideoFetcher.call('_FGrUBi7Zno')
  if iman_gemini_result.success?
    iman_gemini_video.apply_youtube_data(iman_gemini_result.data, overwrite: true)
    iman_gemini_video.channel ||= imangadzhi_channel
    iman_gemini_video.category ||= ai_studio_category
    iman_gemini_video.save!
    puts "Synced Video live from YouTube: #{iman_gemini_video.title} (#{iman_gemini_video.formatted_duration}, #{iman_gemini_video.view_count} views)"
  else
    iman_gemini_video.title = iman_gemini_video.title.presence || "You're Not Late (Yet): Learn 98% of Gemini in Under 26 Minutes"
    iman_gemini_video.url = iman_gemini_video.url.presence || 'https://www.youtube.com/watch?v=_FGrUBi7Zno'
    iman_gemini_video.duration_seconds ||= 1425
    iman_gemini_video.save!
  end
else
  iman_gemini_video.title = iman_gemini_video.title.presence || "You're Not Late (Yet): Learn 98% of Gemini in Under 26 Minutes"
  iman_gemini_video.url = iman_gemini_video.url.presence || 'https://www.youtube.com/watch?v=_FGrUBi7Zno'
  iman_gemini_video.duration_seconds ||= 1425
  iman_gemini_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Personal Intelligence Instructions: Be Direct, Don\'t Be a Yes Man',
    timestamp_seconds: 171,
    content: <<~TEXT.strip,
      Keep answers short and straight to the point. Don't be a yes man. If an idea is weak, tell me it's weak, and tell me why.
    TEXT
    notes: 'Set in Settings > Personal Intelligence > Instructions, after connecting Google apps. The video\'s point: context is everything, so telling Gemini how you work (short answers, push back on weak ideas) pays off more than any single prompt.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Canvas: Build an Interactive Quiz from a Chapter',
    timestamp_seconds: 848,
    content: 'Build me a 10-question interactive quiz from this chapter.',
    notes: 'Reconstructed. Upload a chapter or document into Canvas, then ask for a quiz; it generates an interactive quiz that tells you right away if an answer is wrong. Canvas keeps the document on the right and chat on the left so changes update in place.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Canvas: Build a Simple Workout Tracker App',
    timestamp_seconds: 881,
    content: 'Build a simple app to track my workouts.',
    notes: 'Reconstructed. Give a few details about what you want, then refine in Canvas. The point of building it yourself instead of downloading an app is that it can match exactly how you work.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Chrome: Compare Several Open Tabs at Once',
    timestamp_seconds: 964,
    content: 'Compare these five hotel tabs on price, reviews, and distance to the beach, and tell me which one fits what I am after.',
    notes: 'Reconstructed. In Chrome, click Ask Gemini, then type @ and select the tabs so it can read all of them at once instead of you clicking back and forth. Works only in Chrome.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Gmail: Summarize a Long Thread',
    timestamp_seconds: 1045,
    content: "Summarize this email thread and tell me what was agreed and what's on me to do.",
    notes: 'Reconstructed. Gemini is built into Gmail/Docs/Sheets; in a long thread, ask it to summarize the decision and your action items without leaving the compose window.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Spark: Nightly Inbox Summary in a Google Doc',
    timestamp_seconds: 1164,
    content: <<~TEXT.strip,
      Every night, go through my inbox and create a summary in a Google Doc of what came in, so I can see what's priority in the morning.
    TEXT
    notes: 'Reconstructed. Spark is the Google equivalent of an autonomous assistant: connect calendar/apps first. Other examples from the video: give it this week\'s full task list and ask it to prioritize and block time; clean up hundreds of emails; sort/categorize a messy desktop (move sensitive banking/medical files somewhere safe first).'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Deep Research: Have Gemini Interview You First',
    timestamp_seconds: 1276,
    content: <<~TEXT.strip,
      I'm trying to [describe your goal]. Ask me as many questions as you need before you go anywhere near the actual research.
    TEXT
    notes: 'Reconstructed. Build the research prompt with Gemini before running Deep Research: give context and make it interview you first. The output is noticeably better and avoids wasting usage on a vague report. Pair the finished report with NotebookLM audio overview (deep dive/brief/critique/debate) for a podcast-style summary.'
  }
].each do |attrs|
  prompt = iman_gemini_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for Sb5IzEUFqso...'

evan_ag_video = Video.find_or_initialize_by(youtube_video_id: 'Sb5IzEUFqso')
evan_ag_video.channel ||= evanburger_channel
evan_ag_video.category ||= antigravity_category
evan_ag_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  evan_ag_result = Youtube::VideoFetcher.call('Sb5IzEUFqso')
  if evan_ag_result.success?
    evan_ag_video.apply_youtube_data(evan_ag_result.data, overwrite: true)
    evan_ag_video.channel ||= evanburger_channel
    evan_ag_video.category ||= antigravity_category
    evan_ag_video.save!
    puts "Synced Video live from YouTube: #{evan_ag_video.title} (#{evan_ag_video.formatted_duration}, #{evan_ag_video.view_count} views)"
  else
    evan_ag_video.title = evan_ag_video.title.presence || 'Google Antigravity Just Dropped 10 MASSIVE Features (Master in 9 mins)'
    evan_ag_video.url = evan_ag_video.url.presence || 'https://www.youtube.com/watch?v=Sb5IzEUFqso'
    evan_ag_video.duration_seconds ||= 567
    evan_ag_video.save!
  end
else
  evan_ag_video.title = evan_ag_video.title.presence || 'Google Antigravity Just Dropped 10 MASSIVE Features (Master in 9 mins)'
  evan_ag_video.url = evan_ag_video.url.presence || 'https://www.youtube.com/watch?v=Sb5IzEUFqso'
  evan_ag_video.duration_seconds ||= 567
  evan_ag_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: '/swarm: Launch a Team of AI Workers',
    timestamp_seconds: 34,
    content: '/swarm',
    notes: 'Feature 1. Spins up separate workers that split a big job and run in parallel: one researches, another builds/drafts files, a third reviews, plus an independent fact-checker. They coordinate on a Slack-like live board with live checklists. Workers waiting for their turn burn zero extra usage, but still skip Swarm for tiny tasks and save it for big multi-step jobs where accuracy matters.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: '/grill-me: Have AI Interview You First',
    timestamp_seconds: 125,
    content: 'Ask me five questions before starting.',
    notes: 'Feature 3. Type /grill-me then this line; it pops clickable multiple-choice cards to lock down style, layout and requirements. Answering five quick questions in ~20 seconds makes version one come out the way you envisioned instead of you spending 20 minutes fixing a vague prompt.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: '/btw: Multi-Turn Side Chat',
    timestamp_seconds: 151,
    content: '/btw',
    notes: 'Slash "by the way" opens a side tab so a quick question does not interrupt a long build. Google upgraded it in November so side chats can run multiple turns on their own.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: '/browser: Let AI Browse and Test Its Own Build',
    timestamp_seconds: 227,
    content: '/browser',
    notes: 'Feature 6. Opens Antigravity\'s own browser beside the chat to click through websites, do repetitive tasks and research live sites; after it builds a web tool, /browser lets it visually inspect and fix what it created. It hands control back at login screens or risky actions. Out of the box it only controls sites its browser can reach or files on your machine.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Ask for the Top Three Preferred Fixes',
    timestamp_seconds: 285,
    content: 'What are your top three preferred fixes?',
    notes: 'Feature 7 follow-up for custom desktop tools/Chrome extensions: Antigravity prioritizes "working" over "polished," so version one can look basic. Run /grill-me upfront, inspect it yourself, then ask Gemini for its top three preferred fixes — that one follow-up pass makes a huge difference.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Migrate Claude Code / Cursor / Codex Settings',
    timestamp_seconds: 489,
    content: 'Migrate my Claude Code settings into Antigravity.',
    notes: 'The official one-prompt migrator. It scans your old folders without touching a single file and wraps everything into one plugin you can toggle on or off. Also works for Cursor or Codex setups. Before all this, leave permissions on Auto (Turbo skips every safety confirmation), keep thinking at the minimum level needed, and start a fresh chat per task.'
  }
].each do |attrs|
  prompt = evan_ag_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for 4rwvcOu1JxE...'

android_ag_video = Video.find_or_initialize_by(youtube_video_id: '4rwvcOu1JxE')
android_ag_video.channel ||= googleantigravity_channel
android_ag_video.category ||= antigravity_category
android_ag_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  android_ag_result = Youtube::VideoFetcher.call('4rwvcOu1JxE')
  if android_ag_result.success?
    android_ag_video.apply_youtube_data(android_ag_result.data, overwrite: true)
    android_ag_video.channel ||= googleantigravity_channel
    android_ag_video.category ||= antigravity_category
    android_ag_video.save!
    puts "Synced Video live from YouTube: #{android_ag_video.title} (#{android_ag_video.formatted_duration}, #{android_ag_video.view_count} views)"
  else
    android_ag_video.title = android_ag_video.title.presence || 'How to Build an Android App on Antigravity'
    android_ag_video.url = android_ag_video.url.presence || 'https://www.youtube.com/watch?v=4rwvcOu1JxE'
    android_ag_video.duration_seconds ||= 294
    android_ag_video.save!
  end
else
  android_ag_video.title = android_ag_video.title.presence || 'How to Build an Android App on Antigravity'
  android_ag_video.url = android_ag_video.url.presence || 'https://www.youtube.com/watch?v=4rwvcOu1JxE'
  android_ag_video.duration_seconds ||= 294
  android_ag_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Stitch: Describe the Android App Idea',
    timestamp_seconds: 44,
    content: 'A music theory learning application where the user learns notes, scales, and chords.',
    notes: 'Entered in Google Stitch to generate the mobile screens. Stitch asks you to confirm which screens to build (the demo proceeds with the first four mobile screens), then renders each screen and its elements. You can start in Stitch or start in Antigravity and bring screens in later.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Set Up the Stitch MCP Server',
    timestamp_seconds: 93,
    content: 'Set up the Stitch MCP server.',
    notes: 'In Stitch select the four screens, click Export > MCP > Set up MCP, choose Antigravity from the drop-down and copy the prompt into the Antigravity agent. The agent adds the Stitch MCP server to the global MCP registry so the conversation can call the Stitch MCP tools.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Build the Native Android App from the Screens',
    timestamp_seconds: 155,
    content: 'Build an Android application using these screens, and run it on the emulator.',
    notes: 'First install the Build with Google Android plugin: Project settings > Customizations > Build with Google > Android > Download. This downloads the skills that teach the agent to call the Android CLI and where to debug. Then paste the prompt copied from Stitch (which pulls the screens via MCP), add this line at the bottom and send. It launches the Android emulator and builds real Jetpack Compose views.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Use Native Views Instead of a Web View',
    timestamp_seconds: 185,
    content: 'Use native views instead of a web view.',
    notes: 'Steering prompt used while the agent builds, so the screens become native Jetpack Compose components rather than a web view wrapper. The agent then verifies by taking screenshots and sending tap commands to the emulator tabs.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Run the App on a Connected Real Device',
    timestamp_seconds: 248,
    content: 'Run the application on the connected real device.',
    notes: 'Plug in your phone and enable USB debugging when prompted, then ask the agent to run on the real device. The same app can then be tapped through just like in the emulator.'
  }
].each do |attrs|
  prompt = android_ag_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for nIouQrYW6RA...'

doc_ag_video = Video.find_or_initialize_by(youtube_video_id: 'nIouQrYW6RA')
doc_ag_video.channel ||= ranasvfx_channel
doc_ag_video.category ||= antigravity_category
doc_ag_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  doc_ag_result = Youtube::VideoFetcher.call('nIouQrYW6RA')
  if doc_ag_result.success?
    doc_ag_video.apply_youtube_data(doc_ag_result.data, overwrite: true)
    doc_ag_video.channel ||= ranasvfx_channel
    doc_ag_video.category ||= antigravity_category
    doc_ag_video.save!
    puts "Synced Video live from YouTube: #{doc_ag_video.title} (#{doc_ag_video.formatted_duration}, #{doc_ag_video.view_count} views)"
  else
    doc_ag_video.title = doc_ag_video.title.presence || 'I Make Viral Documentary Videos for FREE with Google Antigravity (FREE PLUGIN)'
    doc_ag_video.url = doc_ag_video.url.presence || 'https://www.youtube.com/watch?v=nIouQrYW6RA'
    doc_ag_video.duration_seconds ||= 508
    doc_ag_video.save!
  end
else
  doc_ag_video.title = doc_ag_video.title.presence || 'I Make Viral Documentary Videos for FREE with Google Antigravity (FREE PLUGIN)'
  doc_ag_video.url = doc_ag_video.url.presence || 'https://www.youtube.com/watch?v=nIouQrYW6RA'
  doc_ag_video.duration_seconds ||= 508
  doc_ag_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Master Prompt: Load Documentary Plugin & Start Stage 1',
    timestamp_seconds: 165,
    content: <<~TEXT.strip,
      Attached is my Documentary Videos studio by RANAsVFX.zip. Do the following, in this order, without asking me anything until step 5:

      1. Unzip it into the working directory. Read, in full: MASTER-PROMPT.md, CLAUDE.md, START-HERE.md, every .claude/skills/*/SKILL.md, and 02-videos/_ledger.md. MASTER-PROMPT.md is your contract for this whole project. Follow it exactly.

      2. Run the one-command setup from the pack root: bash 00-setup/setup.sh
         If any step fails, fix it yourself (follow the Troubleshooting section) and run setup again until it prints "SETUP OK". Do not stop to ask me about installation problems.

      3. Verify it yourself:
         - open 99-exports/selftest.jpg and look at it (fonts, desk texture, print, typewriter label and icons must be visible);
         - read ENV-REPORT.md (cores, GPU, render speed);
         - confirm that web search works by running one quick search.

      4. Create the project status file 02-videos/STATUS.md (current stage = Stage 1).

      5. Reply to me in ONE short message:
         a) "✅ Fully ready": list what was installed, the self-test result, the render speed, the estimated render time for a 10-minute video, whether web search works, and any limitation you found (one line each).
         b) Then go straight to STAGE 1: give me 10 video topic ideas for this niche (crime stories, real incidents, British Raj / colonial history, the 70s-80s-90s, how wars started, spies, heists, assassinations, mysteries), using the exact format from MASTER-PROMPT Stage 1. Check the ledger and do not repeat any topic already made.
         c) End with: "👉 Reply with a topic number (or write your own topic) and I will start the research."

      From then on, follow the stage gate strictly: exactly ONE stage per reply, save its output, then STOP and wait for my "next", my choice, or my changes. Never skip ahead, never combine stages, and never start building the video until I write "start". Always reply in the same language I write in, short and direct.
    TEXT
    notes: 'Download "Documentary Videos studio by RANAsVFX.zip" and "Extraction Master Prompt.docx" from Google Drive (https://drive.google.com/drive/folders/1RESireyNOXFUHW-2Nvd0Gro1PzqdONWg?usp=sharing). Open a new Antigravity project folder, select Gemini 4 Hydrogen, Thinking Level: Extra High, and Local Permission: Auto, attach the plugin ZIP, and paste this Master Prompt.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Stage 1: Select Documentary Topic (Lahore 1928)',
    timestamp_seconds: 262,
    content: "The Bullet in Lahore That Shook the Raj (How did a 21-year-old revolutionary avenge Lala Lajpat Rai and slip out of British Lahore?) | 1928, British Raj | Mistaken-identity assassination of officer Saunders, a train escape in disguise, and the trial that electrified India's independence movement | map-friendly? yes",
    notes: 'Copies Topic #1 from Stage 1 (or reply with a topic number 1-10 or your own custom topic) to trigger Stage 2 deep historical research.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Stage 2 → Stage 3: Advance to Video Length Menu',
    timestamp_seconds: 290,
    content: 'next',
    notes: 'Sent after reviewing the Stage 2 research summary, dated timeline, disputed facts, and verified sources to open the Stage 3 length menu.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Stage 3: Choose Video Length (2 Minutes)',
    timestamp_seconds: 302,
    content: '1',
    notes: 'Selects option 1 (2 min, ~300 words) from the 8-option length menu (2 min to 20 min) to advance to Stage 4 scriptwriting.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Stage 4 → Stage 5: Advance to Shot & Asset Checklist',
    timestamp_seconds: 351,
    content: 'next',
    notes: 'First copy script_spoken.txt into ElevenLabs (calm, serious documentary narrator, no background music) and export the voiceover MP3/WAV, then send "next" to generate the Stage 5 asset checklist.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Stage 5 AI Image Prompt #1: 01_police_gate.jpg (Police HQ Gate)',
    timestamp_seconds: 387,
    content: 'Authentic 1920s black-and-white press photograph of a British colonial brick police headquarters entrance gate in northern India at late afternoon dusk, iron wrought gate ajar, vintage 1920s motorcycle parked near the stone curb, empty dusty street, dramatic long shadows, grainy silver halide film stock, soft focus, slight film scratches, documentary realism, natural overcast light, no people, no text, no watermark, 3:2 aspect ratio',
    notes: 'Generated in Google Gemini (Nano Banana) or ChatGPT alongside downloading the 6 real archival photos from Wikimedia Commons / National Archives. Rename output to 01_police_gate.jpg.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Stage 5 AI Image Prompt #2: 07_steam_train.jpg (Colonial Railway Platform)',
    timestamp_seconds: 387,
    content: 'Authentic 1920s black-and-white press photograph of a British India colonial railway station platform at dusk, vintage black steam locomotive billowing white steam, warm iron platform lanterns glowing in mist, wet stone platform, empty benches, grainy film stock, soft focus, subtle scratches and dust, documentary realism, no identifiable faces, no modern objects, no text, no watermark, 3:2 aspect ratio',
    notes: 'Generated in Google Gemini (Nano Banana) or ChatGPT for the escape scene. Rename output to 07_steam_train.jpg, then zip all 8 images together.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Stage 5 → Stage 6: Advance to Collect Material',
    timestamp_seconds: 442,
    content: 'next',
    notes: 'After downloading the 6 archival photos, generating the 2 AI images, renaming all 8 files, and compressing them into a single ZIP file, send "next" to enter Stage 6 (Collect Material).'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Stage 6 → Stage 7: Attach Assets ZIP + Voiceover & Render Video',
    timestamp_seconds: 463,
    content: 'start',
    notes: 'Drag and drop the 8-image ZIP file and the ElevenLabs voiceover MP3/WAV into the Antigravity chat, then send "start" to run Stage 7 (Remotion frame-by-frame build and final MP4 render in 99-exports/).'
  }
].each do |attrs|
  prompt = doc_ag_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for KwJ4LEbfRgg...'

alexfinn_ag_video = Video.find_or_initialize_by(youtube_video_id: 'KwJ4LEbfRgg')
alexfinn_ag_video.channel ||= alexfinn_channel
alexfinn_ag_video.category ||= antigravity_category
alexfinn_ag_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  alexfinn_ag_result = Youtube::VideoFetcher.call('KwJ4LEbfRgg')
  if alexfinn_ag_result.success?
    alexfinn_ag_video.apply_youtube_data(alexfinn_ag_result.data, overwrite: true)
    alexfinn_ag_video.channel ||= alexfinn_channel
    alexfinn_ag_video.category ||= antigravity_category
    alexfinn_ag_video.save!
    puts "Synced Video live from YouTube: #{alexfinn_ag_video.title} (#{alexfinn_ag_video.formatted_duration}, #{alexfinn_ag_video.view_count} views)"
  else
    alexfinn_ag_video.title = alexfinn_ag_video.title.presence || 'Google Antigravity is the most important AI tool to learn right now'
    alexfinn_ag_video.url = alexfinn_ag_video.url.presence || 'https://www.youtube.com/watch?v=KwJ4LEbfRgg'
    alexfinn_ag_video.duration_seconds ||= 854
    alexfinn_ag_video.save!
  end
else
  alexfinn_ag_video.title = alexfinn_ag_video.title.presence || 'Google Antigravity is the most important AI tool to learn right now'
  alexfinn_ag_video.url = alexfinn_ag_video.url.presence || 'https://www.youtube.com/watch?v=KwJ4LEbfRgg'
  alexfinn_ag_video.duration_seconds ||= 854
  alexfinn_ag_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Initial Project Review Prompt',
    timestamp_seconds: 277,
    content: 'take a look at this project and let me know what you think',
    notes: 'Run with Google Gemini 4 Neon (Extra High / High thinking) on an existing project built by another model (such as Claude or ChatGPT) to get fresh perspectives and suggested next priorities.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Favorite Prompt: 100x More Ambitious Vision & Roadmap',
    timestamp_seconds: 350,
    content: "Based on what you've seen, what is a vision/roadmap we can build that makes this project 100x more ambitious",
    notes: 'Alex Finn\'s favorite prompt for drawing novel, high-ambition roadmap and feature ideas out of Gemini 4 Neon in Antigravity.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Agent Swarm Prompt: Research Competitor Harnesses (/swarm)',
    timestamp_seconds: 475,
    content: '/swarm check out all the other harnesses out there and figure out what is the most ambitious features we could add to this harness',
    notes: 'Spawns an orchestrator agent and multiple parallel sub-agents (local-apps, agent-harnesses, codebase, monitor) in the Swarm UI to research and compare solutions for complex architecture problems.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Planning Interview Slash Command (/grill-me)',
    timestamp_seconds: 590,
    content: '/grill-me',
    notes: 'Interviews you with 15-20 targeted planning questions (each with a pre-selected recommended answer) based on the active conversation to surface unknown unknowns and build a thorough implementation plan.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: "Install Google's Official Deep Research Skill (demolab)",
    timestamp_seconds: 731,
    content: 'https://github.com/google-gemini/demolab find the deep research skill here and use it for me',
    notes: 'Give Antigravity the official google-gemini/demolab GitHub repository link so it locates and applies Google\'s deep-research skill for comprehensive research tasks.'
  }
].each do |attrs|
  prompt = alexfinn_ag_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for Phhp1fosMuY...'

motion_recreate_video = Video.find_or_initialize_by(youtube_video_id: 'Phhp1fosMuY')
motion_recreate_video.channel ||= tooldrop_channel
motion_recreate_video.category ||= ai_studio_category
motion_recreate_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  motion_recreate_result = Youtube::VideoFetcher.call('Phhp1fosMuY')
  if motion_recreate_result.success?
    motion_recreate_video.apply_youtube_data(motion_recreate_result.data, overwrite: true)
    motion_recreate_video.channel ||= tooldrop_channel
    motion_recreate_video.category ||= ai_studio_category
    motion_recreate_video.save!
    puts "Synced Video live from YouTube: #{motion_recreate_video.title} (#{motion_recreate_video.formatted_duration}, #{motion_recreate_video.view_count} views)"
  else
    motion_recreate_video.title = motion_recreate_video.title.presence || 'Gemini Skills: I Rebuilt Any Motion Graphic in My Own Style (FREE)'
    motion_recreate_video.url = motion_recreate_video.url.presence || 'https://www.youtube.com/watch?v=Phhp1fosMuY'
    motion_recreate_video.duration_seconds ||= 516
    motion_recreate_video.save!
  end
else
  motion_recreate_video.title = motion_recreate_video.title.presence || 'Gemini Skills: I Rebuilt Any Motion Graphic in My Own Style (FREE)'
  motion_recreate_video.url = motion_recreate_video.url.presence || 'https://www.youtube.com/watch?v=Phhp1fosMuY'
  motion_recreate_video.duration_seconds ||= 516
  motion_recreate_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Step 1: Decode Reference Motion Graphic into Style File (Gemini)',
    timestamp_seconds: 50,
    content: <<~TEXT.strip,
      You are a motion-design analyst. I attached a short motion-graphics clip.

      Your output will be saved as a "style file". Later, an AI coding agent will
      recreate this style in Remotion (React) from your file alone, with different
      text and colours, without seeing the video. Precision matters.

      HOW TO WATCH (do this before writing)
      Pass 1: list every scene and the exact text shown, with start and end times in
      seconds (1 decimal).
      Pass 2: for every element, compare how it looks at the START, the MIDDLE and
      the END of its time on screen. Note any change in size, position, blur,
      brightness or colour. Models often miss these, so look for them on purpose:
      - an element that gets bigger or smaller while it is "holding" still
      - an element that starts larger, overshoots, or pops bigger than its final size
      - slow sideways or up/down drift during entrance or exit
      - a whole group of lines scaling down together to make room for something else
      - a light glow or gradient on the top or bottom edge of the frame
      - small UI elements (counters, labels, icons) that change at scene cuts

      RULES
      1. Describe only what you can see. If you cannot tell, write "unknown". Never
         invent elements or effects.
      2. Mark every estimated number with "~". You cannot measure pixels exactly, so
         give sizes as % of frame width or height, and scale changes as ratios
         (for example "~1.0 to ~0.5").
      3. Time in seconds with 1 decimal. Do not give frame numbers.
      4. If words or letters appear one after another, say so, and estimate the
         delay between them.
      5. Keep each scene compact (about 8 lines). No filler sentences.
      6. Background and sound will be RECREATED from scratch in code, not copied.
         Describe them so a coder can rebuild them. Never name songs, artists,
         sound libraries, voices or watermarks.

      OUTPUT: one Markdown document with exactly these sections, in this order.

      ## 0. Front matter
      style_name (short, kebab-case) | one-line description | mood (3 words) |
      resolution | duration (s) | number of scenes |
      main text style (font guess, weight, case) | tags (8 to 12 lowercase words)

      ## 1. Look and feel
      - Palette: background colour, glow colours (top and bottom), text colours
        (hex ~), any text gradient (start and end colours, direction).
      - Typography: closest font family and weight, letter spacing (~), case,
        text glow or shadow (~).
      - Pacing and rhythm in two sentences.

      ## 2. What makes it look good
      5 to 8 short bullets, in words, about the FEEL of this style, so a designer
      can recreate it and not only its numbers:
      - how the motion feels (e.g. snappy springs with a small overshoot, or slow
        and floaty)
      - spacing and composition (e.g. lots of empty space, one idea per screen)
      - colour rhythm (e.g. one strong colour alternating with white)
      - depth and finish (e.g. soft wide shadows, glow only on key words, grain)
      - what this style never does (e.g. no linear moves, never more than 5 words)

      ## 3. Background
      Describe it so it can be rebuilt in code: base colour, gradients (type,
      colours, position), glows, vignette, texture or noise, particles (count ~,
      size, speed, direction), and any movement over time (drift, pulse, colour
      shift). Write "static" if nothing moves.

      ## 4. Persistent layers
      Elements that stay on screen most of the time (counters, icons, progress
      bars): what it is | position (%) | size (%) |
      how it behaves over time | which layer is above which.

      ## 5. Scene table
      # | start-end (s) | exact text | size (% of width) | position (%) |
      entrance (s) | hold (s) | exit (s)

      ## 6. Scene-by-scene spec
      For EACH scene:
      ### Scene N: "<exact text>" (a s to b s)
      - Layout: lines or words, their rough size and position, any gradient.
      - Entrance: which properties animate (opacity, blur, move X/Y, scale, skew,
        mask reveal), FROM -> TO values, duration, easing name (~).
      - Hold: any scale change or movement while it holds. Give start scale,
        end scale and time range.
      - Exit: same properties as entrance.
      - Remotion hint: interpolate() or spring(), with starting parameters.

      ## 7. Motion vocabulary
      5 to 10 reusable patterns this clip uses. For each: camelCase name |
      plain description | parameters (duration, from -> to, easing) |
      which scenes use it.
      These become library components, so give complete parameters.

      ## 8. Sound design
      - Music: present? mood, energy, tempo (~BPM), instruments in general terms,
        fade-out or hard stop.
      - Sound effects, one line per type: type (whoosh, pop, click, riser, impact,
        glitch, tick...) | when it plays (e.g. at each entrance start, on the
        scale pop) | length (~s) | character (soft/sharp, high/low, airy/punchy) |
        which scenes.
      - If you hear no clear sound effects, write "none". Do not guess.

      ## 9. Rebuild notes
      Layer order, effects that render slowly (blur + glow together), and anything
      you were unsure how to describe.

      ## 10. Confidence
      List the 5 least certain items in this document.
    TEXT
    notes: 'From "Motion Style Decoding Prompt.pdf" in @Tool_Drop_1\'s pinned comment. Upload your trimmed 10-20s reference motion-graphic clip in a new Gemini chat (Gemini 4 Hydrogen or strongest model), wait for upload, and send this prompt.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Step 1b: Convert Decoded Style Output to Markdown File',
    timestamp_seconds: 75,
    content: 'Turn this into a markdown file.',
    notes: 'Preserves headings and list structure without collapsing formatting. Click Export -> .md and save as <style_name>.md alongside your filled-in BRAND_template.md.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Step 2: Plan & Write Build Prompt (@motion-style-recreator)',
    timestamp_seconds: 187,
    content: <<~TEXT.strip,
      Use the motion style recreator skill.

      I attached my style file: <file name>.md
      Recreate this style with my brand (BRAND.md in the skill) and my script below.

      MY SCRIPT
      <paste the voiceover lines for this part. About 20 to 25 words = 10 seconds>

      SETTINGS
      Length: match my script  (or: same as the original / <number> seconds)
      Scenes: your choice  (or: same number as the original / use original scenes 1, 3 and 5)
      Words to highlight: you choose  (or list them, e.g. free, 10 minutes)

      MY IDEAS (optional, or "none")
      <ideas for any scene, for example:
       Scene 1: put "starts" in the pill
       Scene 3: show my three problems as the falling cards
       Everywhere: no cursor>

      STEP 1: PLAN ONLY
      Make a scene plan and STOP. Do not write the Antigravity prompt yet.
      - Show a table: scene | start-end (s) | on-screen text |
        original scene it recreates | what happens on screen (one short line) |
        highlight
      - On-screen text: short phrases from my script, about as many words as the
        original scene had. Do not add claims I did not make.
      - Use my ideas where they fit. If an idea does not fit the style, say why
        and suggest the closest option.
      - Below the table: the original scenes you left out and why, then up to
        3 questions.
      - End with: "Reply APPROVED to build, or tell me what to change."

      STEP 2: BUILD (only after I reply APPROVED)
      Write the full Antigravity prompt in one code block, following the approved
      plan exactly. If I ask for changes instead, update the plan and show it again.
    TEXT
    notes: 'From "Recreate Request Prompt.pdf". First create the Gemini Skill (Customize -> Skills -> Create) by uploading SKILL.md and your filled-in BRAND_template.md (via Add Files -> Upload, not drag-and-drop). Start a new chat, invoke @motion-style-recreator, attach <style_name>.md, and send.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Step 2b: Approve Scene Plan to Generate Antigravity Prompt',
    timestamp_seconds: 274,
    content: 'APPROVED',
    notes: 'After reviewing the scene plan and reading-time checks (requesting any edits in plain English first so you do not waste Antigravity\'s weekly budget), send "APPROVED" so Gemini outputs the complete Remotion build prompt in one code block.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Step 3a: Install Remotion Skills in Google Antigravity',
    timestamp_seconds: 336,
    content: 'install the latest version of the Remotion skills for me',
    notes: 'After installing Google Antigravity and Node.js (nodejs.org), open a new project folder, select Gemini 3.8 Flash (or Hydrogen/Neon), send this prompt, and accept permissions.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Step 3b: Run 10-Second Remotion Smoke Test Before Full Build',
    timestamp_seconds: 357,
    content: 'Build a 10-second test video in Remotion with clean text, a bouncing pill, and four soft pop sound effects, and render it to the out folder.',
    notes: 'Verify Remotion and audio generation work before pasting the full build prompt from Step 2b. Once the test renders cleanly into out/, paste Gemini\'s full build prompt and click Accept when prompted.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Step 4: Compare Recreation Against Original (Google AI Studio)',
    timestamp_seconds: 423,
    content: <<~TEXT.strip,
      I attached two videos.
      Video 1 = ORIGINAL (the reference I want to recreate).
      Video 2 = RECREATION (my version).

      The RECREATION uses different text, colours, fonts, sound effects and music ON
      PURPOSE. Do not report those. Compare only the MOTION and the LAYOUT: what the
      original does that my version does not do the same way.

      HOW TO COMPARE
      Match the scenes in order (scene 1 with scene 1, and so on). For each pair,
      compare:
      - timing: when it appears, how long it stays, when it leaves
      - size and position on screen
      - entrance: fade, blur, slide direction and distance, scale, overshoot, stagger
      - hold: any growing, shrinking or drifting while it stays
      - exit: same things as entrance
      - background: glows, gradients, particles and how they move
      - sound timing only: do sound effects hit at the same moments?
      Look carefully for small differences in scale and movement.

      RULES
      1. Plain English with rough numbers, for example: "In the original the title
         starts about 1.5x bigger and shrinks to normal in about 0.4 s. In mine it
         just fades in."
      2. Only report differences you can clearly see. No guesses.
      3. Most visible differences first. Maximum 8.

      OUTPUT exactly this:

      ## Match score
      x/10, and one sentence on how close it is.

      ## Differences
      1. Scene N | what the original does | what mine does | how to fix it
      (repeat, max 8)

      ## Already matching
      Up to 3 short bullets.

      ## FIX REQUEST
      One block that starts with "FIX REQUEST:" and lists the fixes, numbered,
      one line each, ready to paste into my Gemini skill.
    TEXT
    notes: 'From "Compare Prompt.pdf". In Google AI Studio (aistudio.google.com), upload 1_original.mp4 first and 2_recreation.mp4 second, send this prompt, then copy the FIX REQUEST: block (with any notes like "Keep the slower ending") back into your Gemini skill chat to generate a short change prompt for Antigravity.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Step 4b: Polish Pass Follow-Up Prompt (Antigravity)',
    timestamp_seconds: 448,
    content: 'make it look more premium',
    notes: 'Triggers the skill\'s polish pass: reviews still frames against the creative goal and priorities, then re-renders. Two comparison rounds (stopping at 8/10+) are usually enough.'
  }
].each do |attrs|
  prompt = motion_recreate_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for 2NMlmd1uG1U...'

tasia_ag_video = Video.find_or_initialize_by(youtube_video_id: '2NMlmd1uG1U')
tasia_ag_video.channel ||= tasiacustode_channel
tasia_ag_video.category ||= antigravity_category
tasia_ag_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  tasia_ag_result = Youtube::VideoFetcher.call('2NMlmd1uG1U')
  if tasia_ag_result.success?
    tasia_ag_video.apply_youtube_data(tasia_ag_result.data, overwrite: true)
    tasia_ag_video.channel ||= tasiacustode_channel
    tasia_ag_video.category ||= antigravity_category
    tasia_ag_video.save!
    puts "Synced Video live from YouTube: #{tasia_ag_video.title} (#{tasia_ag_video.formatted_duration}, #{tasia_ag_video.view_count} views)"
  else
    tasia_ag_video.title = tasia_ag_video.title.presence || "Google Antigravity Tutorial | Your Complete Beginner's Guide to Antigravity"
    tasia_ag_video.url = tasia_ag_video.url.presence || 'https://www.youtube.com/watch?v=2NMlmd1uG1U'
    tasia_ag_video.duration_seconds ||= 818
    tasia_ag_video.save!
  end
else
  tasia_ag_video.title = tasia_ag_video.title.presence || "Google Antigravity Tutorial | Your Complete Beginner's Guide to Antigravity"
  tasia_ag_video.url = tasia_ag_video.url.presence || 'https://www.youtube.com/watch?v=2NMlmd1uG1U'
  tasia_ag_video.duration_seconds ||= 818
  tasia_ag_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Antigravity 2.0 Slash Actions (/btw, /goal, /learn)',
    timestamp_seconds: 196,
    content: <<~TEXT.strip,
      /btw <ask a side question without interrupting the main conversation>
      /goal <ensure the agent runs until the specified goal is completely finished>
      /learn <remember fixes and preferences across future sessions>
    TEXT
    notes: 'Shown in the "/" actions menu in Antigravity 2.0 at 3:16-3:33. Also mentions voice-to-text prompting via the microphone icon and attaching media via +.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Build Personal Expense Tracker Web App ("SpendWise")',
    timestamp_seconds: 261,
    content: 'Build a personal expense tracker web application (index.html) with summary metrics, an expenses input form, sample transactions, transaction history and category filters, and local persistence.',
    notes: 'Summarized from the tutorial demo at 4:21-7:21 (pasted off-clipboard into the expense-tracker-demo project folder; Antigravity generated the SpendWise web app in ~3 minutes).'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Follow-Up Iteration: Add Travel & Health Categories',
    timestamp_seconds: 557,
    content: 'Add two additional expense categories: Travel and Health, with icons, expense form options, and filter updates.',
    notes: 'Sent in the same expense-tracker-demo chat at 9:17; refresh index.html in the browser to see the updated categories and filters immediately.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Create Automated Daily Expense Summary & Email Notification',
    timestamp_seconds: 727,
    content: 'Set up an automated daily expense summary and email notification for this expense tracker project.',
    notes: 'Demonstrated both from Left Sidebar -> Automations -> New / Create with a prompt (10:57) and directly from the existing project conversation (12:07), then toggled on in the Automations dashboard.'
  }
].each do |attrs|
  prompt = tasia_ag_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for onpyDXUFFyU...'

stickman_vids_video = Video.find_or_initialize_by(youtube_video_id: 'onpyDXUFFyU')
stickman_vids_video.channel ||= promptblueprint_channel
stickman_vids_video.category ||= antigravity_category
stickman_vids_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  stickman_vids_result = Youtube::VideoFetcher.call('onpyDXUFFyU')
  if stickman_vids_result.success?
    stickman_vids_video.apply_youtube_data(stickman_vids_result.data, overwrite: true)
    stickman_vids_video.channel ||= promptblueprint_channel
    stickman_vids_video.category ||= antigravity_category
    stickman_vids_video.save!
    puts "Synced Video live from YouTube: #{stickman_vids_video.title} (#{stickman_vids_video.formatted_duration}, #{stickman_vids_video.view_count} views)"
  else
    stickman_vids_video.title = stickman_vids_video.title.presence || 'Antigravity + Google Vids = Stickman Animations on Autopilot (FREE)'
    stickman_vids_video.url = stickman_vids_video.url.presence || 'https://www.youtube.com/watch?v=onpyDXUFFyU'
    stickman_vids_video.duration_seconds ||= 487
    stickman_vids_video.save!
  end
else
  stickman_vids_video.title = stickman_vids_video.title.presence || 'Antigravity + Google Vids = Stickman Animations on Autopilot (FREE)'
  stickman_vids_video.url = stickman_vids_video.url.presence || 'https://www.youtube.com/watch?v=onpyDXUFFyU'
  stickman_vids_video.duration_seconds ||= 487
  stickman_vids_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Director Command: Antigravity + Google Vids Stickman Autopilot',
    timestamp_seconds: 177,
    content: <<~TEXT.strip,
      TOPIC: Why were ancient humans so scared of the dark?

      Using the open Google Vids tab in your built-in browser, create and export a complete stickman explainer video on autopilot:
      1. Story structure: Open with the scariest hook moment first (a character alone in a dark forest holding a small torch with glowing eyes watching from the bushes), then flash back in time to show how he got there, build tension through a problem where something goes wrong, and end with a surprising answer.
      2. Character consistency: Use the main character "Kael" and repeat this exact description verbatim in every scene prompt so his face stays identical: "Kael, a round white head, simple dot eyes, messy black hair, and a torn brown tunic".
      3. Generate clips in Google Vids: Click Blank video -> AI video tool -> 1080p (or 720p), landscape (16:9), 5 seconds per clip, 9 scenes total (leaving 1 remake out of 10 monthly free generations). Inspect each generated clip and regenerate if it comes out wrong.
      4. Timeline & voiceover: Place all clips on the timeline in story order, add a title card with the TOPIC question, open the Google Vids voiceover tool, pick a calm storyteller voice, sync every narration sentence with its scene, mute the clip audio, add soft transitions, and download the finished MP4.
    TEXT
    notes: 'Reconstructed from the tutorial walkthrough (2:50-5:28) and Gumroad guide; download the creator\'s original 1-page PDF free at https://promptblueprint.gumroad.com/l/odakcr (enter 0 in the price box). Prerequisites: select Gemini 4 Hydrogen in Antigravity, sign into Google Vids in the built-in browser, and allow docs.google.com under Settings -> Browser -> Browser Actuation Rules (Execute URLs & Download files).'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Character Consistency Scene Prompt Pattern (Google Vids)',
    timestamp_seconds: 266,
    content: 'Kael, a round white head, simple dot eyes, messy black hair, and a torn brown tunic, [place/setting], [scene action], simple black-and-white 2D stick figure animation style.',
    notes: 'Repeat the exact character wording verbatim in every Google Vids 1080p 16:9 5-second clip prompt so Kael\'s face and outfit stay identical across all scenes without manual fixes.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Resume Recovery Prompt (If Antigravity Pauses Mid-Run)',
    timestamp_seconds: 407,
    content: 'continue',
    notes: 'Free-plan runs take ~90 minutes. If Antigravity pauses halfway, do not restart from scratch—send "continue" and it resumes right where it left off inside Google Vids.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Viral Stickman Topic Questions (Swap into TOPIC Line)',
    timestamp_seconds: 422,
    content: <<~TEXT.strip,
      Why were ancient humans so scared of the dark?
      Why did people stop living in caves?
      How did ancient people tell time without clocks?
      What did people do before money existed?
      What did ancient humans actually do all day?
      What did they do when it rained all week?
      Why are we the only human species left?
    TEXT
    notes: 'Frame every title as a curiosity-gap question and keep one recurring character (Kael) across videos so viewers come back for both the question and the character. Sign out of Google when finished.'
  }
].each do |attrs|
  prompt = stickman_vids_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for 6p85lF7SjQk...'

yuri_gemini_video = Video.find_or_initialize_by(youtube_video_id: '6p85lF7SjQk')
yuri_gemini_video.channel ||= yurisouza_channel
yuri_gemini_video.category ||= ai_studio_category
yuri_gemini_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  yuri_gemini_result = Youtube::VideoFetcher.call('6p85lF7SjQk')
  if yuri_gemini_result.success?
    yuri_gemini_video.apply_youtube_data(yuri_gemini_result.data, overwrite: true)
    yuri_gemini_video.channel ||= yurisouza_channel
    yuri_gemini_video.category ||= ai_studio_category
    yuri_gemini_video.save!
    puts "Synced Video live from YouTube: #{yuri_gemini_video.title} (#{yuri_gemini_video.formatted_duration}, #{yuri_gemini_video.view_count} views)"
  else
    yuri_gemini_video.title = yuri_gemini_video.title.presence || 'You’re Not Late Yet: Learn 98% of Gemini in Under 13 MINUTES'
    yuri_gemini_video.url = yuri_gemini_video.url.presence || 'https://www.youtube.com/watch?v=6p85lF7SjQk'
    yuri_gemini_video.duration_seconds ||= 1059
    yuri_gemini_video.save!
  end
else
  yuri_gemini_video.title = yuri_gemini_video.title.presence || 'You’re Not Late Yet: Learn 98% of Gemini in Under 13 MINUTES'
  yuri_gemini_video.url = yuri_gemini_video.url.presence || 'https://www.youtube.com/watch?v=6p85lF7SjQk'
  yuri_gemini_video.duration_seconds ||= 1059
  yuri_gemini_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Tip 1: Personal Intelligence — Instructions for Gemini',
    timestamp_seconds: 158,
    content: "Keep your answers short and to the point, in simple language. If my idea is weak, tell me it's weak and explain why. Don't just agree with me.",
    notes: 'Paste under Settings -> Personal Intelligence -> Instructions for Gemini. Also connect Google apps (Gmail, Calendar, Drive, YouTube) and enable Memory (or use Settings -> Import Memory to Gemini to migrate context from ChatGPT/Claude).'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Tip 3a: Create Custom Email-Writer Skill',
    timestamp_seconds: 338,
    content: 'Create a skill called email-writer. When I use it, write my emails in a friendly but professional tone, keep them under 150 words, and always end with one clear next step.',
    notes: 'Open Settings -> Skills and describe the skill you want. Creating custom Skills requires Google AI Pro or Ultra (Skills replace Gems).'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Tip 3b: Invoke @email-writer Skill',
    timestamp_seconds: 354,
    content: '@email-writer Reply to this client and tell them the project will be one week late.',
    notes: 'Type @ to select your saved skill in any chat so Gemini applies your tone, length limit, and next-step rule automatically.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Tip 4: Summarize a YouTube Video & Find Key Timestamp',
    timestamp_seconds: 386,
    content: 'Summarise this video in 5 short bullet points. Then tell me roughly where in the video they explain how to get started. (paste the YouTube link)',
    notes: 'Paste any YouTube URL with this prompt to get a 5-bullet summary and jump straight to the relevant part. Check the video directly when exact details matter.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Tip 5: Gemini Live Camera Book Lookup',
    timestamp_seconds: 423,
    content: 'Can you tell me what this book is about, and who would benefit from reading it?',
    notes: 'In the Gemini mobile app, open Live, turn on the camera, and point it at a book or object.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Tip 6a: Open & Edit a Script Together in Canvas',
    timestamp_seconds: 492,
    content: "Let's work on this together.",
    notes: 'Upload a document (such as a YouTube script), select Canvas from the + tools menu, and send this prompt. Edit directly in full-screen Canvas or highlight specific lines to revise only that part.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Tip 6b: Turn a Book Chapter into an Interactive Quiz in Canvas',
    timestamp_seconds: 545,
    content: 'Turn the first chapter of this book into a 10-question multiple-choice quiz. Make it interactive, and tell me straight away if I get an answer wrong.',
    notes: 'Upload a book chapter, select Canvas from the + tools menu, and send this prompt to build an interactive multiple-choice study quiz with instant feedback.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Tip 7: Compare Multiple Browser Tabs with Gemini in Chrome',
    timestamp_seconds: 626,
    content: 'Compare these three laptops on price, battery life and weight, and tell me which one is the best value for a student.',
    notes: 'Click Ask Gemini in Chrome, type @ to attach open product tabs (e.g. 3 Amazon laptops), and run this comparison. Always verify final prices on the merchant page.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Tip 8a: Summarize a Long Gmail Thread',
    timestamp_seconds: 674,
    content: 'Summarise this thread. What was decided, and what do I need to do?',
    notes: 'Click the Gemini icon inside Gmail on a long email thread to extract decisions and action items without leaving your inbox.'
  },
  {
    position: 10,
    prompt_type: 'text',
    title: 'Tip 8b: Analyze Sales Data & Create Bar Chart in Google Sheets',
    timestamp_seconds: 707,
    content: 'Analyse this sales data and tell me which three products generate the most profit. Then create a simple bar chart comparing the profit of each product.',
    notes: 'Open the Gemini side panel in Google Sheets to analyze data, build a chart, and insert it directly below your table.'
  },
  {
    position: 11,
    prompt_type: 'text',
    title: 'Tip 8c: Generate Spreadsheet Formula Total in Google Sheets',
    timestamp_seconds: 748,
    content: 'Add up all the numbers in column C and put the total at the bottom.',
    notes: 'Describe the calculation in plain English inside the Google Sheets Gemini panel so Gemini writes and inserts the formula automatically.'
  },
  {
    position: 12,
    prompt_type: 'text',
    title: 'Tip 9: Deep Research with Clarifying Interview First',
    timestamp_seconds: 821,
    content: 'I want to run a Deep Research report on how to start a small online business in 2026 as a total beginner. Before you start, ask me as many questions as you need so the report is exactly what I need.',
    notes: 'Select Deep Research so Gemini interviews you first (preventing vague reports and wasted limits). Afterwards, click Share & Save -> Export Workbook into Gemini Notebook (formerly NotebookLM) and generate an Audio Overview (Deep Dive podcast).'
  },
  {
    position: 13,
    prompt_type: 'text',
    title: 'Tip 10: Scheduled Nightly Morning Brief in Gemini Task',
    timestamp_seconds: 951,
    content: "Every night at 10pm, go through my new emails and write a short summary in a Google Doc called Morning Brief. Put anything urgent at the top. Don't reply to or delete anything.",
    notes: 'Runs in Gemini Task (formerly Gemini Spark; requires AI Pro or Ultra, region-dependent) with Gmail and Google Docs access. Explicitly blocks replying or deleting as a safety rule.'
  }
].each do |attrs|
  prompt = yuri_gemini_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for 3pX3fTUD5_E...'

dan_skills_video = Video.find_or_initialize_by(youtube_video_id: '3pX3fTUD5_E')
dan_skills_video.channel ||= danbuica_channel
dan_skills_video.category ||= ai_studio_category
dan_skills_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  dan_skills_result = Youtube::VideoFetcher.call('3pX3fTUD5_E')
  if dan_skills_result.success?
    dan_skills_video.apply_youtube_data(dan_skills_result.data, overwrite: true)
    dan_skills_video.channel ||= danbuica_channel
    dan_skills_video.category ||= ai_studio_category
    dan_skills_video.save!
    puts "Synced Video live from YouTube: #{dan_skills_video.title} (#{dan_skills_video.formatted_duration}, #{dan_skills_video.view_count} views)"
  else
    dan_skills_video.title = dan_skills_video.title.presence || 'Gemini Skills: How to make Gemini do your work'
    dan_skills_video.url = dan_skills_video.url.presence || 'https://www.youtube.com/watch?v=3pX3fTUD5_E'
    dan_skills_video.duration_seconds ||= 989
    dan_skills_video.save!
  end
else
  dan_skills_video.title = dan_skills_video.title.presence || 'Gemini Skills: How to make Gemini do your work'
  dan_skills_video.url = dan_skills_video.url.presence || 'https://www.youtube.com/watch?v=3pX3fTUD5_E'
  dan_skills_video.duration_seconds ||= 989
  dan_skills_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Skill 1: Create "Meeting to Tasks" Skill (Gemini Web + Google Tasks)',
    timestamp_seconds: 103,
    content: "Create a skill called meeting to tasks. When I give you a meeting recording or a transcript, go through the whole thing, find what we've agreed on, only keep my tasks. Add a due date, add a short note for each one so I remember what it is about. Then add the tasks to my Google Tasks.",
    notes: 'First connect Google Workspace under Customize -> Google Workspace -> Connect so Gemini can create entries in Google Tasks.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Skill 1 Test: Turn Voice Memo or Meeting Audio into Google Tasks',
    timestamp_seconds: 180,
    content: <<~TEXT.strip,
      Turn this call into tasks.

      (Or for a full 30-minute meeting recording at 3:34):
      Turn this meeting into tasks.
    TEXT
    notes: 'Attach an audio voice memo or full meeting recording in a new Gemini chat. Gemini automatically triggers the meeting-to-tasks skill, identifies your voice/action items, and adds dated tasks to Google Tasks.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Skill 2: Build "Everyday Physics" Animated Series Skill (Antigravity)',
    timestamp_seconds: 316,
    content: 'Create a skill called Everyday Physics saved in this project so I can reuse it for every episode. I want to create short animated explainers, 60 to 90 seconds each, answering everyday questions like "Why is the sky blue?". The host should be Milo, a small orange cat who is curious about everything. Use a 3D animation style in vertical 9:16 phone resolution. Then use the skill to make the first episode: Why is the sky blue?',
    notes: 'Run inside a new project folder (Everyday Physics) in Google Antigravity with Gemini 4 Neon (High thinking, Auto permissions). Antigravity builds .agents/skills/everyday-physics/ with SKILL.md, Remotion animation templates, Kokoro voice scripts, Milo\'s character guide, and the Episode 1 storyboard. Full verbatim prompt pack is also posted in the creator\'s free Skool community (https://www.skool.com/automate-earn-with-ai-4633/about).'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Skill 2 Refinement: Switch from Stills to 100% Code-Drawn 3D Motion',
    timestamp_seconds: 447,
    content: "The first episode came out as still images with a few things moving on top. That's not what I want. Update the skill with these rules: no generated images and no stills. Draw everything in code as shapes. Build the character from separate parts in a soft 3D look made in code. Show the science as moving diagrams. Transitions flow from one scene into the next one (a zoom through an object, a whip pan, a shape morphing). Make it more fast-paced, and show me the new storyboard first before generating the video.",
    notes: 'Updates the Everyday Physics skill in place so v2 generates 100% code-drawn clay-3D Remotion animations and flowing transitions instead of static images.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Skill 2 Reuse: Generate a New Episode in One Line (/everyday-physics)',
    timestamp_seconds: 521,
    content: '/everyday-physics Why is ice slippery?',
    notes: 'Open a new Antigravity session, invoke the saved skill with "/", and pass a new topic question. Optionally refine the storyboard (e.g. "Make it from Milo\'s perspective" at 9:10) before approving the render.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Skill 3 Discovery: Find Repeatable Work & Rank Automation Opportunities',
    timestamp_seconds: 611,
    content: "I'm going to talk about my work for a couple of minutes. Just listen, then together with what you've seen in my email and calendar from the last four weeks, list the tasks I keep repeating. For each one, work out how I do it, roughly how long it takes me, and where I do it the same way every time. If something's missing, ask me one question at a time. Then I'd like you to rank these automation opportunities by how much time I'd get back if you did them for me.",
    notes: 'Press Shift+Enter after pasting, click the microphone icon to record a ~2-minute voice ramble about your week, and send (with Gmail, Google Calendar, and Notion MCP https://mcp.notion.com/mcp connected).'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Skill 3 Interview: Build Client Carousel Workflow One Question at a Time',
    timestamp_seconds: 762,
    content: "Let's handle the Instagram carousels. Interview me about how I make them one question at a time until you could make one exactly the way I do. Inside the brands folder you have info about each one of my customers.",
    notes: 'Drop a brands/ folder (client info, fonts, logos, colors) into the Antigravity project folder first. Answer the interview questions (slide size, 5 slides, backgrounds, Notion calendar/approval board) and run a test carousel ("Pick the best topic yourself this time" at 13:48).'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Save Tested Carousel Workflow as a Reusable Skill',
    timestamp_seconds: 854,
    content: 'Turn this into a skill.',
    notes: 'Sent after reviewing the generated 5-slide test carousel and Notion database so Antigravity packages the tested workflow into a reusable skill.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Run Carousel Skill Across 4 Clients in Parallel Sub-Agents',
    timestamp_seconds: 870,
    content: 'Run the carousel skill on your ideas for all four of my clients. Do this in separate agents.',
    notes: 'Start a new Antigravity session and send this prompt to spawn 4 parallel sub-agents—each creating branded 5-slide Instagram carousels, captions, and Notion approval-board entries simultaneously (~15 min vs. 12 hrs/week).'
  }
].each do |attrs|
  prompt = dan_skills_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for QbekE6ibUWU...'

puppet_film_video = Video.find_or_initialize_by(youtube_video_id: 'QbekE6ibUWU')
puppet_film_video.channel ||= ailockup_channel
puppet_film_video.category ||= antigravity_category
puppet_film_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  puppet_film_result = Youtube::VideoFetcher.call('QbekE6ibUWU')
  if puppet_film_result.success?
    puppet_film_video.apply_youtube_data(puppet_film_result.data, overwrite: true)
    puppet_film_video.channel ||= ailockup_channel
    puppet_film_video.category ||= antigravity_category
    puppet_film_video.save!
    puts "Synced Video live from YouTube: #{puppet_film_video.title} (#{puppet_film_video.formatted_duration}, #{puppet_film_video.view_count} views)"
  else
    puppet_film_video.title = puppet_film_video.title.presence || 'NEW Google AI Agent Creates Entire Animated Films for FREE'
    puppet_film_video.url = puppet_film_video.url.presence || 'https://www.youtube.com/watch?v=QbekE6ibUWU'
    puppet_film_video.duration_seconds ||= 421
    puppet_film_video.save!
  end
else
  puppet_film_video.title = puppet_film_video.title.presence || 'NEW Google AI Agent Creates Entire Animated Films for FREE'
  puppet_film_video.url = puppet_film_video.url.presence || 'https://www.youtube.com/watch?v=QbekE6ibUWU'
  puppet_film_video.duration_seconds ||= 421
  puppet_film_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Step 1: Generate Story Script in Google Antigravity',
    timestamp_seconds: 163,
    content: 'Write a short children\'s fable story for a 1-minute narrated animated puppet video about Barnaby, a fluffy garden goblin who finds a giant never-ending moon cookie and learns a lesson about sharing.',
    notes: 'First open Settings in Google Antigravity, set Permissions (This Computer) to "Auto", and select Gemini 4 Neon. Next, paste the generated story into ElevenLabs (2:57) to create and download the voiceover MP3/WAV.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Kit AGENT_PROMPT.md: Cardboard Puppet Theater Instructions',
    timestamp_seconds: 214,
    content: <<~TEXT.strip,
      # Antigravity Instructions — Cardboard Puppet Theater Kit

      When the user attaches `cardboard-puppet-kit.zip` along with a **voiceover file** and a **script**, follow this exact step-by-step workflow to produce a 2.5D Cardboard & Wood Puppet Theater storytelling video.

      ## Visual Style Rules (Must Match)
      - **2.5D Miniature Toy Theater:** Flat, rigid cardboard/wood cutouts arranged in parallel depth layers inside a wooden proscenium arch with parting red velvet curtains, gold-fringed scalloped valance, and 6 warm glowing footlights.
      - **Tactile Craft Materials:** Use `paperPat()` and `woodPat()` from `src/ref.js` for matte cardstock and wood grain, `rivet()` for brass joint brads, and `drawRod()` for visible thin wooden puppet control rods.
      - **Directed Cinematography:** Use `withCamera()` for intentional shot variety—bookend wide proscenium shots, gentle push-ins, medium-wide stage action, and tight close-ups (with blurred foreground silhouettes for shallow depth of field where fitting).
      - **Grounded Physics → Emotional Payoff:** Keep puppet motion slightly bobbing/hinged like rod puppets, and save luminous bloom/sparkle lighting effects for key emotional peaks.

      ## Step-by-Step Execution
      1. **Extract & Setup:**
         - Extract `cardboard-puppet-kit.zip` into a working project folder.
         - Copy the user's voiceover into `05_Audio/voice_polished.mp3` (or `.wav`).
      2. **Extract Word Timestamps (`WT`):**
         - Run Whisper (`whisper` or `faster-whisper`) with word-level timestamps on the voiceover to get exact trigger times in seconds (`WT`) and natural breath pauses for scene cuts (`SC`).
         - Use `LEAD = 0.1` so visuals anticipate spoken words by 100ms.
      3. **Author the 4 Per-Video Files (in `06_Edit/cardboard_puppet/src/`):**
         - `story.js` — Define `WT`, `DURATION`, `BEATS`, any new jointed cutout puppets/props needed for the script (reusing helpers from `ref.js`), and the deterministic `STORY.draw(ctx, W, H, t, opts)`.
         - `sound_score.js` — Schedule procedural foley and chamber music cues on the same `WT` timestamps.
         - `storyboard_runner.js` — Define `PANELS` with 1 representative keyframe per beat.
         - `vertical.js` — Set the 9:16 `HOOK` headline and word-synced `CAPS` captions.
      4. **Build & Verify Storyboard:**
         - Run `python build.py storyboard` and check `storyboard.html` (or run `node render.mjs test` to verify zero console errors and inspect debug PNGs).
      5. **Build Interactive Player & 9:16 Vertical Reel:**
         - Run `python build.py player` (auto-bakes `05_Audio/voice_polished.*`) and `python build.py vertical`.
      6. **Render MP4 + Mix Audio (when user approves):**
         - Run `node render.mjs render` (16:9) and `VERTICAL=1 node render.mjs render` (9:16) to produce video-only MP4s in `07_Export/` and `05_Audio/effects.wav`.
         - Mix `voice_polished` + ducked `effects.wav` with FFmpeg into final MP4s in `07_Export/`.
    TEXT
    notes: 'Verbatim AGENT_PROMPT.md bundled inside "AI Lockup cardboard-puppet-kit.zip" (Google Drive: https://drive.google.com/file/d/1AtTSsTa1-dnqX1Juj6O6EblVijY0KIlc/view?usp=sharing).'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Step 2: Attach Skill ZIP + Voiceover & Start Build ("start")',
    timestamp_seconds: 223,
    content: 'start',
    notes: 'Start a new conversation in Google Antigravity (Gemini 4 Neon), drag and drop "AI Lockup cardboard-puppet-kit.zip" (no need to unzip) plus your ElevenLabs voiceover MP3/WAV, type "start", and hit Send. Antigravity extracts Whisper word timestamps, writes story.js/sound_score.js/storyboard_runner.js/vertical.js, and prepares the storyboard.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Step 3: Approve Storyboard & Render 16:9 + 9:16 MP4s ("go ahead")',
    timestamp_seconds: 262,
    content: 'go ahead',
    notes: 'Sends approval after storyboard preparation so Antigravity renders both 16:9 landscape (YouTube) and 9:16 vertical (TikTok/Reels/Shorts) MP4 videos with procedural WebAudio foley & score into 07_Export/.'
  }
].each do |attrs|
  prompt = puppet_film_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for 7gfkupeO_Zo...'

documentary_video = Video.find_or_initialize_by(youtube_video_id: '7gfkupeO_Zo')
documentary_video.channel ||= ailockup_channel
documentary_video.category ||= antigravity_category
documentary_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  documentary_video_result = Youtube::VideoFetcher.call('7gfkupeO_Zo')
  if documentary_video_result.success?
    documentary_video.apply_youtube_data(documentary_video_result.data, overwrite: true)
    documentary_video.channel ||= ailockup_channel
    documentary_video.category ||= antigravity_category
    documentary_video.save!
    puts "Synced Video live from YouTube: #{documentary_video.title} (#{documentary_video.formatted_duration}, #{documentary_video.view_count} views)"
  else
    documentary_video.title = documentary_video.title.presence || 'I Made VIRAL Netflix Style Documentary Using Gemini 4 NEON - FULL TUTORIAL'
    documentary_video.url = documentary_video.url.presence || 'https://www.youtube.com/watch?v=7gfkupeO_Zo'
    documentary_video.duration_seconds ||= 466
    documentary_video.save!
  end
else
  documentary_video.title = documentary_video.title.presence || 'I Made VIRAL Netflix Style Documentary Using Gemini 4 NEON - FULL TUTORIAL'
  documentary_video.url = documentary_video.url.presence || 'https://www.youtube.com/watch?v=7gfkupeO_Zo'
  documentary_video.duration_seconds ||= 466
  documentary_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Step 1: Attach Documentary Skill & Invoke ("use this skill file")',
    timestamp_seconds: 141,
    content: 'use this skill file',
    notes: 'Open Google Antigravity, click the model selector and choose Gemini 4 Neon (Claude/GPT models require a paid plan), drag the documentary-motion skill folder into the workspace, then type "use this skill file" and hit Send. Gemini Neon 4 unzips the folder and starts the skill workflow by offering three sections of five video ideas (recent news, historical, unexplained).'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Skill File: documentary-motion SKILL.md',
    timestamp_seconds: 141,
    content: <<~TEXT.strip,
      ---
      name: documentary-motion
      description: Guided pipeline for presenter-free documentary explainer videos in the source-citation motion-graphics style — 3D extruded place-name titles, dark terrain and red political maps with drawing dashed route arcs, animated source-citation lower thirds, full-screen document scans with yellow highlight sweeps and hand-drawn red ellipses, monospace timestamp and countdown stamps, split-flap boards, cutaway unit diagrams, diagonal split-screens, dissolve-first grammar and a synthesized score, rendered to 1080p MP4. Use when the user asks to "make a documentary video", "make a documentary explainer", "make a source-citation video", "animate this history script", "turn my voiceover into a documentary", or names this skill.
      ---

      # Documentary Motion

      Presenter-free documentary explainer videos, rendered in code. No on-camera
      host, no stock footage: maps, documents, diagrams and typography carry the film.

      ## Bundled files

      Scripts live in `scripts/`, data in `data/`.

      | File | Role |
      |---|---|
      | `scene_engine.py` | The renderer. Scene types, camera, titles, citations, document annotation, split screens, diagrams, split-flap boards, grades, grain. Edit the `SHOW` block only. |
      | `align_timing.py` | Maps the narration script onto the voiceover timeline. |
      | `sound_bed.py` | Synthesises score and SFX from a cue file. No downloads. |
      | `render_parallel.sh` | Renders across all cores and concatenates. |
      | `mix_and_mux.sh` | Ducks the bed under the voice, normalises to −14 LUFS, delivers H.264/AAC. |
      | `data/world.npz` | Coastline and country-border geometry. Maps render offline. |

      Read `references/style-guide.md` before planning shots.
      Read `references/scene-reference.md` before editing `SHOW`.
      Read `references/production-guide.md` before rendering.

      ## Workflow

      Run these stages in order. Skip ahead only when the user has already supplied a
      later stage's input (a finished script, a voiceover file).

      ### Stage 1 — Topic

      Offer three sections of five story titles each, chosen for strong locations,
      dated timelines, citable sources and a document worth putting on screen:

      1. **Recent news** — search the web first and verify every title against a live source.
      2. **Historical** — events with maps, routes and turning points.
      3. **Unexplained / investigative** — incidents with records, inquiries and disputed accounts.

      Ask the user to pick one or name their own.

      ### Stage 2 — Duration

      Ask for a length between 60 seconds and 20 minutes, offering 60 s, 3 min, 5 min,
      10 min and 20 min as presets. Do not write the script until the length is fixed.

      ### Stage 3 — Story and script

      1. Research and verify the timeline, figures, dates, locations and turning points. Keep a source URL for every factual claim — the citations on screen are real.
      2. Target ~140 words per minute (140 words for 60 s, 700 for 5 min, 2,800 for 20 min).
      3. Deliver two things in the reply:
         - **Story breakdown** — verified timeline plus the planned beats, naming the scene type for each (`map`, `document`, `diagram`, `split`, `splitflap`, `plate`) and where the citations land.
         - **Voiceover script** — continuous prose in a blockquote. No timestamps, no beat markers, no inline tags, so it pastes straight into a TTS tool or a recording session.
      4. Ask the user to upload their voiceover (MP3 or WAV), and ask for stills for the specific beats that need photoreal imagery. Name those beats. Say that any beat they skip gets a code-drawn equivalent.

      ### Stage 4 — Render

      1. **Time it.** Run `align_timing.py` on the voiceover and script. Read `timing.json`.
      2. **Plan shots.** Read the style guide. Build the `SHOW` block so scene boundaries land on sentence starts and every mark lands on its spoken word.
      3. **Write real citations.** Each lower third carries the actual source domain, title and passage. Highlight the phrase the narration is speaking.
      4. **Annotate documents correctly.** Run `probe doc` for wrapped line and word indices. Yellow highlight sweeps first at 0.4–0.5 s per line; the hand-drawn red ellipse draws after, in 0.3 s.
      5. **QC on stills.** Render one still per beat, tile them, and inspect every frame. Fix collisions, drifting marks, wrong map fills and any static frame. Re-tile before rendering.
      6. **Render and mix.** `render_parallel.sh`, then build `cues.json`, then `sound_bed.py`, then `mix_and_mux.sh`.
      7. **Final check.** Pull frames around every transition and annotation, confirm clean dissolves, then deliver the 1080p MP4.

      ## Core rules

      - **Nothing is ever still.** Every scene carries camera motion. A static frame is a bug.
      - **Dissolve by default**; cut only for a deliberate beat.
      - **Red means something.** Circles, pins, dashed boxes, country fills, stamps. Nothing else.
      - **Highlight, then circle.** Never the reverse.
      - **Every factual claim carries a visible source.** If there is no source, cut the claim.
      - **One `fly` title per video.** One or two stamps. Hold 3–5 s early, tighten toward the climax.
      - **Keep violence non-graphic** — silhouettes, flashes, smoke, intertitles.
      - **Never fabricate a citation**, and never put a photograph of a real person into a rendered file. Use only stills the user supplies.
    TEXT
    notes: 'Verbatim SKILL.md from the "documentary-motion" skill folder in the free Google Drive ZIP (https://drive.google.com/file/d/1h9_Ushm-lSAlcs5P_yZjxe2FxE9d6nI2/view?usp=sharing). The folder also bundles scene_engine.py, align_timing.py, sound_bed.py, render_parallel.sh, mix_and_mux.sh and data/world.npz.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Stage 1–2: Pick Historical Topic & Set Duration (Operation Mincemeat, 2 min)',
    timestamp_seconds: 188,
    content: 'Operation Mincemeat',
    notes: 'In the video he types only the video idea number from the Historical list; per the skill you can also name the topic (skip the Recent news section — breaking stories are where these pipelines start inventing facts). When asked for duration, choose 2 minutes (skill accepts 60 seconds to 20 minutes). Gemini 4 Neon then runs deep research, builds a sourced timeline, and returns a scene-by-scene storyboard plus a clean voiceover script and a "what to upload next" checklist.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Stage 4: Upload Voiceover + Historical Stills & Render ("I\'ve uploaded...")',
    timestamp_seconds: 305,
    content: "I've uploaded the voice over and all the requested images",
    notes: 'Paste the voiceover script into ElevenLabs (or record it), add an expression auto-tag, pick a voice, and export the MP3/WAV. Save the requested real historical images with the exact filenames Gemini listed, attach the voiceover + images back in Antigravity, then send this prompt. Gemini 4 Neon inspects assets, aligns timing, builds scenes and citations, renders video/sound/MP4, and verifies transitions.'
  }
].each do |attrs|
  prompt = documentary_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for RtMnc5ayM_M...'

voggle_short_video = Video.find_or_initialize_by(youtube_video_id: 'RtMnc5ayM_M')
voggle_short_video.channel ||= bigwiz_channel
voggle_short_video.category ||= antigravity_category
voggle_short_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  voggle_short_result = Youtube::VideoFetcher.call('RtMnc5ayM_M')
  if voggle_short_result.success?
    voggle_short_video.apply_youtube_data(voggle_short_result.data, overwrite: true)
    voggle_short_video.channel ||= bigwiz_channel
    voggle_short_video.category ||= antigravity_category
    voggle_short_video.save!
    puts "Synced Video live from YouTube: #{voggle_short_video.title} (#{voggle_short_video.formatted_duration}, #{voggle_short_video.view_count} views)"
  else
    voggle_short_video.title = voggle_short_video.title.presence || 'I Made Viral Voggle-Style Shorts with Google Antigravity (FREE Skill)'
    voggle_short_video.url = voggle_short_video.url.presence || 'https://www.youtube.com/watch?v=RtMnc5ayM_M'
    voggle_short_video.duration_seconds ||= 409
    voggle_short_video.save!
  end
else
  voggle_short_video.title = voggle_short_video.title.presence || 'I Made Viral Voggle-Style Shorts with Google Antigravity (FREE Skill)'
  voggle_short_video.url = voggle_short_video.url.presence || 'https://www.youtube.com/watch?v=RtMnc5ayM_M'
  voggle_short_video.duration_seconds ||= 409
  voggle_short_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Step 1: Upload Skill & Invoke ("install and use this skill")',
    timestamp_seconds: 163,
    content: 'install and use this skill',
    notes: 'Open the Google Antigravity desktop app, click the "+" button and upload the bigwiz-cartoon-stories skill folder, pick Gemini 4 Neon Extra High from the model dropdown, and set Local Permissions to Turbo. Then send this prompt; Gemini installs the skill, runs its environment check, and pitches 10 fresh stories across five niches.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Skill File: bigwiz-cartoon-stories SKILL.md',
    timestamp_seconds: 163,
    content: <<~TEXT.strip,
      ---
      name: bigwiz-cartoon-stories
      description: >-
        End-to-end 2.5D cartoon-face storytelling video director and reusable JSON-storyboard
        render engine for BigWiz Media (9:16 Shorts/Reels/TikTok for NYARKOWIZ and 16:9 YouTube
        for BigWiz Media / BIGWIZ TV, 30s to 10+ min). Covers multi-niche storytelling (History,
        Weird True Stories, Biographies, Money/Business, Science, African & World Untold Stories,
        and custom topics) with era-pure separated plates, hybrid green/magenta cutout keying,
        4x-supersampled transparent hand-drawn cartoon faces (14 moods, floating brows, comic FX,
        strict dialogue-only lip-sync, zero skin patches), 3-plane parallax, animated tactical maps,
        vintage newspapers, count-up stat cards, all-in-one voiceover (Free Edge-TTS, Gemini 3.8 TTS,
        or uploaded MP3/WAV with faster-whisper word sync), procedural SFX + ducked music normalized
        to -14 LUFS, multi-style viral captions, and instant JSON re-rendering. Use whenever the user
        asks to make a cartoon-face history short, 2.5D cutout storytelling video, viral animated
        story short, or BigWiz cartoon story video.
      ---

      # BigWiz Cartoon Stories — 2.5D Storytelling Director & Render Engine

      Create high-retention **2.5D layered cutout + 4x-supersampled hand-drawn cartoon-face** storytelling videos on **any topic** for **9:16 Vertical Shorts** (`1080×1920`, NYARKOWIZ / TikTok / Reels) and **16:9 YouTube** (`1920×1080` or `4K`, BigWiz Media / BIGWIZ TV) from **30 seconds up to 10+ minutes**.

      Every video is compiled from a single human-editable **`storyboard.json`**, so changing a beat's expression, swapping a pose, editing a caption highlight, adjusting a map pin, or re-rendering from `9:16` to `16:9` takes seconds—zero code rewrites.

      ## Non-Negotiable Quality Standards

      1. **Zero Skin Patches:** Cartoon eyes, floating ink eyebrows, and mouths are 4x-supersampled transparent RGBA overlays (`scripts/cartoon_faces.py`). Never draw flat skin rectangles above eyes or oval sticker patches around mouths.
      2. **Strict Dialogue-Only Lip-Sync:** Characters ONLY animate talking mouths during their own tagged dialogue lines (`dialogue_spans`), NEVER during narrator lines, and animals (`is_animal: true`) NEVER talk or wear talking mouths.
      3. **Era-Pure Visuals & 3x Face Calibration:** Every background plate strictly matches the story's year/region (`NO modern buildings, NO power lines, NO people, NO text`). Always calibrate every character cutout with `scripts/calibrate_face.py` before full render.
      4. **Captions Always Last & Clean Delivery:** Compositing order is `Plates → 2.5D Cutouts + Contact Shadows + Comic FX → Animated Inserts → Blurred Foreground Occlusion → Transition Blurs → Grade/Vignette/Grain → Viral Captions LAST`. Videos ship **100% clean (no watermark)** unless the user explicitly enables a BigWiz Media / NYARKOWIZ / BIGWIZ TV intro badge or closing CTA card.
      5. **Playable Verified MP4 Deliverable:** Always deliver an H.264 (`yuv420p`, CRF 19) + AAC 192 kbps `-14 LUFS` MP4, `.srt` captions, a visually inspected 3×3 QA contact sheet, and the editable `storyboard.json`.

      ---

      ## Stage 0: Fast Environment Check (Silent First Step)

      Run once at the start of a project to confirm local tools (`ffmpeg`, `Pillow`, `NumPy`, `SciPy`, `edge-tts`, `faster-whisper`, `google-genai`, system fonts):

      ```bash
      python "<skill-dir>/scripts/check_env.py"
      ```

      If any core dependency (`ffmpeg`, `pillow`, `numpy`, `scipy`) is missing, report it clearly with the exact 1-line install command before continuing.

      ---

      ## Stage 1: Niche & Story Intake (Interactive Pitch)

      When the user starts a new video without already supplying a finished script/topic:

      1. Read [references/story-niches-and-pitches.md](./references/story-niches-and-pitches.md) for curated pitch banks across:
         - **Historical Comedy & Royal Blunders**
         - **African & World Untold Legends**
         - **Bizarre True Stories & Wild Heists**
         - **Money, Business & Tech Backfires**
         - **Science & Accidental Inventions**
      2. Pitch **10 fresh, punchy story titles** (a curated mix across niches, or focused on the niche the user named), each with a 1-line comedic/curiosity hook, and remind them:
         > **Or send your own custom story/topic — any niche, any era!**
      3. In the same intake round (using `ask_question` when available), lock in:
         - **Format & Channel Preset:** `9:16 Shorts (clean / NYARKOWIZ)` or `16:9 YouTube (clean / BigWiz Media / BIGWIZ TV)`
         - **Target Duration:** `30s`, `45s`, `60s`, `90s`, `2–3 min`, `5–10 min` (or custom)
         - **Voiceover Choice:** `Free Edge-TTS` (pick vibe) / `Gemini 3.8 TTS` (expressive) / `Upload my own MP3/WAV` (auto word-synced via `faster-whisper`)
         - **Caption Style & Branding:** `bigwiz_pop` (yellow/red emphasis) / `classic_word` / `karaoke_pill` / `subtle_doc`, and whether to keep clean or add an optional BigWiz/NYARKOWIZ CTA end-card.

      **Wait for the user's choices before writing the script or generating assets.**

      ---

      ## Stage 2: Fact-Checked Script & All-in-One Voiceover Sync

      Create a clean project directory (`<workspace>/<story-slug>/`, or a new `<story-slug>/` folder inside the default scratch/projects directory if no workspace is active):

      ```text
      <story-slug>/
      ├── audio/           # script.txt, voiceover.wav, voiceover.json, captions.srt
      ├── assets/
      │   ├── raw/         # raw generated or uploaded images
      │   ├── plates/      # era-pure 9:16 or 16:9 background plates & parchment map
      │   ├── cutouts/     # keyed transparent PNG characters, props & fg occlusion
      │   └── qc/          # 3x face coordinate grids & 6-mood calibration sheets
      ├── storyboard.json  # editable master timeline
      └── deliverables/    # final MP4, 3x3 QA contact sheet, thumbnail PNG, SRT
      ```

      1. **Verify Facts First:** Fact-check dates, locations, numbers, and names via web search.
      2. **Write the Script (`audio/script.txt`):**
         - Follow the pacing table in [references/story-niches-and-pitches.md](./references/story-niches-and-pitches.md) (~145–155 WPM for Shorts, ~135–145 WPM for 16:9).
         - Tag ONLY actual character spoken lines with `[SPEAKER: char_id] "Line here!"` so `audio_pipeline.py` strips the tag before TTS AND locks exact `dialogue_spans` automatically!
         - Present the clean script to the user for approval (or wait for their uploaded MP3/WAV if they chose BYO Voiceover).
      3. **Generate or Sync Voiceover (Exact Word Timestamps + RMS Envelope):**
         - **Free Edge-TTS (recommended zero-cost default):**
           ```bash
           python "<skill-dir>/scripts/audio_pipeline.py" \
             --script-file "<project>/audio/script.txt" \
             --engine edge --voice storyteller-male --fps 24 \
             -o "<project>/audio"
           ```
         - **Expressive Gemini 3.8 TTS (when `GEMINI_API_KEY` is configured):**
           ```bash
           python "<skill-dir>/scripts/audio_pipeline.py" \
             --script-file "<project>/audio/script.txt" \
             --engine gemini --voice Charon --fps 24 \
             -o "<project>/audio"
           ```
         - **User-Uploaded MP3/WAV (auto local `faster-whisper` word alignment):**
           ```bash
           python "<skill-dir>/scripts/audio_pipeline.py" \
             --audio "<uploaded_file.mp3>" \
             --script-file "<project>/audio/script.txt" \
             --align auto --fps 24 \
             -o "<project>/audio"
           ```
         - Inspect `<project>/audio/voiceover.json` to read exact `duration`, `words`, `phrases`, and auto-matched `dialogue_spans`.

      ---

      ## Stage 3: Era-Pure Plates, Hybrid Keyed Cutouts & ±1px Face Calibration

      Read [references/visual-and-asset-guide.md](./references/visual-and-asset-guide.md) for battle-tested prompts.

      1. **Generate Separated Visual Assets** (using `image-generator` subagent, Gemini Nano Banana, Kling AI, or user uploads):
         - **Distinct empty background plates** (`assets/plates/`) matching the exact era & aspect ratio (`9:16` or `16:9`), including a blank overhead weathered parchment map plate if the story has geography/routes.
         - **Full-body character poses** (`assets/raw/`) on flat `#00FF00` chroma green—OR flat `#FF00FF` magenta whenever the character wears green clothes! Generate 2–3 distinct poses per lead character (e.g. smug/calm, gesturing/shouting, panicked/running).
         - **Hero props & foreground occlusion cutouts** (bushes, table edge, pillars, parchment scroll) for 3-plane parallax depth.
      2. **Key Every Cutout (Hole-Free + Spill-Suppressed):**
         ```bash
         python "<skill-dir>/scripts/prepare_cutout.py" "<project>/assets/raw/hero_smug.png" \
           -o "<project>/assets/cutouts/hero_smug.png" --mode auto
         ```
      3. **Calibrate Every Character Face (±1px Verified):**
         ```bash
         # Step 1: Render 3x labeled coordinate grid
         python "<skill-dir>/scripts/calibrate_face.py" "<project>/assets/cutouts/hero_smug.png" \
           -o "<project>/assets/qc/hero_smug_grid.png"

         # Step 2: Inspect grid, then preview all 6 moods side-by-side
         python "<skill-dir>/scripts/calibrate_face.py" "<project>/assets/cutouts/hero_smug.png" \
           --face "232,186,306,186,269,258,22,0" \
           -o "<project>/assets/qc/hero_smug_preview.png"
         ```
         Visually inspect every `*_preview.png` via `read_file` before writing the storyboard.

      ---

      ## Stage 4: Build `storyboard.json`, Fast QC Stills & Full MP4 Render

      Read [references/storyboard-schema.md](./references/storyboard-schema.md) and clone [examples/sample_storyboard.json](./examples/sample_storyboard.json) as your starting structure.

      **Directing Rules That Make Videos Go Viral:**
      - Cut to a fresh scene/angle every **1.6–3.2 seconds** (never recycle Beat 1 for the ending).
      - Pair **3-plane parallax** (`bg` + `actors` with `shadow: true` & lighting `tint` + blurred `occlusion`) with smooth camera push/pan/drift and subtle micro-shakes (`3–7px`) ONLY on impacts/shouts.
      - Layer in **at least 1–2 animated inserts** (`tactical_map` with moving routes/bouncing pins/stamps, `newspaper` headline spin, `stat_card` count-up, `lower_third`) and comedic `comic_fx` (`sweat_drop`, `shock_lines`, `anger_vein`, `exclamation`, `lightbulb`) + `speech_bubble` beats.
      - Trigger selective, clearly audible diegetic SFX (`whoosh`, `whip`, `pop`, `pin_drop`, `stamp`, `cannon`, `coin_clink`, `record_scratch`, `suspense_sting`, `comic_rimshot`, etc.) matched to visual hits.
      - For **5–10+ minute** YouTube stories, split into 60–90s chapter storyboards (`ch01.json`, `ch02.json`...) and join the rendered MP4 chapters seamlessly with `ffmpeg -f concat`.

      **Step 4A — Fast Visual Still Check (2 seconds before full render):**
      ```bash
      python "<skill-dir>/scripts/render_story.py" "<project>/storyboard.json" \
        --stills 0.8,3.2,6.5,12.0,18.0
      ```
      Inspect every still in `<project>/qc_stills/` via `read_file`! Check face placement, lighting tint, safe zones, caption readability, and map/insert alignment.

      **Step 4B — Full MP4 Render + 3×3 QA Contact Sheet + Thumbnail:**
      ```bash
      python "<skill-dir>/scripts/render_story.py" "<project>/storyboard.json" \
        -o "<project>/deliverables/<slug>.mp4" \
        --contact-sheet --thumbnail-at 1.5 --preset medium
      ```
      *(Add `--draft` for a 4x-faster half-res creative review pass, `--format 16x9` or `--format 9x16` to repurpose the exact same storyboard across channels, or `--4k` for UHD YouTube export!)*

      ---

      ## Stage 5: Visual/Audio QA & Clean Delivery

      1. Visually inspect `<project>/deliverables/<slug>_sheet.jpg` (3×3 contact sheet) and thumbnail PNG.
      2. Verify output stream specs via `ffprobe` (confirm `h264`, `yuv420p`, `aac`, resolution, FPS, duration).
      3. Deliver clickable file links to:
         - **Final Playable MP4** (`<project>/deliverables/<slug>.mp4`)
         - **3×3 QA Contact Sheet & Thumbnail Frame**
         - **SRT Captions** (`<project>/audio/captions.srt`)
         - **Editable `storyboard.json`** — remind the user they can ask for instant tweaks ("change beat 4 mood to `furious`", "add a red `FAILED!` stamp at 14s", "export a 16:9 YouTube version") and re-render in seconds!
         - Optional **YouTube / Shorts Launch Kit** (3 title hooks, description, and pinned comment) if requested.
    TEXT
    notes: 'Verbatim SKILL.md from the "bigwiz-cartoon-stories" skill folder in the free Google Drive ZIP (https://drive.google.com/file/d/1gXM8RA0FPqtWE8QROK9cOBtxKHA_cwM2/view). Also bundles cartoon_faces.py, prepare_cutout.py, calibrate_face.py, render_story.py, audio_pipeline.py, audio_fx.py, check_env.py, references and a sample storyboard.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Stage 1: Pick a Pitched Story (Mansa Musa\'s Gold Crash)',
    timestamp_seconds: 217,
    content: "Mansa Musa's Gold Crash",
    notes: 'After the skill pitches 10 stories across five niches (e.g. Mansa Musa\'s Gold Crash 1324, Napoleon vs 3000 Rabbits 1807, Yaa Asantewaa & the Golden Stool 1900, the Great Emu War 1932), send the title/number of your pick — or pitch your own custom story. The tutorial goes with the first idea, Mansa Musa\'s Gold Crash.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Stage 1 Intake: Format, Duration, Voiceover & Caption Style',
    timestamp_seconds: 276,
    content: 'Format & Channel: 9:16 Shorts (clean, no watermark) | Duration: 60s | Voiceover: Free Edge-TTS | Caption Style: bigwiz_pop (Big Wiz Pop)',
    notes: 'These are the intake menu choices (ask_question round) made in the video and then submitted: first format option for a clean vertical short with no watermark (BigWiz/NYARKOWIZ presets are the creator\'s own branding), 60-second target duration, the free voiceover option (Gemini TTS needs an API key), and the recommended Big Wiz Pop caption style. Gemini 4 Neon then locks the settings, generates characters, transforms them to the Voggle look, builds the storyboard, and renders the MP4.'
  }
].each do |attrs|
  prompt = voggle_short_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for RKx9B8KFFSU...'

micro_drama_video = Video.find_or_initialize_by(youtube_video_id: 'RKx9B8KFFSU')
micro_drama_video.channel ||= bigwiz_channel
micro_drama_video.category ||= antigravity_category
micro_drama_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  micro_drama_result = Youtube::VideoFetcher.call('RKx9B8KFFSU')
  if micro_drama_result.success?
    micro_drama_video.apply_youtube_data(micro_drama_result.data, overwrite: true)
    micro_drama_video.channel ||= bigwiz_channel
    micro_drama_video.category ||= antigravity_category
    micro_drama_video.save!
    puts "Synced Video live from YouTube: #{micro_drama_video.title} (#{micro_drama_video.formatted_duration}, #{micro_drama_video.view_count} views)"
  else
    micro_drama_video.title = micro_drama_video.title.presence || 'How to Make AI Micro Dramas with Google Antigravity (+ FREE Gemini Neon Skill)'
    micro_drama_video.url = micro_drama_video.url.presence || 'https://www.youtube.com/watch?v=RKx9B8KFFSU'
    micro_drama_video.duration_seconds ||= 629
    micro_drama_video.save!
  end
else
  micro_drama_video.title = micro_drama_video.title.presence || 'How to Make AI Micro Dramas with Google Antigravity (+ FREE Gemini Neon Skill)'
  micro_drama_video.url = micro_drama_video.url.presence || 'https://www.youtube.com/watch?v=RKx9B8KFFSU'
  micro_drama_video.duration_seconds ||= 629
  micro_drama_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Step 1: Attach Skill & Invoke ("install and use this skill")',
    timestamp_seconds: 168,
    content: 'install and use this skill',
    notes: 'Start a new chat in Google Antigravity, attach the ai-micro-drama skill file (from the Google Drive pack), set Local Permissions to Turbo, and send this exact instruction. Antigravity verifies the skill is installed, runs its capability audit, then begins the duration-first intake questions.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Skill File: ai-micro-drama SKILL.md',
    timestamp_seconds: 168,
    content: <<~TEXT.strip,
      ---
      name: ai-micro-drama
      description: >-
        End-to-end AI micro-drama filmmaking workflow from duration-first intake,
        story/character development, and continuity bible creation through capability
        verification, reusable visual references, video scene generation, synchronized
        dialogue and sound design, editing, QC review/repair, and playable MP4 export.
        Use whenever the user asks to make, direct, plan, or produce an AI micro-drama
        or short vertical drama film.
      ---

      # AI Micro Drama — End-to-End Filmmaking Skill

      ## Mandatory Mandate & Completion Rule

      The final deliverable of this skill **must be an actual playable video file** (MP4 with H.264 video and AAC audio), rendered, inspected, and made available to the user.

      - **Completion rule**: The task is complete **only** when the finished video has been rendered, checked against the review checklist, and delivered to the user with its actual file location or link.
      - **Intermediate artifacts are never completion**: Scripts, storyboards, prompts, reference images, and individual clips are intermediate deliverables. Never describe an unfinished project as a completed video.

      ---

      ## Project Workspace Layout

      Create a dedicated project folder (inside the active workspace, or under `<scratch>/<project-slug>/` if no workspace is open):

      ```text
      <project-slug>/
      ├── 01_preproduction/
      │   ├── creative_brief.md
      │   ├── screenplay.md
      │   ├── shot_list.json
      │   └── continuity_bible.md
      ├── 02_references/
      │   ├── characters/
      │   ├── outfits/
      │   └── locations/
      ├── 03_clips/
      ├── 04_audio/
      │   ├── dialogue/
      │   ├── ambience/
      │   ├── sfx/
      │   └── music/
      ├── 05_edit/
      │   ├── edit_manifest.json
      │   ├── captions.srt
      │   └── qc_frames/
      └── 06_deliverables/
          ├── <slug>_final_captioned.mp4
          ├── <slug>_final_clean.mp4
          └── <slug>.srt
      ```

      ---

      ## Phase 0: Duration-First Creative Intake & Pre-Production

      Read [references/intake-and-screenplay.md](./references/intake-and-screenplay.md) for pacing tables, genre hooks, screenplay format, and the continuity bible template.

      Always follow this intake sequence:

      1. **Ask for preferred duration FIRST.** Do not generate topics, characters, or scripts before the user picks a target runtime (e.g., 30s, 60s, 90s, 2 min, 3 min, or custom).
      2. **Offer topic suggestions or accept a custom topic.** Propose 4–6 punchy micro-drama concepts calibrated to the chosen duration, or develop the user's own premise.
      3. **Confirm production parameters:**
         - **Visual style** (e.g., cinematic live-action drama, anime, 2D/3D animation, stylized motion graphics).
         - **Aspect ratio & resolution** (default: vertical **9:16**, target **1080 × 1920**, unless the user selects another format).
         - **Captions** (enabled by default unless the user explicitly disables them).
         - **Authorized budget & tool constraints** (confirm spending cap before any paid API calls).
      4. **Establish characters** using user-provided references/descriptions or newly generated characters tailored to the premise.
      5. **Write the Screenplay, Director's Shot List, and Continuity Bible**, locking:
         - Hook in the opening 2–3 seconds, escalating tension, clear turning point, and ending payoff.
         - Exact spoken lines sized to natural speaking cadence plus reaction/movement pauses.
         - Recurring character appearance, hairstyles, proportions, outfits, props, locations, screen direction, and character knowledge across every scene.
         - Obtain user sign-off on the creative package before spending generation credits.

      ---

      ## Phase 1: Check Available Production Capabilities

      Before generating any assets, verify what tools are actually available in this environment:

      1. Run the capability audit script:
         ```bash
         python "<skill-dir>/scripts/check_capabilities.py"
         ```
      2. Also inspect available agent tools, subagents (e.g., `image-generator`), connected MCP servers, installed plugins/CLIs, and marketplace plugins if a required media capability is missing.
      3. **Never invent APIs, assume access, or promise free/unlimited generation without verification.**
      4. **Match tools to the requested visual style:**
         - **Cinematic live-action drama**: Use tools actually capable of generating live-action video footage.
         - **Code-based / stylized animation**: Use code-based animation pipelines only when they genuinely match the user's selected style.
         - **Never silently substitute a slideshow** (panning stills/Ken Burns images) for filmed or animated character performance.
      5. **Budget discipline**: Track estimated and actual costs against the user's authorized budget. Obtain explicit approval before exceeding it.
      6. **Missing capability protocol**: If a necessary capability (e.g., video generation, voice synthesis, or lip-sync for live-action speaking shots) is unavailable, clearly explain the exact missing requirement and request **only** what is needed to proceed (such as connecting a plugin/API key, supplying footage/assets, or approving an alternate style). Do not fabricate completion.

      ---

      ## Phase 2: Create Reusable Visual References

      Read [references/production-and-qc.md](./references/production-and-qc.md) for reference pack standards.

      1. Before generating scene clips, build a **Master Reference Pack** in `02_references/` for every recurring:
         - Character (consistent face, age, skin tone, hairstyle, body proportions)
         - Outfit and accessories
         - Location / environment and lighting mood
      2. Use user-supplied reference images whenever provided; otherwise generate clean, high-consistency references strictly from the continuity bible.
      3. Reuse these master references across every scene prompt and image/video conditioning step.
      4. Log any deliberate visual changes (e.g., wardrobe change on a new day, injury, prop state change) in `01_preproduction/continuity_bible.md` and create updated reference plates when needed.

      ---

      ## Phase 3: Generate the Actual Scenes

      1. Convert `screenplay.md` and `shot_list.json` into actual video clips saved in `03_clips/`.
      2. Plan shot durations around the selected video model's supported clip lengths and the target runtime, leaving room for dialogue delivery, reactions, blocking, and emotional beats.
      3. Use reference-conditioned generation, starting frames, ending frames, or video continuation features whenever supported to preserve character and spatial continuity.
      4. Direct every shot explicitly: acting performance, blocking, camera framing, movement, lighting, background continuity, and emotional intent.
      5. Produce visible character action and performance matching the chosen style. Never silently fall back to static slideshows.

      ---

      ## Phase 4: Produce Character Dialogue and Audio

      1. Assign each speaking character a **distinct, consistent voice** and record the voice ID/settings in the continuity bible.
      2. Generate the exact screenplay dialogue with natural pacing and emotion, verifying speaker assignments across every line and scene.
      3. For visible speaking shots, use native synchronized dialogue generation or an available lip-sync workflow, and verify mouth movements align with speech.
      4. Layer scene-appropriate ambience, sound effects (SFX), and background music (BGM) from generated, user-provided, or properly licensed sources.
      5. Mix for clarity: keep dialogue crisp and intelligible, duck music underneath speech, and smooth all audio transitions (crossfades, room tone continuity, no harsh cuts).

      ---

      ## Phase 5: Edit the Complete Film

      1. Assemble all clips and audio tracks into a coherent, emotionally paced drama using `05_edit/edit_manifest.json` and [scripts/assemble_film.py](./scripts/assemble_film.py) (or an equivalent deterministic editing pipeline).
      2. Apply motivated cuts, reaction shots, close-ups, establishing shots, and audio transitions (J-cuts/L-cuts/fades) to strengthen dramatic pacing.
      3. Preserve spatial continuity, 180-degree screen direction, prop positions, character knowledge, and emotional arc.
      4. Generate accurately timed captions (`05_edit/captions.srt`) and burn readable captions into the main deliverable by default (unless disabled by the user), positioned inside safe zones clear of faces, eyes, and critical action.
      5. Hit the requested target duration naturally without unnaturally speeding up dialogue or padding with empty filler.

      ---

      ## Phase 6: Review and Repair

      Inspect the rendered output visually and audibly (extract QC frames with `assemble_film.py --extract-qc-frames`, inspect frames, check `ffprobe` metadata, and verify audio playback/levels/sync). Verify every item:

      - [ ] Character identity, wardrobe, and location consistency across all cuts
      - [ ] Correct dialogue text and speaker assignments
      - [ ] Lip-sync alignment and voice continuity
      - [ ] No missing, duplicated, frozen, or visibly broken/glitched shots
      - [ ] Caption accuracy, readability, placement, and timing
      - [ ] Balanced music/SFX levels with clear, intelligible dialogue
      - [ ] Story clarity, strong opening hook, and satisfying ending payoff
      - [ ] Actual exported runtime, aspect ratio, resolution, and playback compatibility

      Regenerate or repair any failing shots within the authorized budget while preserving successful clips. If an issue cannot be resolved, report it transparently instead of claiming the video passed QC.

      ---

      ## Phase 7: Export and Deliver

      1. Export the finished film as a broadly compatible **MP4** using **H.264** video (`libx264`, `yuv420p`, `+faststart`) and **AAC** audio.
      2. Default to **vertical 9:16** targeting **1080 × 1920** unless the user chose another format. Always report the **actual exported resolution** and runtime measured via `ffprobe`.
      3. Deliver and clearly list:
         - **Main playable MP4** (clearly identified with its exact path/clickable link)
         - **Clean MP4 without captions** (when practical)
         - **SRT subtitle file** (when captions are generated)
         - **Screenplay & Continuity Bible**
         - **Editable project / reproducible assembly files** (`edit_manifest.json`, shot list, assembly command)
         - **Asset pack**: reusable character/location references, generated clips, and audio stems
    TEXT
    notes: 'Verbatim skill/prompt pack from the pinned comment link (https://drive.google.com/file/d/1SegSO_gGTXpFrmBpD-CqEr_1q6360O4w/view). The original Drive folder in the description (16Z-EMjfLPeMR1yBe41sogTy3zgxXR4hL) now returns 404; a commenter also noted the folder only contained videos/images.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Phase 0 Intake: Duration, Concept, Style, Format, Cast & Budget',
    timestamp_seconds: 227,
    content: 'Duration: 30s | Concept: (first recommended concept) | Visual Style: Cinematic live action drama | Format: 9:16 vertical with burned-in captions | Characters: AI-generated original cast | Budget & Tools: Connected paid tools (Kling AI / Veo 3 / Google Omni Flash)',
    notes: 'Answers the skill\'s duration-first questions one prompt at a time: 30 seconds (recommended is 60s; up to 3 min or custom, and the same workflow scales to full seasons), pick the first recommended concept (or pitch your own), cinematic live-action style, vertical 9:16 with captions, an AI-generated cast (choose the second option to supply reference photos), and connected paid video tools — free/local tools were subpar in testing.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Approve the Script, Cast & Continuity Lock',
    timestamp_seconds: 427,
    content: 'approve',
    notes: 'Review the full story breakdown (every line of dialogue and scene beat) plus the cast and continuity lock, then send "approve". Gemini 4 Neon starts generating the 4 master reference plates (characters and location) in parallel.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Confirm the 30-Second Multi-Shot Generation on Kling',
    timestamp_seconds: 485,
    content: 'confirm and submit',
    notes: 'After previewing the master reference plates, confirm the 30-second multi-shot video generation on Kling AI (matching the model and 30s duration chosen earlier). You can still adjust prompts, shots, or settings first; Gemini submits the job and renders the final micro-drama.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Automation: Schedule New Micro-Dramas on Autopilot',
    timestamp_seconds: 562,
    content: 'generate a 60-second micro drama using the installed AI micro drama skill on trending topics',
    notes: 'In Antigravity Automations, name it (e.g. "AI micro drama"), pick a schedule (daily / weekdays / weekly / custom time), and use this instruction. Keep credits topped up for Kling AI, Veo 3 or Omni Flash; it runs even while you are away from the computer.'
  }
].each do |attrs|
  prompt = micro_drama_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for DDD26gtj0_g...'

free_edit_video = Video.find_or_initialize_by(youtube_video_id: 'DDD26gtj0_g')
free_edit_video.channel ||= ranasvfx_channel
free_edit_video.category ||= antigravity_category
free_edit_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  free_edit_result = Youtube::VideoFetcher.call('DDD26gtj0_g')
  if free_edit_result.success?
    free_edit_video.apply_youtube_data(free_edit_result.data, overwrite: true)
    free_edit_video.channel ||= ranasvfx_channel
    free_edit_video.category ||= antigravity_category
    free_edit_video.save!
    puts "Synced Video live from YouTube: #{free_edit_video.title} (#{free_edit_video.formatted_duration}, #{free_edit_video.view_count} views)"
  else
    free_edit_video.title = free_edit_video.title.presence || 'How I Edit Videos for FREE with Google Antigravity (Zero Limits)'
    free_edit_video.url = free_edit_video.url.presence || 'https://www.youtube.com/watch?v=DDD26gtj0_g'
    free_edit_video.duration_seconds ||= 377
    free_edit_video.save!
  end
else
  free_edit_video.title = free_edit_video.title.presence || 'How I Edit Videos for FREE with Google Antigravity (Zero Limits)'
  free_edit_video.url = free_edit_video.url.presence || 'https://www.youtube.com/watch?v=DDD26gtj0_g'
  free_edit_video.duration_seconds ||= 377
  free_edit_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Step 0: Install the Grill-Me Skill',
    timestamp_seconds: 119,
    content: 'install grill-me skill',
    notes: 'In Google Antigravity (select Gemini 4 Hydrogen and set the thinking level to High), ask it to install the Grill Me skill from https://github.com/mattpocock/skills — the free interactive interviewing skill used to build the brand design system.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Step 1: Interactive Brand Design System Setup',
    timestamp_seconds: 129,
    content: 'Now set up my video editing project folder and grill me to create my brand design system, and make it interactive so I can click on the choices instead.',
    notes: 'Create/open your project folder in Antigravity and send this. The "make it interactive" part is important — otherwise it dumps a wall of text questions. It asks about format, look, font, color, motion and sound in two rounds (every question has a recommended answer), then writes the brand guideline and color palette files into the project.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Step 2: Install the HyperFrames Code-to-Video Engine',
    timestamp_seconds: 243,
    content: 'Install this skill into this project: https://github.com/heygen-com/hyperframes',
    notes: 'Antigravity is not a video generator — it writes Python code that HyperFrames renders frame-by-frame into a real MP4. Give it the free open-source repo link (https://github.com/heygen-com/hyperframes) and tell it to install it, since Antigravity does not know HyperFrames by default.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Step 3: Clone Any Editing Style Frame-by-Frame',
    timestamp_seconds: 297,
    content: 'Now I want you to analyze videos in [paste reference folder path] frame by frame and copy the editing style: pacing, fonts, colors, zooms, and sound effects, and build my custom video editing skill.',
    notes: 'Drop reference videos into a new "reference" folder inside the Antigravity project, right-click it, Copy as path, and paste that path in place of the placeholder. It analyzes the clips and builds your own custom video editing skill file (can take several minutes); you can reuse or sell the resulting skill.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Step 4: Render the Final MP4 from a Voiceover',
    timestamp_seconds: 338,
    content: 'I want you to make the video on [paste voiceover audio file path]. Use my video editing skill and use HyperFrames to render the final MP4 video.',
    notes: 'Relaunch Antigravity in the same project, open a new conversation, paste your voiceover audio path, and invoke your saved skill by typing "/" and selecting it. Send the prompt and Antigravity renders the finished MP4 on your computer (several minutes depending on voiceover length).'
  }
].each do |attrs|
  prompt = free_edit_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for zDv7WRTN8JM...'

stickman_free_video = Video.find_or_initialize_by(youtube_video_id: 'zDv7WRTN8JM')
stickman_free_video.channel ||= desire_channel
stickman_free_video.category ||= antigravity_category
stickman_free_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  stickman_free_result = Youtube::VideoFetcher.call('zDv7WRTN8JM')
  if stickman_free_result.success?
    stickman_free_video.apply_youtube_data(stickman_free_result.data, overwrite: true)
    stickman_free_video.channel ||= desire_channel
    stickman_free_video.category ||= antigravity_category
    stickman_free_video.save!
    puts "Synced Video live from YouTube: #{stickman_free_video.title} (#{stickman_free_video.formatted_duration}, #{stickman_free_video.view_count} views)"
  else
    stickman_free_video.title = stickman_free_video.title.presence || 'Forget Claude Code! Make Stickman Animations for FREE with Google Antigravity'
    stickman_free_video.url = stickman_free_video.url.presence || 'https://www.youtube.com/watch?v=zDv7WRTN8JM'
    stickman_free_video.duration_seconds ||= 376
    stickman_free_video.save!
  end
else
  stickman_free_video.title = stickman_free_video.title.presence || 'Forget Claude Code! Make Stickman Animations for FREE with Google Antigravity'
  stickman_free_video.url = stickman_free_video.url.presence || 'https://www.youtube.com/watch?v=zDv7WRTN8JM'
  stickman_free_video.duration_seconds ||= 376
  stickman_free_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Step 1: Install the Stickman Skill ("install and use the skill")',
    timestamp_seconds: 113,
    content: 'install and use the skill',
    notes: 'In Google Antigravity with the free Gemini 4 Hydrogen model selected, paste the shared Google Drive link to the stickman-explainer file and send this exact phrase. Grant Google Drive access when prompted (about 3–4 times, choose "always allow in conversation"), or instead click the "+" icon and upload the downloaded skill ZIP directly.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Skill File: stickman-explainer SKILL.md',
    timestamp_seconds: 113,
    content: <<~TEXT.strip,
      ---
      name: stickman-explainer
      description: >-
        Create high-retention animated stickman explainer videos on ANY topic using the
        11 built-in selectable stickman/meme characters with 66 pre-cut aligned multi-poses
        (6 poses per character: Welcome, Point Left, Present Right, Think, Compare, plus
        each character's signature pose — plus custom user uploads), with speech-reactive
        squash-and-stretch character motion, kinetic typography, hand-drawn diagrams,
        procedural SFX/music, and 100% FREE voiceover & local rendering. Always guides
        the user through free tools and interactive intake questions before producing the
        final playable MP4 video. Use whenever the user asks to make a stickman explainer,
        doodle explainer, cartoon topic breakdown, YouTube stickman video, or animated
        explainer video.
      ---

      # STICKMAN EXPLAINER — Free End-to-End Multi-Pose Animated Explainer Skill

      Turn **any topic** into a crisp, high-retention animated stickman explainer video (16:9 YouTube, 9:16 Shorts/Reels/TikTok, or 1:1 Square) using **100% free tools** — **11 built-in characters with 66 aligned transparent poses** (or the user's own uploaded character), speech-reactive squash-and-stretch puppet animation, seamless mid-sentence pose switching, kinetic typography, animated charts, hand-drawn SVG doodles, synced karaoke captions, procedural SFX, ducked royalty-free music, and free neural voiceover.

      ## Mandatory Completion Rule

      - **Final deliverable**: An actual playable **MP4 video** (H.264 `yuv420p` + AAC audio normalized to `-14 LUFS`), visually verified via QC stills/contact sheet, plus `.srt` captions and the editable `.html` scene source.
      - **Never skip intake or free-tool guidance**: ALWAYS run Phase 0 (Free Tools Check) and Phase 1 (Interactive Intake + Character Selection) BEFORE generating voiceover or rendering video.
      - **Zero hidden paid requirements**: Default to 100% free tools at every stage. Never require paid APIs unless the user explicitly asks to use one.

      ---

      ## Phase 0: Check & Guide Free Tools (ALWAYS FIRST)

      Before asking the user to install anything or promising capabilities, audit what is already installed in their AI environment:

      ```bash
      python "<skill-dir>/scripts/check_free_tools.py"
      ```

      Read [references/free-tools-guide.md](./references/free-tools-guide.md) when helping a user set up free tools.

      1. **Report clearly what is ready vs. missing** in 3–5 bullet points.
      2. **Guide the user through any missing free tools** using exact 1-line free commands (or free browser alternatives if they cannot install locally):
         - **Free Local Render Engine** (`ffmpeg`, `playwright` + system Chrome/Edge or Chromium, `pillow`, `numpy`, `scipy`): Renders 1080p/4K deterministic motion graphics with zero watermarks and zero API cost.
         - **Free Voiceover Options** (present the choice clearly!):
           1. **Built-in Free Edge-TTS** (`pip install edge-tts`): Unlimited free Microsoft Neural voices + automatic word-level timestamps for perfect karaoke captions & speech-reactive stickman bounce.
           2. **100% Offline Free Fallback**: Windows SAPI / macOS `say` / Piper neural TTS (zero internet needed).
           3. **Bring-Your-Own Free Web Voiceover**: Guide them to generate & upload an MP3/WAV from **Google AI Studio (Gemini TTS)**, **Microsoft Clipchamp**, **ElevenLabs Free Tier**, **CapCut**, or their own microphone — then pass `--audio <file>` to auto-sync the stickman animation!
         - **Custom Character Multi-Pose Pack (Optional for Slot #12 Uploads)**: All 11 built-in characters ALREADY include 6+ aligned transparent poses (`resources/characters/BigWiz_Explainer_Pose_Guide.pdf`). If a user uploads their own character (`#12`) and wants a matching 6-pose sprite sheet, guide them using the bundled battle-tested prompt in `<skill-dir>/resources/characters/Pose_Directions.txt` with any free AI image tool!
      3. If core rendering tools are missing, ask permission to install them (or guide the user to run the one-line install) before proceeding to production.

      ---

      ## Phase 1: Interactive Intake & Character Selection

      **Show the Built-in Character Roster visually first!**
      Present `<skill-dir>/resources/characters/roster_sheet.png` (and `<skill-dir>/resources/characters/BigWiz_Explainer_Pose_Guide.pdf` if the user wants to browse all 66 poses in detail; read [references/character-roster.md](./references/character-roster.md) for slot IDs, framing, and pose keys) so the user can see all **11 multi-pose character slots** plus **Slot 12: Upload Your Own Character**.

      Ask these core questions in one concise round (use `ask_question` if available, or a numbered list so they can reply in one message):

      1. **What topic are we explaining?** (Or paste an outline/script/article link.)
      2. **Which character(s) should host the explainer?**
         - Pick any 1 or more slots from `#1`–`#11` in the bundled 66-pose roster (you can pair two characters, e.g., `#2 Professor Einstein` teaching `#1 Paint-Style Tan Stickman`, or drop in `#11 Mr. Bean` for a `comic-reveal` cutaway!), **OR**
         - **Upload your own character image(s)** (`#12` — stickman, mascot, doodle, avatar, or cutout).
      3. **Format & target duration?**
         - `16:9 YouTube` (1920×1080) or `9:16 Shorts / Reels / TikTok` (1080×1920) or `1:1 Square`
         - Target length: `30s Short`, `60s Deep Short`, `2–3 min Explainer`, or `Custom`
      4. **Visual stage theme & music mood?**
         - Themes: `whiteboard` (classic marker studio), `paper-sketch` (warm cream parchment), `chalkboard` (dark slate), `dark-neon` (sleek dark psychology/tech), `corporate-cyan` (editorial Vox/business), `pop-comic` (bold comic YouTube) — or `Auto-match my character`
         - Music: `curious`, `upbeat`, `dark-focus`, `lofi-paper`, `My own track`, or `SFX only (no music)`
      5. **Free voiceover choice?**
         - `Auto free Edge-TTS` (pick vibe: energetic male/female, friendly storyteller, British professor, dramatic)
         - `Offline local TTS` (Windows SAPI / macOS say / Piper)
         - `I'll upload my own VO` (recorded or generated in Google AI Studio / Clipchamp / ElevenLabs free tier)

      **Wait for the user's answers before generating assets.**

      ---

      ## Phase 2: Prepare Multi-Pose Characters, Script & Free Voiceover

      Create a clean project workspace folder (`<workspace>/<topic-slug>/`, or `scratch/<topic-slug>/` if no workspace is active):

      ```text
      <topic-slug>/
      ├── characters/        # Copied multi-pose folders (or prepared custom upload)
      ├── audio/             # voiceover.wav, voiceover.json, captions.srt, custom music if any
      ├── scenes/            # Editable HTML scene file(s) + QC stills
      └── deliverables/      # Final H.264/AAC MP4, contact sheet, SRT captions
      ```

      1. **Copy Built-in Multi-Pose Pack (1 command) or Prepare Custom Upload:**
         - For any built-in roster pick (`#1`–`#11`), copy ALL 6+ aligned transparent poses and get a ready-to-paste JS `poses` map in one command:
           ```bash
           python "<skill-dir>/scripts/copy_character_poses.py" finance-blue-tie paint-stickman --to "<project>/characters"
           ```
           *(Every pose is `768×768` transparent PNG with aligned baselines, so swapping poses keeps the character locked in place with zero position jitter! Note: `#5 Storytime Doodle`, `#7 Dark Shadow Pointer`, and `#11 Mr. Bean` are `waist-up` — pass `waistUp: true` to `SE.char(...)`!)*
         - For any **user-uploaded character** (`#12`), run the free local background remover:
           ```bash
           python "<skill-dir>/scripts/prepare_character.py" "<user_image>" -o "<project>/characters/custom_char.png"
           ```
           - Use `--green` for green-screen uploads, `--no-bottom-seed` for waist-up portraits, or `--step-tol 0 --tolerance 15` for photos on white backgrounds. Visually inspect the cutout before rendering!
      2. **Write the High-Retention Explainer Script & Pose-Driven Beat Map:**
         - Size word count to natural speaking speed (~2.5 words/sec: ~75 words for 30s, ~150 words for 60s, ~300 words for 2 min).
         - Map every beat to a purposeful **character pose** (all directions follow the viewer's perspective):
           - **Hook / Intro (0–3s)** → `welcome` (or `#7 point-to-viewer` for intense hooks)
           - **Calling out headline/chart on viewer's LEFT** → `point-left` (place character on RIGHT!)
           - **Presenting card/visual on viewer's RIGHT** → `present-right` (place character on LEFT!)
           - **Asking a question / curiosity gap** → `think`
           - **Myth vs Fact / Option A vs B** → `compare` (place character in CENTER between two cards!)
           - **Big insight / climax / recap** → Character's **signature pose** (`key-idea`, `atom-model`, `phone-demo`, `strategy`, `surprised`, `dumbbell-curl`, `point-to-viewer`, `thumbs-up`, `chart-demo`, `recap`, `comic-reveal`, or `#1 unimpressed` for deadpan comedy!)
         - Share the script & beat plan with the user for a quick thumbs-up if they want edits before rendering.
      3. **Generate or Sync the Free Voiceover:**
         - Using free Edge-TTS:
           ```bash
           python "<skill-dir>/scripts/generate_voiceover.py" \
             --script-file "<project>/audio/script.txt" \
             --engine auto --voice energetic-male \
             -o "<project>/audio"
           ```
         - Or using the user's own uploaded audio file:
           ```bash
           python "<skill-dir>/scripts/generate_voiceover.py" \
             --audio "<user_audio_file>" --script-file "<project>/audio/script.txt" \
             -o "<project>/audio"
           ```
         - Inspect `<project>/audio/voiceover.json`: use its exact `duration`, `phrases`, and `words` timestamps to lock every beat transition, pose switch, and SFX cue to the real spoken words!

      ---

      ## Phase 3: Choreograph & Render Incredible Stickman Motion

      Read [references/motion-cookbook.md](./references/motion-cookbook.md) for the full Stickman Motion Engine API, multi-pose choreography patterns, and SVG doodle recipes.

      **Choreography Rules (what makes the video feel ALIVE):**
      - **Active Multi-Pose Acting**: Switch poses every **2–4 seconds** to match what the narrator is saying (`host.pose(t, "point-left")`, `host.pose(t, "think")`, `host.pose(t, "compare")`, `host.pose(t, "chart-demo")`). Always place graphics on the side the character is pointing/presenting toward!
      - **Never a Static Slideshow**: Every character uses `SE.char(...)` with `idle: true`, `talkSync: true`, and `poses: {...}`, so poses preload cleanly and the character breathes during pauses and bounces/tilts dynamically in sync with the real voiceover syllables!
      - **Expressive Motion + Camera Rig**: Combine pose swaps with `hop`/`pop`/`drop` entrances, `jump()`, `nod()`, `shake()`, `lean()`, `SE.cam.zoom(...)`, and `SE.cam.shake(...)`.
      - **Visual Density & Sound Design**: Introduce a new visual element every **1.5–2.5 seconds** (keyword highlight, SVG arrow/circle, stat count-up, bar chart, speech bubble, stamp) and trigger `SE.sfx(name, t, gain)` on every hit (`pop`, `boing`, `whoosh`, `swoosh`, `chalk`, `ding`, `impact`, `sparkle`, `buzzer`, `tick`).

      **Step 3A — Fast Visual Still Check (iterate before full render):**
      ```bash
      python "<skill-dir>/scripts/render_scene.py" "<project>/scenes/explainer.html" \
        --format 16x9 --vo-json "<project>/audio/voiceover.json" \
        --stills 1.0,4.5,9.0,14.0
      ```
      Visually inspect every still! Confirm:
      - Pointing direction matches graphic placement (`point-left` on right side pointing left; `present-right` on left side presenting right)
      - Waist-up characters (`#5`, `#7`, `#11`) sit cleanly anchored with `waistUp: true` (no floating cut edge, no awkward ground shadow)
      - Captions never collide with headlines or character faces

      **Step 3B — Full MP4 Render (with VO + SFX + Ducked Music):**
      ```bash
      python "<skill-dir>/scripts/render_scene.py" "<project>/scenes/explainer.html" \
        -o "<project>/deliverables/<slug>_explainer.mp4" \
        --format 16x9 --fps 30 \
        --vo-json "<project>/audio/voiceover.json" \
        --music curious --contact-sheet
      ```
      *(For long 2–5 minute explainers, split into 30–45s chapter HTML scenes and join with `python "<skill-dir>/scripts/stitch_beats.py" -o final.mp4 ch1.mp4 ch2.mp4 ...`.)*

      ---

      ## Phase 4: Visual & Audio QC + Delivery

      1. Inspect the generated `*_sheet.jpg` contact sheet visually to confirm crisp pose swaps and zero layout errors.
      2. Verify video metadata via `ffprobe` (confirm H.264, `yuv420p`, AAC audio, exact resolution & duration).
      3. Deliver to the user with clickable file links:
         - **Final Playable MP4** (`<project>/deliverables/<slug>_explainer.mp4`)
         - **SRT Captions** (`<project>/audio/captions.srt`)
         - **Editable HTML Scene(s)** (`<project>/scenes/explainer.html`) — remind the user they can ask for instant tweaks ("swap to Professor Einstein", "use `think` pose at 4s", "re-render in 9:16 Shorts format") in seconds!
    TEXT
    notes: 'Verbatim SKILL.md from "stickman-explainer 2.0.zip" in the free Google Drive folder (https://drive.google.com/drive/folders/18m8tJJdCIjrfabEEnt2fj6c1SsIO2DAt). The folder also holds BigWiz_Explainer_Pose_Guide.pdf and a pose pack; the ZIP bundles 11 characters × 6 aligned poses, the motion engine, and render/voiceover scripts.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Step 2: Write the Explainer Topic ("Topic: Tip of the Tongue")',
    timestamp_seconds: 192,
    content: 'Topic: Tip of the Tongue — that moment when something is right on the tip of our tongue, we cannot remember what it is and we just cannot say it.',
    notes: 'After the skill installs and shows the roster sheet + character sheets, type any educational topic or subject you want to explain, then hit Generate. The tutorial uses the "tip of the tongue" phenomenon as the example.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Interactive Setup: Python/FFmpeg, Character, Format, Duration, Music & Voice',
    timestamp_seconds: 276,
    content: 'Install Python & FFmpeg: Yes (first option) | Character: #10 (Paper-Sketch Gold Tie) | Format: 16:9 YouTube | Duration: 60 seconds | Music theme: Automatic | Voiceover: Auto free Edge-TTS (first option)',
    notes: 'Answers the skill\'s intake questions: let it install/use Python and FFmpeg (first option), type character number 10 (paper-sketch gold tie), choose 16:9 for YouTube (or 9:16 for Shorts/TikTok), set 60 seconds, pick the automatic theme/music, and take the first voice-generation option. Rendering then runs locally and can take 15+ minutes.'
  }
].each do |attrs|
  prompt = stickman_free_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for s75BwKEG4uY...'

agents_rules_video = Video.find_or_initialize_by(youtube_video_id: 's75BwKEG4uY')
agents_rules_video.channel ||= aitoolbox_channel
agents_rules_video.category ||= antigravity_category
agents_rules_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  agents_rules_result = Youtube::VideoFetcher.call('s75BwKEG4uY')
  if agents_rules_result.success?
    agents_rules_video.apply_youtube_data(agents_rules_result.data, overwrite: true)
    agents_rules_video.channel ||= aitoolbox_channel
    agents_rules_video.category ||= antigravity_category
    agents_rules_video.save!
    puts "Synced Video live from YouTube: #{agents_rules_video.title} (#{agents_rules_video.formatted_duration}, #{agents_rules_video.view_count} views)"
  else
    agents_rules_video.title = agents_rules_video.title.presence || 'Google Antigravity Agents: Rules, Skills and Staying in Control'
    agents_rules_video.url = agents_rules_video.url.presence || 'https://www.youtube.com/watch?v=s75BwKEG4uY'
    agents_rules_video.duration_seconds ||= 571
    agents_rules_video.save!
  end
else
  agents_rules_video.title = agents_rules_video.title.presence || 'Google Antigravity Agents: Rules, Skills and Staying in Control'
  agents_rules_video.url = agents_rules_video.url.presence || 'https://www.youtube.com/watch?v=s75BwKEG4uY'
  agents_rules_video.duration_seconds ||= 571
  agents_rules_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Same Request, With vs. Without an AGENTS.md Rules File',
    timestamp_seconds: 57,
    content: 'Add a contact section to the Test Bakery page.',
    notes: 'The demo request sent before and after adding an AGENTS.md at the top of the project folder. Without it the agent pulls in an outside font and invents a phone number; with it (plain HTML/CSS, dummy data, change only named files) it follows the house rules. Starter AGENTS.md: https://github.com/j-q-khan/ai-toolbox-prompts/blob/main/google-antigravity/part-04/AGENTS.md'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Setup Prompt: Create the Prices Rule + check-menu Skill Files',
    timestamp_seconds: 185,
    content: <<~TEXT.strip,
      In this project folder, create exactly two files with exactly the text shown between the START and END lines (not including those lines), and change nothing else. Each file must begin with the three dashes on its very first line. When you're done, list both paths.

      File 1: .agents/rules/test-bakery-prices.md
      START
      ---
      trigger: model_decision
      description: "Apply whenever prices are written or changed on the Test Bakery pages."
      ---
      # Test Bakery prices

      - Show every price with a dollar sign and two decimal places, like $18.00.
      - Use only the made-up prices already on the page; never invent new ones.
      END

      File 2: .agents/skills/check-menu/SKILL.md
      START
      ---
      name: check-menu
      description: Checks the Test Bakery menu page for price format, dummy contact details and outside links. Use before sharing the Test Bakery page.
      ---
      # Check the Test Bakery menu

      Report what you find. Don't change any file unless I ask.

      1. Open the menu page in this project folder (index.html, if there is one).
      2. Check that every price has a dollar sign and two decimal places.
      3. Check that the only contact details are Test Bakery, 12 Example Street and test@example.com.
      4. List any link, script or font that loads from outside this folder.
      5. Reply with pass or fail for each check, and the line where you found each problem.
      END
    TEXT
    notes: 'Verbatim setup-prompt.txt from the free GitHub pack (https://github.com/j-q-khan/ai-toolbox-prompts/blob/main/google-antigravity/part-04/setup-prompt.txt). Paste it into the Antigravity message box to create the dot-folder rule and skill for you (dot folders are fiddly to make by hand). Note the trigger must be spelled model_decision with an underscore or the rule is silently discarded.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Run the check-menu Skill as a Slash Command',
    timestamp_seconds: 259,
    content: '/check-menu',
    notes: 'Type slash check-menu in the message box (the skill name must match its folder in lowercase with hyphens). Antigravity only looks one level deep inside .agents/skills, and the agent can also pick the skill up on its own when a request matches its description. It reports pass/fail for price format, dummy contact details and outside links without changing files.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Turn a Correction into a Rule/Skill with /learn',
    timestamp_seconds: 531,
    content: '/learn always show Test Bakery prices with a dollar sign and two decimal places',
    notes: 'After correcting the agent, use slash learn to turn the lesson into a rule or a skill. It shows a draft first and writes nothing until you approve. Also covered: permission presets (Default, Request review, Auto, Turbo), allow/ask/deny command rules (starter list: https://github.com/j-q-khan/ai-toolbox-prompts/blob/main/google-antigravity/part-04/permission-rules-starter.txt), subagents, and /swarm.'
  }
].each do |attrs|
  prompt = agents_rules_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for m4CA-MRyjUs...'

neon_proof_video = Video.find_or_initialize_by(youtube_video_id: 'm4CA-MRyjUs')
neon_proof_video.channel ||= iss_channel
neon_proof_video.category ||= antigravity_category
neon_proof_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  neon_proof_result = Youtube::VideoFetcher.call('m4CA-MRyjUs')
  if neon_proof_result.success?
    neon_proof_video.apply_youtube_data(neon_proof_result.data, overwrite: true)
    neon_proof_video.channel ||= iss_channel
    neon_proof_video.category ||= antigravity_category
    neon_proof_video.save!
    puts "Synced Video live from YouTube: #{neon_proof_video.title} (#{neon_proof_video.formatted_duration}, #{neon_proof_video.view_count} views)"
  else
    neon_proof_video.title = neon_proof_video.title.presence || 'Google Antigravity + Gemini 4 Neon JUST BEAT Anthropic (PROOF)'
    neon_proof_video.url = neon_proof_video.url.presence || 'https://www.youtube.com/watch?v=m4CA-MRyjUs'
    neon_proof_video.duration_seconds ||= 339
    neon_proof_video.save!
  end
else
  neon_proof_video.title = neon_proof_video.title.presence || 'Google Antigravity + Gemini 4 Neon JUST BEAT Anthropic (PROOF)'
  neon_proof_video.url = neon_proof_video.url.presence || 'https://www.youtube.com/watch?v=m4CA-MRyjUs'
  neon_proof_video.duration_seconds ||= 339
  neon_proof_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Build the Full SEO Directory with /goal',
    timestamp_seconds: 293,
    content: 'Build the entire directory, make it production ready.',
    notes: 'Set with the /goal command in Google Antigravity on Gemini 4 Neon, capping off a 5-prompt sequence that produced an Irish golf directory: 89 static pages rendered in 423ms with zero audit errors, EN/DE/FR/ES multi-language routes, 252 valid JSON-LD blocks, and a Vercel-ready build. The other four prompts in the sequence live in the creator\'s free "make a directory" course in his Skool community (https://www.skool.com/iss-ai-automation-school-6342/about); they are not shown in the video.'
  }
].each do |attrs|
  prompt = neon_proof_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for F3-Lm737esc...'

viral_styles_video = Video.find_or_initialize_by(youtube_video_id: 'F3-Lm737esc')
viral_styles_video.channel ||= ericsogood_channel
viral_styles_video.category ||= antigravity_category
viral_styles_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  viral_styles_result = Youtube::VideoFetcher.call('F3-Lm737esc')
  if viral_styles_result.success?
    viral_styles_video.apply_youtube_data(viral_styles_result.data, overwrite: true)
    viral_styles_video.channel ||= ericsogood_channel
    viral_styles_video.category ||= antigravity_category
    viral_styles_video.save!
    puts "Synced Video live from YouTube: #{viral_styles_video.title} (#{viral_styles_video.formatted_duration}, #{viral_styles_video.view_count} views)"
  else
    viral_styles_video.title = viral_styles_video.title.presence || 'How I Make VIRAL Videos with Antigravity for Free (Like Zack D. Films, Rick\'s Clips)'
    viral_styles_video.url = viral_styles_video.url.presence || 'https://www.youtube.com/watch?v=F3-Lm737esc'
    viral_styles_video.duration_seconds ||= 523
    viral_styles_video.save!
  end
else
  viral_styles_video.title = viral_styles_video.title.presence || 'How I Make VIRAL Videos with Antigravity for Free (Like Zack D. Films, Rick\'s Clips)'
  viral_styles_video.url = viral_styles_video.url.presence || 'https://www.youtube.com/watch?v=F3-Lm737esc'
  viral_styles_video.duration_seconds ||= 523
  viral_styles_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Install the 5 Skills First',
    timestamp_seconds: 68,
    content: <<~TEXT.strip,
      1. Three.js Skills: https://github.com/CloudAI-X/threejs-skills
      2. Watch (agent watches videos frame by frame): https://github.com/bradautomates/claude-video/tree/main/skills/watch
      3. REA Video (reverse-engineers a video shot by shot): https://github.com/JuneYaooo/rea-video
      4. Shot Director, in the cinematic-skills repo: https://github.com/AustinZ21/cinematic-skills
      5. Webapp Testing, in Anthropic's skills repo: https://github.com/anthropics/skills/tree/main/skills/webapp-testing
    TEXT
    notes: 'The creator\'s first move before cloning any style: install these five skills into Google Antigravity so the agent can light a scene, move a camera, watch reference videos, reverse-engineer shots, use real camera language and test its own renders. Links copied from the video description.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Decode Two or Three References into a Style Bible',
    timestamp_seconds: 151,
    content: 'Study these reference videos and describe exactly what you see like you\'re briefing an animator who can\'t watch them: how the script is written, how the camera moves, how every shot is directed, and even the lighting. Then write a complete style bible for this style. References: [paste 2-3 of the channel\'s most popular videos]',
    notes: 'Reconstructed from the described Decode step (the video walks through it rather than showing a copy-ready block). The agent does not animate yet — it pulls frames and writes a 17-page style bible with lighting presets (exact hex codes), camera rules, shot lengths and caption timing. That file is the reusable asset; once you have it any agent can reproduce the style forever.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'The Most Important Line (Self-Judging Contact Sheet)',
    timestamp_seconds: 224,
    content: 'Before you show me anything, render a contact sheet and compare every frame against the references. Fix whatever doesn\'t match.',
    notes: 'Append this to the end of the Shot prompt. Without it the agent claims the render looks great; with it the agent grades its own homework first. In the video 14 of 16 frames matched and it fixed the other two on its own.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Judge: Make the Roblox Characters Move',
    timestamp_seconds: 325,
    content: 'Make them move more.',
    notes: 'Style 4 (Roblox "in this town" stories). The first demo nailed lighting, blocks and base plate but the characters were stiff like statues. Judging is just telling the agent what feels wrong, like talking to an editor — no need to rewrite anything. Round two gave swinging arms, turning heads and a bounce on every step in about two minutes.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Judge: Match Lighting + Use Real Textures',
    timestamp_seconds: 355,
    content: 'Match the lighting in the references and use real textures.',
    notes: 'Style 5 (Zack D. Films look). The first demo came back as a flat gray box; this instruction made the agent download free HDRI skies, PBR textures and rigged human models from libraries like Poly Haven, then write every link into a credits file.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Second-Agent Critic Prompt (Style 6)',
    timestamp_seconds: 405,
    content: 'Watch the final video frame by frame. List every object that goes through another object, anything floating, and any hand that isn\'t touching what it holds. Don\'t fix anything, just list it.',
    notes: 'Style 6 (Fern-style long-form 3D docs, the hardest). Spin up a second agent whose only job is to watch the render and list what\'s broken, then have the first agent fix each item and repeat until the critic has nothing left to say. In the video it found seven problems and the loop ended with hands actually typing and nothing clipping or floating.'
  }
].each do |attrs|
  prompt = viral_styles_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for R0sxeZ9f8q8...'

history_doc_video = Video.find_or_initialize_by(youtube_video_id: 'R0sxeZ9f8q8')
history_doc_video.channel ||= promptblueprint_channel
history_doc_video.category ||= antigravity_category
history_doc_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  history_doc_result = Youtube::VideoFetcher.call('R0sxeZ9f8q8')
  if history_doc_result.success?
    history_doc_video.apply_youtube_data(history_doc_result.data, overwrite: true)
    history_doc_video.channel ||= promptblueprint_channel
    history_doc_video.category ||= antigravity_category
    history_doc_video.save!
    puts "Synced Video live from YouTube: #{history_doc_video.title} (#{history_doc_video.formatted_duration}, #{history_doc_video.view_count} views)"
  else
    history_doc_video.title = history_doc_video.title.presence || 'One Skill Turns Gemini into a History Documentary Studio'
    history_doc_video.url = history_doc_video.url.presence || 'https://www.youtube.com/watch?v=R0sxeZ9f8q8'
    history_doc_video.duration_seconds ||= 322
    history_doc_video.save!
  end
else
  history_doc_video.title = history_doc_video.title.presence || 'One Skill Turns Gemini into a History Documentary Studio'
  history_doc_video.url = history_doc_video.url.presence || 'https://www.youtube.com/watch?v=R0sxeZ9f8q8'
  history_doc_video.duration_seconds ||= 322
  history_doc_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Story Prompt: Write a History Documentary Narration',
    timestamp_seconds: 38,
    content: 'Write a 60-second history documentary narration (about 150 words) about [TOPIC]. One sentence per line. Open with a shocking hook. Use real names and real dates. Keep every fact true.',
    notes: 'Reconstructed from the workflow described in the video: paste the creator\'s story prompt in a new Gemini chat, swap in any moment in history, pick a length (60 seconds ≈ 150 words) and send; Gemini returns the narration one sentence per line with a hook, real names and real dates. The exact story prompt is a free download on Gumroad (https://promptblueprint.gumroad.com/l/fdwchc, linked in the pinned comment) bundled with the history-documentary skill. Always read the narration once and fact-check it before recording.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'The One-Line "Make the Video" Prompt',
    timestamp_seconds: 108,
    content: 'Make the video, and build the complete animation tool in Canvas.',
    notes: 'After uploading the history-documentary skill and clicking Use now, paste your narration and send this one line with Gemini 4 Neon selected. Gemini does not render a video directly — it writes code for a complete documentary studio (evidence board, pinned photos, red strings, animated vintage map) that syncs every scene to your voice. Then load the ElevenLabs MP3 with Load voice over FIRST (exporting before loading the voice makes Gemini guess the timing), and finally click Export MP4 to build the full-HD file in Chrome.'
  }
].each do |attrs|
  prompt = history_doc_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for TTJAvNUdJkA...'

viral_2d_video = Video.find_or_initialize_by(youtube_video_id: 'TTJAvNUdJkA')
viral_2d_video.channel ||= octokloof_channel
viral_2d_video.category ||= antigravity_category
viral_2d_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  viral_2d_result = Youtube::VideoFetcher.call('TTJAvNUdJkA')
  if viral_2d_result.success?
    viral_2d_video.apply_youtube_data(viral_2d_result.data, overwrite: true)
    viral_2d_video.channel ||= octokloof_channel
    viral_2d_video.category ||= antigravity_category
    viral_2d_video.save!
    puts "Synced Video live from YouTube: #{viral_2d_video.title} (#{viral_2d_video.formatted_duration}, #{viral_2d_video.view_count} views)"
  else
    viral_2d_video.title = viral_2d_video.title.presence || 'สกิลฟรี สอนใช้ Google Antigravity ทำคลิปยาว พากย์ไทย'
    viral_2d_video.url = viral_2d_video.url.presence || 'https://www.youtube.com/watch?v=TTJAvNUdJkA'
    viral_2d_video.duration_seconds ||= 497
    viral_2d_video.save!
  end
else
  viral_2d_video.title = viral_2d_video.title.presence || 'สกิลฟรี สอนใช้ Google Antigravity ทำคลิปยาว พากย์ไทย'
  viral_2d_video.url = viral_2d_video.url.presence || 'https://www.youtube.com/watch?v=TTJAvNUdJkA'
  viral_2d_video.duration_seconds ||= 497
  viral_2d_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Install the viral-2d Skill + Ask for 1-Minute Video Ideas',
    timestamp_seconds: 128,
    content: <<~TEXT.strip,
      Install skill "viral-2d.zip"
      ขอไอเดียทำคลิปยาว 1 นาที แบบ 16x9
    TEXT
    notes: 'Two-line first prompt (Thai original, verbatim from the video description and pinned comment). Line 2 translates to "Give me ideas for a 1-minute 16:9 video." The viral-2d skill (HyperFrames + SVG + GSAP) teaches the agent to build 2D cartoon clips that cut every 2-3 seconds. Download: https://drive.google.com/file/d/1HI1OlDJSJR_BivCUnlBzJ9YEAXpOlJb5/view?usp=sharing. Send it with Gemini 4 Hydrogen set to Thinking effort: High. In under 20 seconds it confirms the install, checks the files, and returns five time-coded ideas (time-travel revenge, post-apocalyptic survival, strange horror, dramatic secrets, mysteries); the creator picked idea 3.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Generate Idea 3 with Thai Voiceover from the Clipboard Key',
    timestamp_seconds: 200,
    content: <<~TEXT.strip,
      สร้างไอเดีย 3
      ใช้ API key จาก Clipboard สร้างเสียงด้วย Paxalab
    TEXT
    notes: 'Second prompt (Thai original, verbatim from the video description and pinned comment). Translates to "Create idea 3. Use the API key from the clipboard and generate the voiceover with Paxa Labs." The key is never pasted into the prompt — the agent pulls it from the clipboard. It reads the TTS docs, picks a Thai voice (ตัวอย่างใช้เสียง massaman), requests per-word timing so Thai subtitles and visuals sync, and runs five steps unattended: script + audio, project setup, characters/scenes, audio-synced animation with Thai subtitles, and a pre-render visual check. Sent at 1:44, video finished at 1:52 (~10 min from the first prompt): 18 scenes, 4 sound effects, 17 checkpoints passed. The auto-generated English captions call the TTS service "ElevenLabs" (misheard); the description and pinned comment say Paxa Labs.'
  }
].each do |attrs|
  prompt = viral_2d_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for rurpAjVEo8c...'

ai_studio_vs_ag_video = Video.find_or_initialize_by(youtube_video_id: 'rurpAjVEo8c')
ai_studio_vs_ag_video.channel ||= aiaugmented_channel
ai_studio_vs_ag_video.category ||= ai_studio_category
ai_studio_vs_ag_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  ai_studio_vs_ag_result = Youtube::VideoFetcher.call('rurpAjVEo8c')
  if ai_studio_vs_ag_result.success?
    ai_studio_vs_ag_video.apply_youtube_data(ai_studio_vs_ag_result.data, overwrite: true)
    ai_studio_vs_ag_video.channel ||= aiaugmented_channel
    ai_studio_vs_ag_video.category ||= ai_studio_category
    ai_studio_vs_ag_video.save!
    puts "Synced Video live from YouTube: #{ai_studio_vs_ag_video.title} (#{ai_studio_vs_ag_video.formatted_duration}, #{ai_studio_vs_ag_video.view_count} views)"
  else
    ai_studio_vs_ag_video.title = ai_studio_vs_ag_video.title.presence || 'Google AI Studio vs. Antigravity When to use which? #googleaistudio #googleantigravity'
    ai_studio_vs_ag_video.url = ai_studio_vs_ag_video.url.presence || 'https://www.youtube.com/watch?v=rurpAjVEo8c'
    ai_studio_vs_ag_video.duration_seconds ||= 918
    ai_studio_vs_ag_video.save!
  end
else
  ai_studio_vs_ag_video.title = ai_studio_vs_ag_video.title.presence || 'Google AI Studio vs. Antigravity When to use which? #googleaistudio #googleantigravity'
  ai_studio_vs_ag_video.url = ai_studio_vs_ag_video.url.presence || 'https://www.youtube.com/watch?v=rurpAjVEo8c'
  ai_studio_vs_ag_video.duration_seconds ||= 918
  ai_studio_vs_ag_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'AI Studio: Build the Meridian Coffee Ordering App',
    timestamp_seconds: 108,
    content: 'Create an app for Meridian Attitudes Coffee that allows users to order coffee and snacks. Add their name, the type of milk, and selection from cookies, pastries, and bagels. Include a loyalty point tracker and push notifications for order updates. Use the logo I provided, and use the colors from the logo in the app so that it matches.',
    notes: 'First prompt, sent to Google AI Studio (Build mode) as a rapid-prototyping test. AI Studio returns a single-file front end with an HTML page, TypeScript files, milk/cookie/pastry selectors, a digital tip jar and a mobile-responsive layout. The logo/color line is described just after the main prompt in the video. Use AI Studio for prompt/system-prompt testing, logic experiments and single-file components; it is stateless and gives raw Gemini API access.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'AI Studio: Add Order History from Local Storage',
    timestamp_seconds: 263,
    content: 'Create a new section in the active order tab or a separate view that displays a user\'s past orders history fetched from the local storage allowing them to easily reorder their favorites.',
    notes: 'Follow-up prompt in AI Studio. It adds an order-history view backed by local storage with a reorder shortcut. AI Studio nails the snippet, but you still have to copy it into your editor, fix dependencies and run it yourself — the limitation that motivates moving to Antigravity.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Antigravity /plan: Add a Store Locator with Google Maps',
    timestamp_seconds: 472,
    content: <<~TEXT.strip,
      /plan an additional feature that searches for Meridian Attitudes Coffee locations using the Google Maps API. Then build a new tab with a store searcher.
    TEXT
    notes: 'After exporting the AI Studio project to Antigravity, slash actions become available. This /plan prompt adds a store-locator tab wired to the Google Maps API. Antigravity writes the code, connects the API and renders a working map. (The auto-caption mangles the second line as "build an an tab"; on-screen intent is a new store-searcher tab.) Any other service works too if you have a login or an MCP server.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Antigravity: Add a SQLite Database (Production-Ready Step)',
    timestamp_seconds: 778,
    content: 'Add a SQLite database file called mycoffee.db.',
    notes: 'The "one trick most people miss" for a production-ready app: replace local storage with a real database. This basic prompt makes Antigravity create the SQLite file and a schema covering menu items, stores, customers, orders and entries. Alternatives covered: Postgres in Docker, or Supabase/Neon connected via credentials and REST API. The auto-caption renders the filename as "my coffee"; the exact filename is not shown on screen. Afterward you can ask it things like "list out my menu items" without knowing SQL.'
  }
].each do |attrs|
  prompt = ai_studio_vs_ag_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for 1ZXjvj6vgJI...'

map_shorts_video = Video.find_or_initialize_by(youtube_video_id: '1ZXjvj6vgJI')
map_shorts_video.channel ||= aiquest_channel
map_shorts_video.category ||= antigravity_category
map_shorts_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  map_shorts_result = Youtube::VideoFetcher.call('1ZXjvj6vgJI')
  if map_shorts_result.success?
    map_shorts_video.apply_youtube_data(map_shorts_result.data, overwrite: true)
    map_shorts_video.channel ||= aiquest_channel
    map_shorts_video.category ||= antigravity_category
    map_shorts_video.save!
    puts "Synced Video live from YouTube: #{map_shorts_video.title} (#{map_shorts_video.formatted_duration}, #{map_shorts_video.view_count} views)"
  else
    map_shorts_video.title = map_shorts_video.title.presence || 'Viral Animated Map Shorts for Free in Google Antigravity (Skill Included)'
    map_shorts_video.url = map_shorts_video.url.presence || 'https://www.youtube.com/watch?v=1ZXjvj6vgJI'
    map_shorts_video.duration_seconds ||= 645
    map_shorts_video.save!
  end
else
  map_shorts_video.title = map_shorts_video.title.presence || 'Viral Animated Map Shorts for Free in Google Antigravity (Skill Included)'
  map_shorts_video.url = map_shorts_video.url.presence || 'https://www.youtube.com/watch?v=1ZXjvj6vgJI'
  map_shorts_video.duration_seconds ||= 645
  map_shorts_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Unzip and Install the Map Animation Skill',
    timestamp_seconds: 95,
    content: 'Unzip this file in this folder and install it.',
    notes: 'Way 1 setup: open Google Antigravity, sign in, pick an empty project folder, choose Gemini 4 Hydrogen at high thinking effort (medium also works) and drag the map-animation skill zip into the box, then send this line. Antigravity unpacks the skill, checks your machine, asks to install anything missing, and renders a test video. Tip from the video: switch permission mode from Default to Auto so you are not clicking Allow for every command. The skill itself is in the creator\'s paid Skool community (https://www.skool.com/ai-quest-community-8448/about), not bundled free.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Use the Skill and Pitch 10 Topics',
    timestamp_seconds: 128,
    content: 'Use the map animation short skill. Pitch me 10 topics.',
    notes: 'Start a new conversation after install and send this. The first run also renders one test frame in every style (classic, blueprint, midnight, parchment) so you pick from pictures; the skill remembers your choice. It then returns 10 question-style topics that pass a "can a map explain this?" test. In the video the creator replied with a topic number and a style (e.g. "3, parchment") to start the build.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Switch the Style Later',
    timestamp_seconds: 150,
    content: 'Switch to blueprint.',
    notes: 'The skill remembers your chosen style, so one sentence changes it on later videos (blueprint, midnight, parchment, classic). Same video, different look.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Approve the Fact-Checked Script',
    timestamp_seconds: 196,
    content: 'Looks good.',
    notes: 'Before building, the skill writes the script but first fact-checks every number into a sourced list (Wikipedia, Britannica, ancient writers like Strabo) and flags disagreements. It then stops and waits — nothing renders until you approve. This reply lets it continue to the voice/render step, where it runs four self-checks: route-vs-coastline before rendering, stills of every beat, all frames of the render, and the finished video at 5 fps.'
  }
].each do |attrs|
  prompt = map_shorts_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for K5s5IoJxm40...'

quota_video = Video.find_or_initialize_by(youtube_video_id: 'K5s5IoJxm40')
quota_video.channel ||= mervinpraison_channel
quota_video.category ||= antigravity_category
quota_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  quota_result = Youtube::VideoFetcher.call('K5s5IoJxm40')
  if quota_result.success?
    quota_video.apply_youtube_data(quota_result.data, overwrite: true)
    quota_video.channel ||= mervinpraison_channel
    quota_video.category ||= antigravity_category
    quota_video.save!
    puts "Synced Video live from YouTube: #{quota_video.title} (#{quota_video.formatted_duration}, #{quota_video.view_count} views)"
  else
    quota_video.title = quota_video.title.presence || 'Google Antigravity Guide: Stop Using 4x Quota'
    quota_video.url = quota_video.url.presence || 'https://www.youtube.com/watch?v=K5s5IoJxm40'
    quota_video.duration_seconds ||= 366
    quota_video.save!
  end
else
  quota_video.title = quota_video.title.presence || 'Google Antigravity Guide: Stop Using 4x Quota'
  quota_video.url = quota_video.url.presence || 'https://www.youtube.com/watch?v=K5s5IoJxm40'
  quota_video.duration_seconds ||= 366
  quota_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Read Both Antigravity Quota Bars with /usage',
    timestamp_seconds: 45,
    content: '/usage',
    notes: 'Open Antigravity in your project folder and type slash usage. Checking it costs no quota. Under Gemini Models you see a five-hour limit and a weekly limit; they reset independently, and all Gemini models in the group share both bars, so switching models does not give you a fresh one. From a normal terminal the same thing is: agy -p "/usage".'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Expose the Hidden Thinking Tokens as JSON',
    timestamp_seconds: 208,
    content: 'agy -p "In one sentence, what does requests.get do?" --output-format json | jq',
    notes: 'Step 3: ask for the answer as JSON and read the "thinking_tokens" value in the usage block. Run it once as shown, then once again with --agent reviewer (your custom agent\'s name) added, and compare. In the video the custom agent burned roughly 33,000-47,000 thinking tokens per fresh run while the regular assistant burned zero, which is a more reliable signal than a single quota-bar reading (the bar refills mid-run).'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Run the Custom Agent on the Low Model',
    timestamp_seconds: 249,
    content: 'agy -p "Review structures.py. List at most 3 bugs." --agent reviewer --model gemini-3.8-flash-low',
    notes: 'Step 4: if you still need a custom agent, add --model gemini-3.8-flash-low for simple jobs. In the test it answered in 10.4 s with zero thinking tokens and still returned a numbered bug list. It saves the thinking, not Google\'s higher per-token rate for custom agents.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Rules File (AGENTS.md) Instead of a Custom Agent',
    timestamp_seconds: 287,
    content: <<~TEXT.strip,
      # Code review rules
      You are a careful Python code reviewer.
      Report findings as a numbered list: file:line, the problem, one-line fix.
      Never edit files.
      End every review with the line: REVIEWED BY RULES FILE
    TEXT
    notes: 'Step 5 and Google\'s recommended workaround: save this as AGENTS.md in the project folder, then run the regular assistant from that folder with no --agent option, e.g. agy -p "Review structures.py. List at most 3 bugs." It followed the rules file in 2 of 2 runs and cost the normal rate. A custom agent is only worth the extra quota when it needs its own tools or helpers, which a rules file cannot provide. On paid Google AI plans also set the desktop app\'s credits switch to Never so long jobs wait instead of spending credits.'
  }
].each do |attrs|
  prompt = quota_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for kCt7WNeUy_Y...'

ten_features_video = Video.find_or_initialize_by(youtube_video_id: 'kCt7WNeUy_Y')
ten_features_video.channel ||= siddhcut_channel
ten_features_video.category ||= antigravity_category
ten_features_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  ten_features_result = Youtube::VideoFetcher.call('kCt7WNeUy_Y')
  if ten_features_result.success?
    ten_features_video.apply_youtube_data(ten_features_result.data, overwrite: true)
    ten_features_video.channel ||= siddhcut_channel
    ten_features_video.category ||= antigravity_category
    ten_features_video.save!
    puts "Synced Video live from YouTube: #{ten_features_video.title} (#{ten_features_video.formatted_duration}, #{ten_features_video.view_count} views)"
  else
    ten_features_video.title = ten_features_video.title.presence || 'Google Antigravity Just Changed Everything (10 Features)'
    ten_features_video.url = ten_features_video.url.presence || 'https://www.youtube.com/watch?v=kCt7WNeUy_Y'
    ten_features_video.duration_seconds ||= 505
    ten_features_video.save!
  end
else
  ten_features_video.title = ten_features_video.title.presence || 'Google Antigravity Just Changed Everything (10 Features)'
  ten_features_video.url = ten_features_video.url.presence || 'https://www.youtube.com/watch?v=kCt7WNeUy_Y'
  ten_features_video.duration_seconds ||= 505
  ten_features_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Launch a Parallel Agent Team with /swarm',
    timestamp_seconds: 30,
    content: '/swarm',
    notes: 'Type slash swarm to spin up a coordinated team of separate agents working in parallel on a live visual board: one researches, another drafts/builds files, and an independent fact-checker audits before shipping. Workers waiting for their turn burn zero extra quota, but save it for multi-step builds where accuracy matters and use standard chats for quick edits. Phone remote control and /swarm require the $20 Pro plan.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Interview Me with /grill-me Before Building',
    timestamp_seconds: 118,
    content: <<~TEXT.strip,
      /grill-me Ask me five questions before you start.
    TEXT
    notes: 'Fixes the biggest time sink: one vague prompt, ten minutes of guessing, then twenty minutes fixing the wrong output. /grill-me pops clickable multiple-choice cards that lock down style, layout and requirements in about 20 seconds so the first draft lands close to what you pictured. (The transcript spells it "/grill me"; the command is /grill-me.)'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Ask a Side Question Without Interrupting with /btw',
    timestamp_seconds: 143,
    content: '/btw',
    notes: 'Slash btw ("by the way") opens a side tab for a quick question while a long build keeps running, so your main job is not interrupted. It now supports full multi-turn side chats.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Drive a Live Website with /browser',
    timestamp_seconds: 215,
    content: '/browser',
    notes: 'Opens Antigravity\'s own browser beside the chat. It navigates pages, researches live sites and clicks through web tools it just built so it can visually inspect and fix broken layouts. It hands control back to you at any login screen or sensitive action. Works alongside local files out of the box.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Ask for Its Top Three Visual Fixes',
    timestamp_seconds: 275,
    content: 'What are your top three visual fixes?',
    notes: 'For everyday tools and Chrome extensions the agent prioritizes "working" over "polished." After the first build, inspect it yourself and send this follow-up so Gemini does a visual-polish pass — the video says this single pass makes a huge difference. Run /grill-me upfront first.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Migrate Your Claude Code Settings',
    timestamp_seconds: 445,
    content: 'Migrate my Claude Code settings.',
    notes: 'The 1-prompt migrator: tell Antigravity to migrate your Claude Code settings (also works from Cursor or Codex). Its official migrator scans your old folders without touching a file and wraps everything into one togglable plugin.'
  }
].each do |attrs|
  prompt = ten_features_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for OiV-Ap1ZmxY...'

antigravity_20_video = Video.find_or_initialize_by(youtube_video_id: 'OiV-Ap1ZmxY')
antigravity_20_video.channel ||= mohsin_channel
antigravity_20_video.category ||= antigravity_category
antigravity_20_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  antigravity_20_result = Youtube::VideoFetcher.call('OiV-Ap1ZmxY')
  if antigravity_20_result.success?
    antigravity_20_video.apply_youtube_data(antigravity_20_result.data, overwrite: true)
    antigravity_20_video.channel ||= mohsin_channel
    antigravity_20_video.category ||= antigravity_category
    antigravity_20_video.save!
    puts "Synced Video live from YouTube: #{antigravity_20_video.title} (#{antigravity_20_video.formatted_duration}, #{antigravity_20_video.view_count} views)"
  else
    antigravity_20_video.title = antigravity_20_video.title.presence || 'Google Antigravity 2.0 Review: Is It Actually Worth It?'
    antigravity_20_video.url = antigravity_20_video.url.presence || 'https://www.youtube.com/watch?v=OiV-Ap1ZmxY'
    antigravity_20_video.duration_seconds ||= 469
    antigravity_20_video.save!
  end
else
  antigravity_20_video.title = antigravity_20_video.title.presence || 'Google Antigravity 2.0 Review: Is It Actually Worth It?'
  antigravity_20_video.url = antigravity_20_video.url.presence || 'https://www.youtube.com/watch?v=OiV-Ap1ZmxY'
  antigravity_20_video.duration_seconds ||= 469
  antigravity_20_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Build an Expense Tracker from One Prompt',
    timestamp_seconds: 56,
    content: 'Build an expense tracker with categories, a monthly chart, and data saved in the browser.',
    notes: 'Antigravity 2.0 demo prompt. Instead of dumping code, the agent writes a plan, makes a task list, edits files and runs tests, with plans, task lists and screenshots landing in the right-hand panel. You review and steer rather than type. The full expense tracker source code is offered free in the video description.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Steer the Build by Commenting on the Result',
    timestamp_seconds: 81,
    content: 'Use a bar chart, not a pie chart.',
    notes: 'Antigravity 2.0 lets you comment directly on an output/artifact and the agent fixes it — no digging through files or hunting for the line. This example swaps a pie chart for a bar chart. When done, review every change in one place, commit with Git and run tests in the built-in terminal.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Schedule an Agent to Run While You Sleep',
    timestamp_seconds: 122,
    content: 'Every morning at 9:00, check my project for failing tests and fix them.',
    notes: 'Scheduled tasks wake an agent on a timer. This example runs a daily test-fix job so the work is done before you sit down. It also underpins the "monthly maintenance" income idea: an agent checks a client project every morning, catches errors and fixes the easy ones.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Split the Job Across Agents with /swarm',
    timestamp_seconds: 131,
    content: '/swarm',
    notes: 'A coordinator splits the job between worker agents, each in its own copy of the code so they do not step on each other; verifier agents test everything and push back when something is wrong. Still in preview, but it feels like a small dev team for the price of one app.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Open the Browser for Testing with /browser',
    timestamp_seconds: 302,
    content: '/browser',
    notes: 'In 2.0 the agent no longer opens the browser on its own. Type slash browser when you want it to test the app in the browser. Also noted in the review: 2.0 has no code editor, so keep the old IDE installed for the moments you want to fix a line yourself.'
  }
].each do |attrs|
  prompt = antigravity_20_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for Xj8qsdO79SU...'

rate_limit_video = Video.find_or_initialize_by(youtube_video_id: 'Xj8qsdO79SU')
rate_limit_video.channel ||= surya_channel
rate_limit_video.category ||= antigravity_category
rate_limit_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  rate_limit_result = Youtube::VideoFetcher.call('Xj8qsdO79SU')
  if rate_limit_result.success?
    rate_limit_video.apply_youtube_data(rate_limit_result.data, overwrite: true)
    rate_limit_video.channel ||= surya_channel
    rate_limit_video.category ||= antigravity_category
    rate_limit_video.save!
    puts "Synced Video live from YouTube: #{rate_limit_video.title} (#{rate_limit_video.formatted_duration}, #{rate_limit_video.view_count} views)"
  else
    rate_limit_video.title = rate_limit_video.title.presence || 'Google Antigravity Rate Limit? 5 Fixes That Saved Me 4X'
    rate_limit_video.url = rate_limit_video.url.presence || 'https://www.youtube.com/watch?v=Xj8qsdO79SU'
    rate_limit_video.duration_seconds ||= 704
    rate_limit_video.save!
  end
else
  rate_limit_video.title = rate_limit_video.title.presence || 'Google Antigravity Rate Limit? 5 Fixes That Saved Me 4X'
  rate_limit_video.url = rate_limit_video.url.presence || 'https://www.youtube.com/watch?v=Xj8qsdO79SU'
  rate_limit_video.duration_seconds ||= 704
  rate_limit_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Read Both Quota Bars with /usage',
    timestamp_seconds: 293,
    content: '/usage',
    notes: 'Fix 1. In the app the quota lives on the Settings page; in the CLI type slash usage. Checking it costs no quota. On Pro and Ultra the limit refreshes every five hours with a weekly cap on top, and all Gemini models share the same bucket. The limit follows how much work the agent does, not how many messages you send.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'See What Is Eating the Request with /context',
    timestamp_seconds: 302,
    content: '/context',
    notes: 'Fix 1 continued. Slash context breaks a request into your chat, your rules, your tools and your skills so you can see what is really filling the context window. Use it whenever quota disappears without an obvious reason.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Match Thinking Effort to the Job',
    timestamp_seconds: 313,
    content: 'Use low effort for this quick edit.',
    notes: 'Fix 2. Neon thinks at low, medium, high or extra and the default is medium; on the creator\'s Mac it was sitting on high. Thinking is never cached, so it is billed in full every turn. Pick low for quick edits, medium for everyday work and high only for genuinely hard jobs. In the CLI the control is the effort setting.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Turn Off Unused MCP Servers',
    timestamp_seconds: 340,
    content: 'Turn off the MCP servers I am not using.',
    notes: 'Fix 3. Every MCP server you plug in adds something to the top of every request. Google\'s guidance is to disable the ones you are not using under Customizations > Installed. Do it between chats, not mid-chat, because changing the top of the request breaks the cache and everything after it is read fresh.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Stay in the Same Chat While on the Same Task',
    timestamp_seconds: 374,
    content: 'Keep working in this chat instead of starting a new one.',
    notes: 'Problem 2. Starting fresh for everything sounds clean, but every new chat begins cold at full price. In the creator\'s test a new chat per job used at least four times more quota. Stay in the chat while you are still working on the same thing and only open a new chat when you genuinely switch to a different task.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Point at the File Instead of Pasting It',
    timestamp_seconds: 391,
    content: '@path/to/file',
    notes: 'Problem 2 continued. Anything you paste stays in the chat and is resent with every later message. Do not dump a whole error log; type at to reference the file, or select only the lines you care about and press Cmd+L (Ctrl+L on Windows) to add the selection.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Ask Side Questions with /btw',
    timestamp_seconds: 405,
    content: '/btw',
    notes: 'Problem 2 continued. Type slash btw for a quick question while the agent is working. It answers on the side and the question never enters the main chat, so the chat does not grow and the cache keeps working.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Undo Instead of Arguing with the Agent',
    timestamp_seconds: 422,
    content: 'Undo to this point.',
    notes: 'Problem 2 continued. If the agent goes somewhere you do not like, do not keep arguing: every message of that argument stays in the chat and keeps costing tokens. Hover the message and choose undo to this point so it is as if the detour never happened.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Compact Manually with a Focus',
    timestamp_seconds: 448,
    content: '/compact keep the key decisions, the file paths and the failing tests, then do the next step.',
    notes: 'Problem 3. Antigravity auto-compacts when the chat nears the model limit, sometimes mid-work. You can compact yourself and tell it what to keep; this is close to the example in Google\'s own docs. Name the decisions, file paths and failing tests that matter.'
  },
  {
    position: 10,
    prompt_type: 'text',
    title: 'Use Orchestrator Instead of Switching Models',
    timestamp_seconds: 493,
    content: 'Use orchestrator mode.',
    notes: 'Problem 4. Every model has its own cache, so flipping to Hydrogen for one question and back pays full price for nothing. Orchestrator has Neon plan once, then Hydrogen does the edits back to back so its cache stays warm and hands back to Neon once at the end. Google calls it the recommended default for most work; in its notebook a stable start plus orchestrator made the same 12-step job about five times cheaper, finished around 19% faster and used around 24% less quota.'
  },
  {
    position: 11,
    prompt_type: 'text',
    title: 'Audit GEMINI.md: Stable, Short, Nothing That Changes',
    timestamp_seconds: 568,
    content: 'Audit my GEMINI.md. Keep only stable rules that never change, like how I like to work and my project rules. Move anything that changes, such as a to-do list, today\'s date or turn numbers, into a separate file, and keep the file under one screen.',
    notes: 'Problem 5 and the most important fix. GEMINI.md sits near the top of every request, so if anything near the top changes, everything after it is read fresh. In Google\'s notebook one small line at the very top with the turn number and a timestamp took the cache from 86% to zero on every turn. Keep GEMINI.md stable and short. Put rules you only need sometimes in their own file in the rules folder with the trigger set to model decision, and step-by-step routines in a skill, so the agent only sees a one-line description until it needs the full thing. Always-on rules share a cap of about 20,000 tokens; go over it and the biggest files get reduced to just a pointer.'
  }
].each do |attrs|
  prompt = rate_limit_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for Ln9qra__GYs...'

automated_editor_video = Video.find_or_initialize_by(youtube_video_id: 'Ln9qra__GYs')
automated_editor_video.channel ||= danbuica_channel
automated_editor_video.category ||= antigravity_category
automated_editor_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  automated_editor_result = Youtube::VideoFetcher.call('Ln9qra__GYs')
  if automated_editor_result.success?
    automated_editor_video.apply_youtube_data(automated_editor_result.data, overwrite: true)
    automated_editor_video.channel ||= danbuica_channel
    automated_editor_video.category ||= antigravity_category
    automated_editor_video.save!
    puts "Synced Video live from YouTube: #{automated_editor_video.title} (#{automated_editor_video.formatted_duration}, #{automated_editor_video.view_count} views)"
  else
    automated_editor_video.title = automated_editor_video.title.presence || 'I Fully Automated Video Editing with Antigravity (Full Setup)'
    automated_editor_video.url = automated_editor_video.url.presence || 'https://www.youtube.com/watch?v=Ln9qra__GYs'
    automated_editor_video.duration_seconds ||= 1191
    automated_editor_video.save!
  end
else
  automated_editor_video.title = automated_editor_video.title.presence || 'I Fully Automated Video Editing with Antigravity (Full Setup)'
  automated_editor_video.url = automated_editor_video.url.presence || 'https://www.youtube.com/watch?v=Ln9qra__GYs'
  automated_editor_video.duration_seconds ||= 1191
  automated_editor_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Talk to the Editor While Filming: Zoom In',
    timestamp_seconds: 0,
    content: 'Editor, zoom in on me.',
    notes: 'This video was edited entirely by Gemini inside Antigravity. You can give editing instructions out loud while filming and the editor hears them. This exact line opens the finished video.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Freeze the Frame and Count the Retakes',
    timestamp_seconds: 60,
    content: "Editor, freeze the frame right now and show me how many retakes you've cut from this video.",
    notes: 'Because it understands what you say throughout the video, you can ask for on-screen proof like a retake count. It cuts retakes and retries itself based on rules you refine plus instructions you give while filming.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Set Up the Editor with the setup-editor Skill',
    timestamp_seconds: 217,
    content: '/setup-editor',
    notes: 'After downloading Antigravity and the free Gemini video editor template from the school community, add the template folder as a project, then call the skill. It installs Python and Remotion, benchmarks your hardware and asks setup questions.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Ask Gemini to Audit a Downloaded Project First',
    timestamp_seconds: 241,
    content: 'Is everything in this project safe?',
    notes: 'Before running downloaded files, open a new session and ask this. In the video Gemini replies that there is no malicious code or backdoors, no dangerous execution, no prompt injection and clean dependencies. The creator recommends doing this for everything you download online.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Describe Your Typical Recording Setup',
    timestamp_seconds: 313,
    content: 'My typical recordings are a talking head video, a screen recording video, and an audio file.',
    notes: 'The setup asks what your usual source files are. This three-file setup is the creator\'s; you do not need the exact same one, just tell it the setup you use most often. Then give where raw recordings live, typical finished length and whether you publish vertical shorts.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Choose Layout, Borders and Pacing in Setup',
    timestamp_seconds: 387,
    content: 'Use option C: full screen studio shot for intros and explanations, switching to A or B during demos. Add glowing borders, but show me before I make a decision. Go at a snappy tutorial pace.',
    notes: 'Answer the setup\'s visual questions in plain English. Option C combines the full-screen studio shot with switching to picture-in-picture layouts during demos. You can also ask for pacing and privacy-blur preferences, and it builds visual previews before locking the style.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Ask to See Every Visual Option Before Deciding',
    timestamp_seconds: 425,
    content: 'Show me all options visually.',
    notes: 'When setup asks how you want your visuals to look, ask for visual options instead of guessing from text. It shows previews and carousels of each style so you can pick by sight.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Research a Custom Animation Style',
    timestamp_seconds: 469,
    content: "I need more style choices and more types of animations for each style. Do some research on what works in existing videos that do amazingly well. Don't copy other people; turn them into our own. Use these colors (list your primary color and a supporting one).",
    notes: 'The creator pushed beyond the default styles here. It returned four directions and several animation types; he picked direction C and asked for more animations on top. Research is scoped to what already performs well, then adapted rather than copied.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Pick a Direction and Keep the Visual Style',
    timestamp_seconds: 497,
    content: "Go with direction C, but I don't like the actual animations you put on there. I like the visual style.",
    notes: 'Separate the look from the motion. You can accept the overall visual direction while rejecting individual animations, and it will rebuild them. Drop the behavior that feels like a software dashboard and describe the feeling you want instead.'
  },
  {
    position: 10,
    prompt_type: 'text',
    title: 'Fix Basic Animations and Add Parallax Chapter Cards',
    timestamp_seconds: 550,
    content: 'The animations feel too basic. For the chapter cards, make the background move like a parallax.',
    notes: 'After the first pass he found some animations too simple. Instead of copying examples, he asked for better motion from scratch. The chapter-card parallax landed well, and all approved animations are saved and reused across future videos. Give it specific examples if you want it to match something precisely.'
  },
  {
    position: 11,
    prompt_type: 'text',
    title: 'Let It Connect the Music MCP Itself',
    timestamp_seconds: 653,
    content: "Can't you connect the MCP yourself here?",
    notes: 'For music and sound effects, option one is an audio MCP server such as Epidemic Sound. If it says the MCP is not connected, ask it to connect itself; after a login and app restart, go to Customizations > Installed > MCP servers, click authenticate, open the browser window, log in and paste the code back into Antigravity.'
  },
  {
    position: 12,
    prompt_type: 'text',
    title: 'Edit a Real Video from Its File Path',
    timestamp_seconds: 705,
    content: 'Edit this video here. [paste the full path to your raw video]',
    notes: 'Open a new session in the video editor project, copy the raw file path from your file explorer and paste it with this instruction. It returns a 720p draft first, which takes a few hours; leave the PC on and set Antigravity to Turbo. The example cut a 58-minute raw video down to 8:47.'
  },
  {
    position: 13,
    prompt_type: 'text',
    title: 'Give Editor Notes on the Draft',
    timestamp_seconds: 781,
    content: "I don't like the animations. Do more research on better ones; ours are really boring and look beginner-made. I can't hear any sound effect in the background and my screen looks stretched out. Give me a few options before running. I also need more motion animations throughout the video, not repeating the same exact ones.",
    notes: 'Talk to it like a human video editor. List each problem plainly and ask for options before a full re-render. This covers animation quality, missing sound effects, a stretched screen and repetitive motion in one pass.'
  },
  {
    position: 14,
    prompt_type: 'text',
    title: 'Cut a Specific Line by Timestamp',
    timestamp_seconds: 815,
    content: 'At 1:08, cut that line.',
    notes: 'Cite the timestamp and say what to remove; it can cut by line, just as you would brief a human editor. This is also how you fix parts the first pass cut wrong.'
  },
  {
    position: 15,
    prompt_type: 'text',
    title: 'Lock the Style and Export in 4K',
    timestamp_seconds: 908,
    content: 'Go with option A, light mode. I fixed the audio library. Export the video in 4K directly.',
    notes: 'The first iteration is deliberately 720p for speed. Once the draft and animations are right, tell it to use the chosen option and export the 4K master directly; the second render is faster because the video is already cut and transcribed.'
  },
  {
    position: 16,
    prompt_type: 'text',
    title: 'Save the Style as Default and Skip Cleanup',
    timestamp_seconds: 1014,
    content: 'Do not clean up yet because we still need it for shorts. Save this as the default and skip the YouTube description.',
    notes: 'After the final pass it offers cleanup, saving the light-mode animation option as the default, and generating a YouTube description with chapters, SEO tags and a pinned comment. Keep the working files until you have pulled your shorts, then save the style as the default so future edits reuse it.'
  },
  {
    position: 17,
    prompt_type: 'text',
    title: 'Make Shorts from the Finished Long Video',
    timestamp_seconds: 1036,
    content: 'We skipped shorts in the setup. Let us do them now. Use the video we just edited. Find the three moments that work best on their own as shorts and tell me why you picked each one. Then show me two or three style options for them, layout and captions, as stills before you build anything.',
    notes: 'This is why cleanup was skipped. It picks the best standalone moments, explains the choice, then shows still style options first. After choosing option B, it rendered the first two in a few minutes, producing a YouTube Shorts version and an Instagram Reels/TikTok version with a different ending. It can also build shorts directly from original footage without a long video.'
  }
].each do |attrs|
  prompt = automated_editor_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for 04IqH38SlOI...'

surfaces_video = Video.find_or_initialize_by(youtube_video_id: '04IqH38SlOI')
surfaces_video.channel ||= googleantigravity_channel
surfaces_video.category ||= antigravity_category
surfaces_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  surfaces_result = Youtube::VideoFetcher.call('04IqH38SlOI')
  if surfaces_result.success?
    surfaces_video.apply_youtube_data(surfaces_result.data, overwrite: true)
    surfaces_video.channel ||= googleantigravity_channel
    surfaces_video.category ||= antigravity_category
    surfaces_video.save!
    puts "Synced Video live from YouTube: #{surfaces_video.title} (#{surfaces_video.formatted_duration}, #{surfaces_video.view_count} views)"
  else
    surfaces_video.title = surfaces_video.title.presence || 'Which Antigravity surface should I use? 2.0 vs CLI vs IDE vs SDK'
    surfaces_video.url = surfaces_video.url.presence || 'https://www.youtube.com/watch?v=04IqH38SlOI'
    surfaces_video.duration_seconds ||= 1116
    surfaces_video.save!
  end
else
  surfaces_video.title = surfaces_video.title.presence || 'Which Antigravity surface should I use? 2.0 vs CLI vs IDE vs SDK'
  surfaces_video.url = surfaces_video.url.presence || 'https://www.youtube.com/watch?v=04IqH38SlOI'
  surfaces_video.duration_seconds ||= 1116
  surfaces_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Scaffold a Next.js + Worker Monorepo',
    timestamp_seconds: 61,
    content: 'Create me a monorepo scaffolding. A client that is a Next.js app for this companion app that uses the src directory, React, TypeScript and Tailwind, and then a worker directory that is empty for now.',
    notes: 'After onboarding Antigravity 2.0 and installing skills (notably the Antigravity SDK skill), create the project and send this. It asks permission before running terminal commands and shows an implementation plan; review it before proceeding. Turn on system notifications so it can ping you when the agent is ready.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Document the Wikipedia Geolocation API',
    timestamp_seconds: 214,
    content: 'Put together an artifact documenting the Wikipedia geolocation search API that I can take a list of coordinates and a number of results and turn it into an array of articles that are near those coordinates, with some radius filtering the results. I want to use this to find points of interest around my coordinates. Put together an artifact describing what this API does, and include a sample curl request on how it works and how I can test it. Run it for me so I can see some examples of it working.',
    notes: 'Sent through voice mode, the fastest way to get context into the agent. The voice capability understands technical vocabulary, so API is spelled correctly and run-on sentences are rewritten. The agent researches the API online, tests it in its own sandbox and returns a guide plus an example usage script.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Make a Python Geolocation Util',
    timestamp_seconds: 289,
    content: 'Make a util in Python in the worker directory that takes in coordinates, a radius, and a max search results arg. Just make the util.',
    notes: 'Creates a util library the app can use. Review the changes in the Antigravity 2.0 artifact pane or open the file in the IDE; both let you browse the workspace.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Provision a SQLite Database with Two Tables',
    timestamp_seconds: 346,
    content: 'Make a database directory that has a SQLite database with two tables. I want to store a list of Wikipedia articles with their coordinates and some details that we can get in the API, and associate each point of interest with a group. The group should be something like a city, so if I put in Rome as a city, I should have many entries of articles associated with that city. Tell me how I can make and provision this database.',
    notes: 'Sent in voice mode while the previous command runs in the background. With Gemini 3.5 Flash on a medium thought setting the agent moves fast. Review the provisioning plan and press proceed.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Look Up and Install the Antigravity CLI',
    timestamp_seconds: 389,
    content: 'Go to the documentation and look up exactly how to install the Antigravity CLI, then install the CLI for me.',
    notes: 'Cross-surface setup: 2.0 reads the docs and installs the CLI itself. After it runs the bash command, open a new terminal, run agy login, choose a theme, accept privacy policies, trust the directory and paste your authentication key.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Build a Custom City Agent with the Antigravity SDK',
    timestamp_seconds: 485,
    content: 'Create an Antigravity SDK Python script in the worker directory that takes in a city name as a script argument and runs the Antigravity SDK to populate the SQLite DB with article entries for that city. It should have a custom tool that uses the Wikipedia query tool and have a system prompt that tells it its goal is to find interesting articles for that city and add them to the SQLite DB. Specify the path and how to add the items to the DB.',
    notes: 'Shows the SDK: the Antigravity agent can be called from Python with your own custom tools and system instruction. The agent finds the Antigravity SDK skill installed during onboarding, reads it and writes the file. The result is a custom agent plus tools in roughly a couple hundred lines.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Ask Which Env Var Holds the SDK API Key',
    timestamp_seconds: 555,
    content: 'Which environment variable should I populate my API key for the SDK?',
    notes: 'Ask the agent for the exact variable name, get a Gemini API key, put it in your environment so the SDK agent can call the model, then have the CLI run the script.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Populate Several Cities via the CLI',
    timestamp_seconds: 600,
    content: "Run the city agent.py to populate the DB with a couple of cities. Florence, Lucerne, Tokyo to start. Let's populate 30 to 40 points of interest for each city for now.",
    notes: 'Run this through the Antigravity CLI. It reads the file, works out how to connect to the database and asks permission before certain commands. Ask about progress at any time while the spawned terminal jobs run in the background; each city ended up with roughly 40 entries.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Build the Three-Page Travel Companion UI',
    timestamp_seconds: 666,
    content: "Let's build our travel companion UI. It should have three main pages. A home page that browses the available groups in the SQLite DB; a city page that shows a sidebar of articles and points of interest on the left and a map with pins for all the locations, where clicking a pin shows a pop-up of the city to read a bit more and clicking that brings up the article page; and an article page that shows all information about that point of interest using the Wikipedia API.",
    notes: 'Sent from the IDE sidebar after dragging in the working directory. The same agent, models, terminal policies and permissions work across 2.0, CLI and IDE. Approve IDE notifications because the agent is running asynchronous commands.'
  },
  {
    position: 10,
    prompt_type: 'text',
    title: 'Inspect the Raw Rows as a Table',
    timestamp_seconds: 747,
    content: 'Can you show me some samples of the table so I can see what the raw data looks like? I want to see it in table format, not JSON.',
    notes: 'The CLI uses the conversation history and its database connection to summarize the rows and prints a compact table plus some images.'
  },
  {
    position: 11,
    prompt_type: 'text',
    title: 'Add More Articles to a City',
    timestamp_seconds: 796,
    content: 'Can we add more to Rome? There should be at least the Pantheon, Trevi Fountain and Roman Forum. I want at least 30 items added.',
    notes: 'Multi-surface loop: the CLI invokes another agent through the Antigravity SDK to add 30-plus items. In the video it added 43 points of interest and the missing Pantheon appeared in the app.'
  },
  {
    position: 12,
    prompt_type: 'text',
    title: 'Ask a Side Question Without Stopping with /btw',
    timestamp_seconds: 815,
    content: '/btw What else did you add for Tokyo? What are some of the notable items?',
    notes: 'Slash btw explores a side question without pausing the main agentic execution. It answered with landmarks such as Shinjuku Station, Shinjuku Central Park and the Japanese Sword Museum; press Escape to dismiss it and return to the main conversation.'
  },
  {
    position: 13,
    prompt_type: 'text',
    title: 'Find the Navbar File to Edit It Yourself',
    timestamp_seconds: 884,
    content: 'Where is the nav bar code?',
    notes: 'Instead of always prompting a change, ask where a file lives and edit it yourself. The agent pointed to client/src/components/navbar.tsx; he opened it from the link and deleted the unnecessary GitHub and home buttons.'
  },
  {
    position: 14,
    prompt_type: 'text',
    title: 'Find the Footer File and Use Autocomplete',
    timestamp_seconds: 913,
    content: 'What about the footer?',
    notes: 'Same workflow: locate the file (the home page footer is in page.tsx), then type it by hand to show how fast IDE autocomplete is at suggesting the change.'
  },
  {
    position: 15,
    prompt_type: 'text',
    title: 'Get One Command to Run the City Agent',
    timestamp_seconds: 1001,
    content: 'Give me one command that I can use to run this agent.',
    notes: 'He then ran cityagent.py with Princeton and watched a live SDK invocation use Gemini Flash to crawl for Wikipedia articles and add them to the database across dozens of steps. The same SDK file can be run by hand or invoked by the agent.'
  }
].each do |attrs|
  prompt = surfaces_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for D_MjQdXBuHM...'

stickman_video = Video.find_or_initialize_by(youtube_video_id: 'D_MjQdXBuHM')
stickman_video.channel ||= ranasvfx_channel
stickman_video.category ||= antigravity_category
stickman_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  stickman_result = Youtube::VideoFetcher.call('D_MjQdXBuHM')
  if stickman_result.success?
    stickman_video.apply_youtube_data(stickman_result.data, overwrite: true)
    stickman_video.channel ||= ranasvfx_channel
    stickman_video.category ||= antigravity_category
    stickman_video.save!
    puts "Synced Video live from YouTube: #{stickman_video.title} (#{stickman_video.formatted_duration}, #{stickman_video.view_count} views)"
  else
    stickman_video.title = stickman_video.title.presence || 'I Make Viral Nvidia Stickman Videos for FREE with Google Antigravity (FREE PLUGIN)'
    stickman_video.url = stickman_video.url.presence || 'https://www.youtube.com/watch?v=D_MjQdXBuHM'
    stickman_video.duration_seconds ||= 578
    stickman_video.save!
  end
else
  stickman_video.title = stickman_video.title.presence || 'I Make Viral Nvidia Stickman Videos for FREE with Google Antigravity (FREE PLUGIN)'
  stickman_video.url = stickman_video.url.presence || 'https://www.youtube.com/watch?v=D_MjQdXBuHM'
  stickman_video.duration_seconds ||= 578
  stickman_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Run the Nvidia Stickman Master Prompt',
    timestamp_seconds: 168,
    content: '[Paste the full master prompt from the video description]',
    notes: 'Download the plugin, the master prompt .md and the extraction prompt from the description. Select Gemini 3 Hydrogen with thinking level Extra High, create a folder, add the three files and select that folder in Antigravity. Upload the plugin and master prompt .md, paste the full master prompt, set permission to Auto and run. It installs Remotion, Node.js, React and Three.js. Antigravity is not a video generator: it writes code and Remotion renders it frame by frame into an MP4.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Pick the First Topic',
    timestamp_seconds: 244,
    content: 'first topic',
    notes: 'Stage 1. It offers a few NVIDIA trending topics; choose the first or ask for more. It then does deep research on NVIDIA trending news and moves to the next stage.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Choose Topic Number One',
    timestamp_seconds: 267,
    content: '1',
    notes: 'Stage 2. It lists 10 topics and categories (for example NVIDIA next-gen chip). Type the number of the topic; it deep-researches that story and writes research.md (the video example was how NVIDIA lost 2.7 trillion in seven weeks).'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Continue to the Next Stage',
    timestamp_seconds: 291,
    content: 'next',
    notes: 'Stage 3. Review the research summary and key points it wrote, then run this to continue.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Choose a Two-Minute Video',
    timestamp_seconds: 304,
    content: '1',
    notes: 'Stage 4. Choose the video length; option 1 is a two-minute video, but any length works. It then writes the script word for word.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Fix an Empty Script File',
    timestamp_seconds: 322,
    content: 'This file is missing, fix it.',
    notes: 'Stage 5. If script.txt is empty, drag the file into the chat and say it is missing; Antigravity analyzes and repairs it. Then copy the full script into a text-to-speech tool such as ElevenLabs, pick a voice, generate and download the voiceover.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Upscale the Person Image with ChatGPT',
    timestamp_seconds: 403,
    content: 'Make it high resolution.',
    notes: 'Stage 6 support step. Find a front-facing person image on Google, save it, drop it into ChatGPT and ask this, then download it. Rename each image exactly as Antigravity shows so the agent recognizes the person or brand.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Provide the Visual Assets and Voiceover',
    timestamp_seconds: 470,
    content: 'next',
    notes: 'Stage 6 material list needs three real-person images, three brand logos and the voiceover. Put the images in the assets folder, zip them and rename the archive to "six visual files"; rename the voiceover file "voiceover". Drag both into the chat and run next. AI-painted backgrounds are optional because Antigravity can generate them itself.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Start the Render',
    timestamp_seconds: 486,
    content: 'start',
    notes: 'Stage 7 checklist. Confirm nothing is missing, then run start. It analyzes the voiceover and images and renders the full video with Remotion; this can take several minutes depending on voiceover length. For long voiceovers, split the voiceover and script into parts, render each and join them with a free editor like CapCut.'
  },
  {
    position: 10,
    prompt_type: 'text',
    title: 'Generate Three Thumbnails',
    timestamp_seconds: 544,
    content: 'next',
    notes: 'Stage 8 is the completed video; open it to review the exact result. Stage 9 generates three custom thumbnails using code, not an image generation tool; click any one to preview it.'
  },
  {
    position: 11,
    prompt_type: 'text',
    title: 'Move to Revisions',
    timestamp_seconds: 561,
    content: 'next',
    notes: 'Stage 10 lets you revise the video, thumbnail or anything else before finishing.'
  }
].each do |attrs|
  prompt = stickman_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

webtechknowledge_channel = Channel.where('LOWER(handle) = ?', '@webtechknowledge').first ||
                           Channel.find_by(youtube_channel_id: 'UCeNYDojo4nU2sbHz1sMsBXw')

if webtechknowledge_channel.nil?
  webtechknowledge_channel = Channel.new(
    handle: '@WebTechKnowledge',
    name: 'Web Tech Knowledge',
    youtube_channel_id: 'UCeNYDojo4nU2sbHz1sMsBXw',
    url: 'https://www.youtube.com/@WebTechKnowledge',
    description: 'Beginner-friendly tutorials on web development, AI tools and coding.'
  )
  if Youtube::ChannelFetcher.configured?
    webtechknowledge_channel_result = Youtube::ChannelFetcher.call('UCeNYDojo4nU2sbHz1sMsBXw')
    webtechknowledge_channel.apply_youtube_data(webtechknowledge_channel_result.data, overwrite: true) if webtechknowledge_channel_result.success?
  end
  webtechknowledge_channel.save!
  puts "Seeded Channel: #{webtechknowledge_channel.handle} (#{webtechknowledge_channel.name})"
end

puts 'Seeding YT-Videos Video & Prompts for itbm6P33s2Y...'

beginner_guide_video = Video.find_or_initialize_by(youtube_video_id: 'itbm6P33s2Y')
beginner_guide_video.channel ||= webtechknowledge_channel
beginner_guide_video.category ||= antigravity_category
beginner_guide_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  beginner_guide_result = Youtube::VideoFetcher.call('itbm6P33s2Y')
  if beginner_guide_result.success?
    beginner_guide_video.apply_youtube_data(beginner_guide_result.data, overwrite: true)
    beginner_guide_video.channel ||= webtechknowledge_channel
    beginner_guide_video.category ||= antigravity_category
    beginner_guide_video.save!
    puts "Synced Video live from YouTube: #{beginner_guide_video.title} (#{beginner_guide_video.formatted_duration}, #{beginner_guide_video.view_count} views)"
  else
    beginner_guide_video.title = beginner_guide_video.title.presence || 'Google Antigravity Complete Beginner Guide.'
    beginner_guide_video.url = beginner_guide_video.url.presence || 'https://www.youtube.com/watch?v=itbm6P33s2Y'
    beginner_guide_video.duration_seconds ||= 479
    beginner_guide_video.save!
  end
else
  beginner_guide_video.title = beginner_guide_video.title.presence || 'Google Antigravity Complete Beginner Guide.'
  beginner_guide_video.url = beginner_guide_video.url.presence || 'https://www.youtube.com/watch?v=itbm6P33s2Y'
  beginner_guide_video.duration_seconds ||= 479
  beginner_guide_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Schedule a Morning Summary of Changes',
    timestamp_seconds: 316,
    content: 'Give me a morning summary of yesterday\'s changes.',
    notes: 'Automations run a prompt on a schedule. Build one by hand with New or create it with a prompt like this; it is the example used for a recurring morning summary of what changed yesterday.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Build a Responsive Portfolio Website',
    timestamp_seconds: 408,
    content: 'Create a creative, modern, professional and fully responsive portfolio website from scratch.',
    notes: 'Main project prompt after opening a new portfolio folder as the project. Antigravity may ask which programming language or technology and which visual design aesthetic you prefer; if unsure, choose the recommended option. When generation finishes, open index.html (or the equivalent main file) in the project panel to preview it.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Customize the Generated Portfolio',
    timestamp_seconds: 468,
    content: 'Customize the text, image, colors, sections and contact information to match my personal brand.',
    notes: 'After the first version is generated, use a follow-up prompt (or edit the files directly) to replace the placeholder copy and visuals. This is the final step of the beginner walkthrough.'
  }
].each do |attrs|
  prompt = beginner_guide_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for kcMdgHQNDkM...'

ide_vs_desktop_video = Video.find_or_initialize_by(youtube_video_id: 'kcMdgHQNDkM')
ide_vs_desktop_video.channel ||= webtechknowledge_channel
ide_vs_desktop_video.category ||= antigravity_category
ide_vs_desktop_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  ide_vs_desktop_result = Youtube::VideoFetcher.call('kcMdgHQNDkM')
  if ide_vs_desktop_result.success?
    ide_vs_desktop_video.apply_youtube_data(ide_vs_desktop_result.data, overwrite: true)
    ide_vs_desktop_video.channel ||= webtechknowledge_channel
    ide_vs_desktop_video.category ||= antigravity_category
    ide_vs_desktop_video.save!
    puts "Synced Video live from YouTube: #{ide_vs_desktop_video.title} (#{ide_vs_desktop_video.formatted_duration}, #{ide_vs_desktop_video.view_count} views)"
  else
    ide_vs_desktop_video.title = ide_vs_desktop_video.title.presence || 'Google Antigravity IDE vs Desktop App | How to Download & Which One Is Better?'
    ide_vs_desktop_video.url = ide_vs_desktop_video.url.presence || 'https://www.youtube.com/watch?v=kcMdgHQNDkM'
    ide_vs_desktop_video.duration_seconds ||= 402
    ide_vs_desktop_video.save!
  end
else
  ide_vs_desktop_video.title = ide_vs_desktop_video.title.presence || 'Google Antigravity IDE vs Desktop App | How to Download & Which One Is Better?'
  ide_vs_desktop_video.url = ide_vs_desktop_video.url.presence || 'https://www.youtube.com/watch?v=kcMdgHQNDkM'
  ide_vs_desktop_video.duration_seconds ||= 402
  ide_vs_desktop_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Create an index.html File to Start Building',
    timestamp_seconds: 360,
    content: 'Create an index.html file for me.',
    notes: 'The only build prompt in this explainer. Open or add a project folder in the Antigravity IDE, pick a Gemini model (the video shows Gemini 3.8 Flash, and you can switch models), then ask it to create the file. It generates index.html, which you can open and start building in. The rest of the video compares the IDE with the desktop App: the IDE is a VS Code-like editor with extensions, while the desktop App has only chat/model picking and an Open IDE button.'
  }
].each do |attrs|
  prompt = ide_vs_desktop_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for w4KktYanGhg...'

stickman_video = Video.find_or_initialize_by(youtube_video_id: 'w4KktYanGhg')
stickman_video.channel ||= webtechknowledge_channel
stickman_video.category ||= antigravity_category
stickman_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  stickman_result = Youtube::VideoFetcher.call('w4KktYanGhg')
  if stickman_result.success?
    stickman_video.apply_youtube_data(stickman_result.data, overwrite: true)
    stickman_video.channel ||= webtechknowledge_channel
    stickman_video.category ||= antigravity_category
    stickman_video.save!
    puts "Synced Video live from YouTube: #{stickman_video.title} (#{stickman_video.formatted_duration}, #{stickman_video.view_count} views)"
  else
    stickman_video.title = stickman_video.title.presence || 'I Made a Viral Stickman Video with AI for FREE (Google Antigravity)'
    stickman_video.url = stickman_video.url.presence || 'https://www.youtube.com/watch?v=w4KktYanGhg'
    stickman_video.duration_seconds ||= 296
    stickman_video.save!
  end
else
  stickman_video.title = stickman_video.title.presence || 'I Made a Viral Stickman Video with AI for FREE (Google Antigravity)'
  stickman_video.url = stickman_video.url.presence || 'https://www.youtube.com/watch?v=w4KktYanGhg'
  stickman_video.duration_seconds ||= 296
  stickman_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Install the Video-Making Skills',
    timestamp_seconds: 83,
    content: 'Install these skills in Antigravity: [paste the skill links].',
    notes: 'Copy the skill links, then tell Antigravity to install them; it downloads and registers them automatically. The video installs five: a Three.js skill, a Claude Code video-editing skill, an REA video-editing skill, a cinematic skill, and a web app testing skill. Reload or start a new conversation afterward so the skills are active.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Recreate the Reference Style as style.md',
    timestamp_seconds: 162,
    content: 'Watch the reference video carefully. I want to recreate its exact visual style. Write a detailed style.md with the instructions so it can be reused.',
    notes: 'First attach two or three downloaded reference videos from the target channel (plus icon > files), then send this. Antigravity studies the clips and saves the extracted style into style.md inside the project folder, which later prompts reuse to stay on-style.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Create a 15-Second Stickman Demo',
    timestamp_seconds: 219,
    content: 'Create an animation project for a stickman-style explainer video. Create a 15-second demo video to check whether you copied the style and skills correctly.',
    notes: 'The test run: it builds a short demo so you can confirm the copied style and installed skills before committing to a full video. Play the output and compare the character and visuals with the reference channel.'
  }
].each do |attrs|
  prompt = stickman_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

ai_without_the_noise_channel = Channel.where('LOWER(handle) = ?', '@ai_without_the_noise').first ||
                               Channel.find_by(youtube_channel_id: 'UC6SCjxCBeqwGgWtdw32BNgg')

if ai_without_the_noise_channel.nil?
  ai_without_the_noise_channel = Channel.new(
    handle: '@ai_without_the_noise',
    name: 'AI Without the Noise',
    youtube_channel_id: 'UC6SCjxCBeqwGgWtdw32BNgg',
    url: 'https://www.youtube.com/@ai_without_the_noise',
    description: 'Plain-language breakdowns of AI news, tools and what they mean for business and software.'
  )
  if Youtube::ChannelFetcher.configured?
    ai_without_the_noise_channel_result = Youtube::ChannelFetcher.call('UC6SCjxCBeqwGgWtdw32BNgg')
    ai_without_the_noise_channel.apply_youtube_data(ai_without_the_noise_channel_result.data, overwrite: true) if ai_without_the_noise_channel_result.success?
  end
  ai_without_the_noise_channel.save!
  puts "Seeded Channel: #{ai_without_the_noise_channel.handle} (#{ai_without_the_noise_channel.name})"
end

puts 'Seeding YT-Videos Video & Prompts for likqpGRmTuI...'

quota_limits_video = Video.find_or_initialize_by(youtube_video_id: 'likqpGRmTuI')
quota_limits_video.channel ||= ai_without_the_noise_channel
quota_limits_video.category ||= antigravity_category
quota_limits_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  quota_limits_result = Youtube::VideoFetcher.call('likqpGRmTuI')
  if quota_limits_result.success?
    quota_limits_video.apply_youtube_data(quota_limits_result.data, overwrite: true)
    quota_limits_video.channel ||= ai_without_the_noise_channel
    quota_limits_video.category ||= antigravity_category
    quota_limits_video.save!
    puts "Synced Video live from YouTube: #{quota_limits_video.title} (#{quota_limits_video.formatted_duration}, #{quota_limits_video.view_count} views)"
  else
    quota_limits_video.title = quota_limits_video.title.presence || 'Antigravity Quota Limits Decoded: Check /usage (4x Rate Reversed)'
    quota_limits_video.url = quota_limits_video.url.presence || 'https://www.youtube.com/watch?v=likqpGRmTuI'
    quota_limits_video.duration_seconds ||= 598
    quota_limits_video.save!
  end
else
  quota_limits_video.title = quota_limits_video.title.presence || 'Antigravity Quota Limits Decoded: Check /usage (4x Rate Reversed)'
  quota_limits_video.url = quota_limits_video.url.presence || 'https://www.youtube.com/watch?v=likqpGRmTuI'
  quota_limits_video.duration_seconds ||= 598
  quota_limits_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Check Remaining Quota (/usage)',
    timestamp_seconds: 4,
    content: '/usage',
    notes: 'Inside Antigravity type /usage (or the /quota alias) to see remaining quota. The docs show a "Models and Quota" panel with a bar per limit; the video\'s account returned two lines, one for Gemini models and one for Claude/GPT models, each ending with a reset time. Quota is per model group (models in a group share a weekly limit and a 5-hour limit), not per individual model. If you are using a Gemini API key there is no account quota to show, so the command is hidden and the tool explains why.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Headless Quota Check (agy -p)',
    timestamp_seconds: 50,
    content: 'agy -p "/usage"',
    notes: 'The headless form prints JSON with a remaining fraction per bucket instead of a bar, which is what you need to measure burn precisely. Procedure used in the video: read quota headless until two reads in a row agree, run one fixed task, read again until two reads agree, then subtract and write the number down. Repeat with the same task after an update or a short-feeling week. Free/Plus refresh weekly; Pro/Ultra refresh every 5 hours until the weekly cap.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Open Your AI Credits Balance (/credits)',
    timestamp_seconds: 500,
    content: '/credits',
    notes: 'In the CLI, /credits opens a panel showing your AI credits balance. Credits are consumed at standard Gemini Enterprise consumption pricing and let Google AI Pro/Ultra users cover overage above the baseline quota. Check the "Use AI Credits" / "AI Credit Overages" setting first: Never waits for the baseline to refresh, Always spends credits once the baseline is exhausted and switches back after refresh. No credits option is named for Free or Plus.'
  }
].each do |attrs|
  prompt = quota_limits_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end
puts 'Seeding YT-Videos Video & Prompts for um3o_cEj_xA...'

swarm_orchestrator_video = Video.find_or_initialize_by(youtube_video_id: 'um3o_cEj_xA')
swarm_orchestrator_video.channel ||= ai_without_the_noise_channel
swarm_orchestrator_video.category ||= antigravity_category
swarm_orchestrator_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  swarm_orchestrator_result = Youtube::VideoFetcher.call('um3o_cEj_xA')
  if swarm_orchestrator_result.success?
    swarm_orchestrator_video.apply_youtube_data(swarm_orchestrator_result.data, overwrite: true)
    swarm_orchestrator_video.channel ||= ai_without_the_noise_channel
    swarm_orchestrator_video.category ||= antigravity_category
    swarm_orchestrator_video.save!
    puts "Synced Video live from YouTube: #{swarm_orchestrator_video.title} (#{swarm_orchestrator_video.formatted_duration}, #{swarm_orchestrator_video.view_count} views)"
  else
    swarm_orchestrator_video.title = swarm_orchestrator_video.title.presence || 'Antigravity Swarm and Orchestrator: What They Do, Who Gets Them'
    swarm_orchestrator_video.url = swarm_orchestrator_video.url.presence || 'https://www.youtube.com/watch?v=um3o_cEj_xA'
    swarm_orchestrator_video.duration_seconds ||= 580
    swarm_orchestrator_video.save!
  end
else
  swarm_orchestrator_video.title = swarm_orchestrator_video.title.presence || 'Antigravity Swarm and Orchestrator: What They Do, Who Gets Them'
  swarm_orchestrator_video.url = swarm_orchestrator_video.url.presence || 'https://www.youtube.com/watch?v=um3o_cEj_xA'
  swarm_orchestrator_video.duration_seconds ||= 580
  swarm_orchestrator_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Run a Swarm to Add Unit Tests',
    timestamp_seconds: 85,
    content: '/swarm Add unit tests to these two files and run npm test.',
    notes: 'Google\'s example swarm task. Requires a Google AI Pro or Ultra plan and the Antigravity app or CLI (not the IDE), and it is a preview. Your current conversation becomes the coordinator: it splits the task into non-colliding pieces (one worker per file or package), names each worker, and gives it a short brief covering what it owns, what not to touch, and what done looks like. Workers run in parallel on one shared board; the coordinator adds a verifier for every two to four workers. Watch progress via /swarm board (or Alt+S in the CLI) and keep the usage page open, since every worker is its own agent and burns quota faster.'
  }
].each do |attrs|
  prompt = swarm_orchestrator_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end
iampauljames_channel = Channel.where('LOWER(handle) = ?', '@iampauljames').first ||
                       Channel.find_by(youtube_channel_id: 'UCj2zirDn1hkPKSARbARfeQw')

if iampauljames_channel.nil?
  iampauljames_channel = Channel.new(
    handle: '@iampauljames',
    name: 'iampauljames',
    youtube_channel_id: 'UCj2zirDn1hkPKSARbARfeQw',
    url: 'https://www.youtube.com/@iampauljames',
    description: 'AI tools, agents and practical builds for solo operators.'
  )
  if Youtube::ChannelFetcher.configured?
    iampauljames_channel_result = Youtube::ChannelFetcher.call('UCj2zirDn1hkPKSARbARfeQw')
    iampauljames_channel.apply_youtube_data(iampauljames_channel_result.data, overwrite: true) if iampauljames_channel_result.success?
  end
  iampauljames_channel.save!
  puts "Seeded Channel: #{iampauljames_channel.handle} (#{iampauljames_channel.name})"
end

puts 'Seeding YT-Videos Video & Prompts for qNe8Hgr6Hf0...'

swarm_upgrade_video = Video.find_or_initialize_by(youtube_video_id: 'qNe8Hgr6Hf0')
swarm_upgrade_video.channel ||= iampauljames_channel
swarm_upgrade_video.category ||= antigravity_category
swarm_upgrade_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  swarm_upgrade_result = Youtube::VideoFetcher.call('qNe8Hgr6Hf0')
  if swarm_upgrade_result.success?
    swarm_upgrade_video.apply_youtube_data(swarm_upgrade_result.data, overwrite: true)
    swarm_upgrade_video.channel ||= iampauljames_channel
    swarm_upgrade_video.category ||= antigravity_category
    swarm_upgrade_video.save!
    puts "Synced Video live from YouTube: #{swarm_upgrade_video.title} (#{swarm_upgrade_video.formatted_duration}, #{swarm_upgrade_video.view_count} views)"
  else
    swarm_upgrade_video.title = swarm_upgrade_video.title.presence || 'Google Antigravity Just Got a MASSIVE Upgrade (One Prompt, an Entire AI Team!)'
    swarm_upgrade_video.url = swarm_upgrade_video.url.presence || 'https://www.youtube.com/watch?v=qNe8Hgr6Hf0'
    swarm_upgrade_video.duration_seconds ||= 567
    swarm_upgrade_video.save!
  end
else
  swarm_upgrade_video.title = swarm_upgrade_video.title.presence || 'Google Antigravity Just Got a MASSIVE Upgrade (One Prompt, an Entire AI Team!)'
  swarm_upgrade_video.url = swarm_upgrade_video.url.presence || 'https://www.youtube.com/watch?v=qNe8Hgr6Hf0'
  swarm_upgrade_video.duration_seconds ||= 567
  swarm_upgrade_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Swarm Prompt with Explicit Verifier Rules',
    timestamp_seconds: 465,
    content: "Build [your project] as four isolated modules: [module 1], [module 2], [module 3] and [module 4].\n\nVerifier Rules:\n- Does data persist after a page reload?\n- Do all buttons trigger the correct function?\n- Are there zero console errors in a real browser environment?\n- Do all modules communicate through the shared state correctly?",
    notes: 'The video\'s core tip: do not just fire /swarm and wait. Add a clearly labeled verifier section at the bottom of the swarm prompt and list literal tests, not "check for errors". Replace the bracketed modules with your build. Verifiers then enforce these criteria on every worker\'s output, catching things like missing files, lost data on reload and console errors that self-checks miss. Swarm runs the coordinator + workers + verifiers on a shared board; running agents in parallel burns quota faster, and Gemini 4 Carbon needs Ultra or eligible Enterprise while other models can still drive swarm.'
  }
].each do |attrs|
  prompt = swarm_upgrade_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end
wrightmode_channel = Channel.where('LOWER(handle) = ?', '@wrightmode').first ||
                     Channel.find_by(youtube_channel_id: 'UCa8MNaxyYOo7Z--L6STLWLw')

if wrightmode_channel.nil?
  wrightmode_channel = Channel.new(
    handle: '@wrightmode',
    name: 'Brooke Wright - AI Strategist + Educator',
    youtube_channel_id: 'UCa8MNaxyYOo7Z--L6STLWLw',
    url: 'https://www.youtube.com/@wrightmode',
    description: 'AI automation strategies for women founders, with practical tools, workflows and systems.'
  )
  if Youtube::ChannelFetcher.configured?
    wrightmode_channel_result = Youtube::ChannelFetcher.call('UCa8MNaxyYOo7Z--L6STLWLw')
    wrightmode_channel.apply_youtube_data(wrightmode_channel_result.data, overwrite: true) if wrightmode_channel_result.success?
  end
  wrightmode_channel.save!
  puts "Seeded Channel: #{wrightmode_channel.handle} (#{wrightmode_channel.name})"
end

puts 'Seeding YT-Videos Video & Prompts for zod7LLRX3oc...'

neon_wild_video = Video.find_or_initialize_by(youtube_video_id: 'zod7LLRX3oc')
neon_wild_video.channel ||= wrightmode_channel
neon_wild_video.category ||= antigravity_category
neon_wild_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  neon_wild_result = Youtube::VideoFetcher.call('zod7LLRX3oc')
  if neon_wild_result.success?
    neon_wild_video.apply_youtube_data(neon_wild_result.data, overwrite: true)
    neon_wild_video.channel ||= wrightmode_channel
    neon_wild_video.category ||= antigravity_category
    neon_wild_video.save!
    puts "Synced Video live from YouTube: #{neon_wild_video.title} (#{neon_wild_video.formatted_duration}, #{neon_wild_video.view_count} views)"
  else
    neon_wild_video.title = neon_wild_video.title.presence || 'Gemini Neon is WILD (New Claude Code Killer?)'
    neon_wild_video.url = neon_wild_video.url.presence || 'https://www.youtube.com/watch?v=zod7LLRX3oc'
    neon_wild_video.duration_seconds ||= 1219
    neon_wild_video.save!
  end
else
  neon_wild_video.title = neon_wild_video.title.presence || 'Gemini Neon is WILD (New Claude Code Killer?)'
  neon_wild_video.url = neon_wild_video.url.presence || 'https://www.youtube.com/watch?v=zod7LLRX3oc'
  neon_wild_video.duration_seconds ||= 1219
  neon_wild_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Test Video Editing with Full Creative Control',
    timestamp_seconds: 495,
    content: "I want to test your video editing capabilities. We've just done 20 rough cuts of reels with Claude Code. Have a go at doing day one and edit it and you have full creative control.",
    notes: 'Run in the business HQ folder so the agent can read brand rules, house-style docs, rough-cut transcripts and framing guides. It produced a 58-second reel on par with Claude Code but faster. Add "Bro, this is taking forever." if it over-researches before starting, which snaps it back to fast mode.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Research and Pitch a Viral YouTube Idea',
    timestamp_seconds: 623,
    content: "Go out, research what's trending right now. Look at my YouTube channel's outlier data and pitch me a YouTube idea that could actually go viral.",
    notes: 'Follow up with "Script it." to have it load recent scripts, match pacing and produce a ~90% ready outline using your voice rules. Works best when skills, voice rules and analytics context live in plain markdown in the opened folder rather than inside one chat product.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Go Nuts Creative Build',
    timestamp_seconds: 826,
    content: 'Go nuts. Get super creative. Code up something I can add as a fourth example.',
    notes: 'Zero layout instructions; the model built a five-app interactive retro desktop OS in the browser using the project\'s fonts, colors and synthesized arcade sounds. Useful as a capability stress test when you want to see what the model does with full creative freedom.'
  }
].each do |attrs|
  prompt = neon_wild_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end
vaibhav_channel = Channel.where('LOWER(handle) = ?', '@vaibhavsisinty').first ||
                  Channel.find_by(youtube_channel_id: 'UClXAalunTPaX1YV185DWUeg')

if vaibhav_channel.nil?
  vaibhav_channel = Channel.new(
    handle: '@vaibhavsisinty',
    name: 'Vaibhav Sisinty',
    youtube_channel_id: 'UClXAalunTPaX1YV185DWUeg',
    url: 'https://www.youtube.com/@vaibhavsisinty',
    description: 'Practical AI tools, prompts and workflows to help you stay ahead in work, business and life.'
  )
  if Youtube::ChannelFetcher.configured?
    vaibhav_channel_result = Youtube::ChannelFetcher.call('UClXAalunTPaX1YV185DWUeg')
    vaibhav_channel.apply_youtube_data(vaibhav_channel_result.data, overwrite: true) if vaibhav_channel_result.success?
  end
  vaibhav_channel.save!
  puts "Seeded Channel: #{vaibhav_channel.handle} (#{vaibhav_channel.name})"
end

puts 'Seeding YT-Videos Video & Prompts for lOIiZD4iuto...'

antigravity_new_app_video = Video.find_or_initialize_by(youtube_video_id: 'lOIiZD4iuto')
antigravity_new_app_video.channel ||= vaibhav_channel
antigravity_new_app_video.category ||= antigravity_category
antigravity_new_app_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  antigravity_new_app_result = Youtube::VideoFetcher.call('lOIiZD4iuto')
  if antigravity_new_app_result.success?
    antigravity_new_app_video.apply_youtube_data(antigravity_new_app_result.data, overwrite: true)
    antigravity_new_app_video.channel ||= vaibhav_channel
    antigravity_new_app_video.category ||= antigravity_category
    antigravity_new_app_video.save!
    puts "Synced Video live from YouTube: #{antigravity_new_app_video.title} (#{antigravity_new_app_video.formatted_duration}, #{antigravity_new_app_video.view_count} views)"
  else
    antigravity_new_app_video.title = antigravity_new_app_video.title.presence || 'Google Antigravity Just Became a Whole New App (20 New Features You Need to See)'
    antigravity_new_app_video.url = antigravity_new_app_video.url.presence || 'https://www.youtube.com/watch?v=lOIiZD4iuto'
    antigravity_new_app_video.duration_seconds ||= 1668
    antigravity_new_app_video.save!
  end
else
  antigravity_new_app_video.title = antigravity_new_app_video.title.presence || 'Google Antigravity Just Became a Whole New App (20 New Features You Need to See)'
  antigravity_new_app_video.url = antigravity_new_app_video.url.presence || 'https://www.youtube.com/watch?v=lOIiZD4iuto'
  antigravity_new_app_video.duration_seconds ||= 1668
  antigravity_new_app_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'One-Message 62-Second YouTube Short',
    timestamp_seconds: 237,
    content: 'Make a 62-second YouTube Short from this script, including the 3D scenes, voice, music and captions, using only free tools on my laptop.',
    notes: 'The video says it pointed this one message at 12 pre-added video-making skills. It ran for about 55 minutes with a live checklist, wrote several openings and picked the best, then watched its own video back and fixed nine issues. Spelling out the exact length and deliverable is one of the five habits at the end.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Swarm a Futuristic City Film and 3D World',
    timestamp_seconds: 380,
    content: '/swarm Build a futuristic city under a glass dome in Blender, both as a short film and as a 3D world I can walk around in in the browser.',
    notes: 'A coordinator split the job across seven helpers, one a critic. The critic caught five problems on its first pass; the team fixed them and all 475 pieces came back clean. Put the smarter model on the leader and critic and the faster one on builders to save quota. Follow-ups like "make it more ultra realistic with a sound option" and "it is very laggy" steer the result.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Build a GTA-Style Open-World Game',
    timestamp_seconds: 682,
    content: '/swarm Build a GTA-style open-world game with a story, cars, guns and wanted stars.',
    notes: 'The described two-line request was tagged with swarm plus the built-in browser, so the main agent played the game while four tester helpers checked parts. Testers caught parked police cars chasing the player at load. Follow-ups over several turns (3D, tougher police, graphics) grew the team to 15 agents, and two reference images were used to sculpt supercars and the cockpit in Blender.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Grill Me on a 3D Shoe Launch Site',
    timestamp_seconds: 1118,
    content: '/grill me Build a 3D shoe launch website with a shop built in.',
    notes: 'Use when you only have a vague idea. It asks questions one at a time with suggested answers before building. In the video it asked 10 questions, the user kept eight picks and swapped in a classic basketball high-top, then chose the loading screen from three extras. It wrote a shared plan before any code and saved the answers into a Gemini.md rules file.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Boost the Hard Scroll-Apart 3D Shoe',
    timestamp_seconds: 1172,
    content: '/boost Build a 3D shoe that comes apart into labeled layers as the visitor scrolls.',
    notes: 'Boost is for the one hard part that must be right: it splits the job, sends expert helper agents at each piece and checks their work in rounds. Here it wrote a seven-step plan, saved the interview answers to Gemini.md, and a tester agent bought two pairs, reloaded to confirm the bag remembered them, and checked out to a numbered receipt.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Run a Workflow for 10 Limited-Edition Shoes',
    timestamp_seconds: 1250,
    content: '/run workflow Make 10 limited edition color versions of the shoe, each with its own colors, lighting and price.',
    notes: 'A workflow runs the same job across many items (unlike a swarm, which splits different parts). It wrote one small program that generated all 10 at once. Every copy consumes quota, so use the faster model for simple jobs.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Migrate a Claude Code Setup',
    timestamp_seconds: 1431,
    content: '/migrate agent settings',
    notes: 'Brings over skills, slash commands, helper agents, connected apps and the instructions file Claude Code reads. It shows everything it found before copying anything, and your old setup stays as it was. A couple of advanced settings do not come across and plugins need one extra step.'
  }
].each do |attrs|
  prompt = antigravity_new_app_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end
successwithsam_channel = Channel.where('LOWER(handle) = ?', '@successwithsam').first ||
                         Channel.find_by(youtube_channel_id: 'UCLI_f0zfE2Q9EWoJe_cAwRw')

if successwithsam_channel.nil?
  successwithsam_channel = Channel.new(
    handle: '@successwithsam',
    name: 'Success With Sam',
    youtube_channel_id: 'UCLI_f0zfE2Q9EWoJe_cAwRw',
    url: 'https://www.youtube.com/@successwithsam',
    description: 'Artificial intelligence made simple.'
  )
  if Youtube::ChannelFetcher.configured?
    successwithsam_channel_result = Youtube::ChannelFetcher.call('UCLI_f0zfE2Q9EWoJe_cAwRw')
    successwithsam_channel.apply_youtube_data(successwithsam_channel_result.data, overwrite: true) if successwithsam_channel_result.success?
  end
  successwithsam_channel.save!
  puts "Seeded Channel: #{successwithsam_channel.handle} (#{successwithsam_channel.name})"
end

puts 'Seeding YT-Videos Video & Prompts for onXU4Y6Co5E...'

notebooklm_claude_video = Video.find_or_initialize_by(youtube_video_id: 'onXU4Y6Co5E')
notebooklm_claude_video.channel ||= successwithsam_channel
notebooklm_claude_video.category ||= ai_studio_category
notebooklm_claude_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  notebooklm_claude_result = Youtube::VideoFetcher.call('onXU4Y6Co5E')
  if notebooklm_claude_result.success?
    notebooklm_claude_video.apply_youtube_data(notebooklm_claude_result.data, overwrite: true)
    notebooklm_claude_video.channel ||= successwithsam_channel
    notebooklm_claude_video.category ||= ai_studio_category
    notebooklm_claude_video.save!
    puts "Synced Video live from YouTube: #{notebooklm_claude_video.title} (#{notebooklm_claude_video.formatted_duration}, #{notebooklm_claude_video.view_count} views)"
  else
    notebooklm_claude_video.title = notebooklm_claude_video.title.presence || 'NotebookLM + Claude Skill Can BUILD ANYTHING! (Update)'
    notebooklm_claude_video.url = notebooklm_claude_video.url.presence || 'https://www.youtube.com/watch?v=onXU4Y6Co5E'
    notebooklm_claude_video.duration_seconds ||= 1311
    notebooklm_claude_video.save!
  end
else
  notebooklm_claude_video.title = notebooklm_claude_video.title.presence || 'NotebookLM + Claude Skill Can BUILD ANYTHING! (Update)'
  notebooklm_claude_video.url = notebooklm_claude_video.url.presence || 'https://www.youtube.com/watch?v=onXU4Y6Co5E'
  notebooklm_claude_video.duration_seconds ||= 1311
  notebooklm_claude_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Create an Animated Podcast Host',
    timestamp_seconds: 761,
    content: 'I want to make an animated podcast episode, but first I need to create my host.',
    notes: 'Sent in Claude after installing the video skill and connecting a video MCP (the video uses Digital Maker AI). Claude asks clarifying questions such as how the hosts should look (describe them, use your own pictures, or let Claude decide) and where they sit (London cafe studio, regular studio, bright studio, library). The chosen host image becomes the foundation for the episode.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Make the First Video from a Title',
    timestamp_seconds: 835,
    content: 'It looks good. Now I want you to make my first official video using this title: [title]. Show me the different customization options, and use my skill [skill name] to make the video script.',
    notes: 'Replace [title] and [skill name]. The customization panel sets episode length, the script skill (or write from scratch), host accents/voices, caption style and sound bar, a subscribe reminder, and the show name. In the video: a 3-minute episode titled "How to Answer Job Interviews in English", show "English Uncovered Podcasts", hosts Olivia and Tom. Review the generated script and video before uploading.'
  }
].each do |attrs|
  prompt = notebooklm_claude_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end
freeaistack_channel = Channel.where('LOWER(handle) = ?', '@getfreeaistack').first ||
                      Channel.find_by(youtube_channel_id: 'UCJnjVPKOUaICpbbqi2dFDMw')

if freeaistack_channel.nil?
  freeaistack_channel = Channel.new(
    handle: '@getfreeaistack',
    name: 'Free AI Stack',
    youtube_channel_id: 'UCJnjVPKOUaICpbbqi2dFDMw',
    url: 'https://www.youtube.com/@getfreeaistack',
    description: 'Free AI tools and open-source AI apps that replace the software you are paying for.'
  )
  if Youtube::ChannelFetcher.configured?
    freeaistack_channel_result = Youtube::ChannelFetcher.call('UCJnjVPKOUaICpbbqi2dFDMw')
    freeaistack_channel.apply_youtube_data(freeaistack_channel_result.data, overwrite: true) if freeaistack_channel_result.success?
  end
  freeaistack_channel.save!
  puts "Seeded Channel: #{freeaistack_channel.handle} (#{freeaistack_channel.name})"
end

puts 'Seeding YT-Videos Video & Prompts for FxD__xJFBZo...'

free_plan_video = Video.find_or_initialize_by(youtube_video_id: 'FxD__xJFBZo')
free_plan_video.channel ||= freeaistack_channel
free_plan_video.category ||= antigravity_category
free_plan_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  free_plan_result = Youtube::VideoFetcher.call('FxD__xJFBZo')
  if free_plan_result.success?
    free_plan_video.apply_youtube_data(free_plan_result.data, overwrite: true)
    free_plan_video.channel ||= freeaistack_channel
    free_plan_video.category ||= antigravity_category
    free_plan_video.save!
    puts "Synced Video live from YouTube: #{free_plan_video.title} (#{free_plan_video.formatted_duration}, #{free_plan_video.view_count} views)"
  else
    free_plan_video.title = free_plan_video.title.presence || 'Google Antigravity Free Plan (2026): Limits + 5 Catches'
    free_plan_video.url = free_plan_video.url.presence || 'https://www.youtube.com/watch?v=FxD__xJFBZo'
    free_plan_video.duration_seconds ||= 324
    free_plan_video.save!
  end
else
  free_plan_video.title = free_plan_video.title.presence || 'Google Antigravity Free Plan (2026): Limits + 5 Catches'
  free_plan_video.url = free_plan_video.url.presence || 'https://www.youtube.com/watch?v=FxD__xJFBZo'
  free_plan_video.duration_seconds ||= 324
  free_plan_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Add a Dark Mode Toggle',
    timestamp_seconds: 189,
    content: 'Add a dark mode toggle.',
    notes: 'The video\'s first "start small" example on the free plan. Open a project that is already in Git, give the agent one clear task, read the plan it makes, then review every change before keeping it. Works with the free model Gemini 4 Hydrogen; the free quota refreshes weekly but the actual limit is not published.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Write Tests for This File',
    timestamp_seconds: 192,
    content: 'Write tests for this file.',
    notes: 'Second start-small example, aimed at the file you have open. Reference the file with @ so the agent targets it. Keep changes reviewable and commit before running the agent, since the terms make you responsible for actions the agent takes and the CLI can run shell commands.'
  }
].each do |attrs|
  prompt = free_plan_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end
thecodingcat_channel = Channel.where('LOWER(handle) = ?', '@thecodingkat').first ||
                       Channel.find_by(youtube_channel_id: 'UCzb1f5ELUQqGgsAxLBgLBLQ')

if thecodingcat_channel.nil?
  thecodingcat_channel = Channel.new(
    handle: '@thecodingkat',
    name: 'The Coding Cat',
    youtube_channel_id: 'UCzb1f5ELUQqGgsAxLBgLBLQ',
    url: 'https://www.youtube.com/@thecodingkat',
    description: 'AI content creation, n8n automation and deep learning, explained simply.'
  )
  if Youtube::ChannelFetcher.configured?
    thecodingcat_channel_result = Youtube::ChannelFetcher.call('UCzb1f5ELUQqGgsAxLBgLBLQ')
    thecodingcat_channel.apply_youtube_data(thecodingcat_channel_result.data, overwrite: true) if thecodingcat_channel_result.success?
  end
  thecodingcat_channel.save!
  puts "Seeded Channel: #{thecodingcat_channel.handle} (#{thecodingcat_channel.name})"
end

puts 'Seeding YT-Videos Video & Prompts for nLAWYf2k3UE...'

antigravity_ide_rules_video = Video.find_or_initialize_by(youtube_video_id: 'nLAWYf2k3UE')
antigravity_ide_rules_video.channel ||= thecodingcat_channel
antigravity_ide_rules_video.category ||= antigravity_category
antigravity_ide_rules_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  antigravity_ide_rules_result = Youtube::VideoFetcher.call('nLAWYf2k3UE')
  if antigravity_ide_rules_result.success?
    antigravity_ide_rules_video.apply_youtube_data(antigravity_ide_rules_result.data, overwrite: true)
    antigravity_ide_rules_video.channel ||= thecodingcat_channel
    antigravity_ide_rules_video.category ||= antigravity_category
    antigravity_ide_rules_video.save!
    puts "Synced Video live from YouTube: #{antigravity_ide_rules_video.title} (#{antigravity_ide_rules_video.formatted_duration}, #{antigravity_ide_rules_video.view_count} views)"
  else
    antigravity_ide_rules_video.title = antigravity_ide_rules_video.title.presence || 'EP.1 สอนใช้ Antigravity IDE เบื้องต้น: Rules, Workflow และให้ AI สร้าง Next.js App จนจบ'
    antigravity_ide_rules_video.url = antigravity_ide_rules_video.url.presence || 'https://www.youtube.com/watch?v=nLAWYf2k3UE'
    antigravity_ide_rules_video.duration_seconds ||= 2035
    antigravity_ide_rules_video.save!
  end
else
  antigravity_ide_rules_video.title = antigravity_ide_rules_video.title.presence || 'EP.1 สอนใช้ Antigravity IDE เบื้องต้น: Rules, Workflow และให้ AI สร้าง Next.js App จนจบ'
  antigravity_ide_rules_video.url = antigravity_ide_rules_video.url.presence || 'https://www.youtube.com/watch?v=nLAWYf2k3UE'
  antigravity_ide_rules_video.duration_seconds ||= 2035
  antigravity_ide_rules_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Generate a rules.md for Antigravity',
    timestamp_seconds: 573,
    content: "Create a rules.md for me, no more than 12,000 characters, for use in Antigravity. Use these requirements:\n- Next.js App Router with Server Actions\n- TanStack for client state\n- Prisma ORM with MySQL\n- Better Auth for login and protected routes\n- File and image uploads\n- Responsive Tailwind design\n- Docker with .env for domains, URLs and secrets\n- .gitignore for security\n- app/ is public, app/admin requires login\n- constants.ts for static config\n- Delete temporary test files immediately",
    notes: 'The author generates rules.md in a separate AI chat, then pastes it into Antigravity under Customization > Rules and saves it as a workspace rule. It acts as the project scope so the agent stops hardcoding values and inventing structure. Replace the stack bullets with your own. 12,000 characters is the Antigravity rules limit mentioned in the video.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Create a Requirement-to-Implementation Workflow',
    timestamp_seconds: 919,
    content: "Create a workflow for use in Antigravity. Output it as Markdown. The user provides a requirement, workflow, business logic or idea, then follow these steps:\n1. Read rules.md first.\n2. Analyze the requirement.\n3. Create an implementation plan and wait for the user to confirm.\n4. Implement the code.\n5. Validate the work.\n6. Test it, opening the browser for UI changes.\n7. Summarize what was done.",
    notes: 'Paste the result into Antigravity under Customization > Workflows as a workspace workflow named requirement-to-implementation (the video shows cleaning it up with name and description first). The explicit Read rules.md first step exists because agents often skip the rules file. Confirm the plan before implementation.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Build the FlowDesk Demo App',
    timestamp_seconds: 1157,
    content: "Create a FlowDesk project. It is a request and task management system for a team, with 3 roles: User, Manager and Admin. For example, an employee sends a request such as a request to buy equipment, then a manager or admin reviews it, approves it, assigns it and tracks its status. Start with the project structure, use a Prisma schema, then build the request list page, the request detail page and a simple dashboard.",
    notes: 'Run this with the requirement-to-implementation workflow selected, using Gemini 3.8 Flash at medium thinking. The agent produced the Prisma schema, constants, env sample, Docker files and a responsive dashboard, then opened the browser to test submitting and approving a request. The repo for the demo is github.com/notcis/FlowDesk.'
  }
].each do |attrs|
  prompt = antigravity_ide_rules_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end
jameslayne_channel = Channel.where('LOWER(handle) = ?', '@james-layne').first ||
                     Channel.find_by(youtube_channel_id: 'UCVh85S_5qlYCUCkRM-vf8Tg')

if jameslayne_channel.nil?
  jameslayne_channel = Channel.new(
    handle: '@james-layne',
    name: 'James Layne',
    youtube_channel_id: 'UCVh85S_5qlYCUCkRM-vf8Tg',
    url: 'https://www.youtube.com/@james-layne',
    description: 'Building profitable projects with AI tools: tutorials, guides and reviews.'
  )
  if Youtube::ChannelFetcher.configured?
    jameslayne_channel_result = Youtube::ChannelFetcher.call('UCVh85S_5qlYCUCkRM-vf8Tg')
    jameslayne_channel.apply_youtube_data(jameslayne_channel_result.data, overwrite: true) if jameslayne_channel_result.success?
  end
  jameslayne_channel.save!
  puts "Seeded Channel: #{jameslayne_channel.handle} (#{jameslayne_channel.name})"
end

puts 'Seeding YT-Videos Video & Prompts for 7nkq4fNuWUI...'

neon_full_guide_video = Video.find_or_initialize_by(youtube_video_id: '7nkq4fNuWUI')
neon_full_guide_video.channel ||= jameslayne_channel
neon_full_guide_video.category ||= antigravity_category
neon_full_guide_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  neon_full_guide_result = Youtube::VideoFetcher.call('7nkq4fNuWUI')
  if neon_full_guide_result.success?
    neon_full_guide_video.apply_youtube_data(neon_full_guide_result.data, overwrite: true)
    neon_full_guide_video.channel ||= jameslayne_channel
    neon_full_guide_video.category ||= antigravity_category
    neon_full_guide_video.save!
    puts "Synced Video live from YouTube: #{neon_full_guide_video.title} (#{neon_full_guide_video.formatted_duration}, #{neon_full_guide_video.view_count} views)"
  else
    neon_full_guide_video.title = neon_full_guide_video.title.presence || 'Gemini 4 Neon Is REALLY Good (Antigravity & Gemini App Full Guide)'
    neon_full_guide_video.url = neon_full_guide_video.url.presence || 'https://www.youtube.com/watch?v=7nkq4fNuWUI'
    neon_full_guide_video.duration_seconds ||= 1952
    neon_full_guide_video.save!
  end
else
  neon_full_guide_video.title = neon_full_guide_video.title.presence || 'Gemini 4 Neon Is REALLY Good (Antigravity & Gemini App Full Guide)'
  neon_full_guide_video.url = neon_full_guide_video.url.presence || 'https://www.youtube.com/watch?v=7nkq4fNuWUI'
  neon_full_guide_video.duration_seconds ||= 1952
  neon_full_guide_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Recreate a 1960s Diner in Blender from a Photo',
    timestamp_seconds: 1450,
    content: "Can you take this photo inside of this folder and recreate this old '60s diner?",
    notes: 'Run in the Gemini app using the Blender plugin (type @ and pick Blender; it switches to the Tasks tab). It referenced the supplied photo and built the scene from scratch. The video shows Hydrogen still doing a decent job and Neon doing better. Uses the separate Gemini-app/Tasks usage bucket, not the Antigravity quota.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Create a Rainy Tokyo Street in Blender',
    timestamp_seconds: 1519,
    content: 'Create a rainy night street scene in Tokyo with one of the small convenience stores, with neon signs and rain reflections.',
    notes: 'Sent with the Blender plugin and no reference image. The video calls it a huge prompt; this is a condensed version of it. Neon used the MCP tool list and named the store Hoshi Mart, including sign reflections in the rain. Try the same prompt with Hydrogen first if you want to save quota.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Test a Running App with Computer Use',
    timestamp_seconds: 1755,
    content: 'Navigate to this web address and test out this game.',
    notes: 'Enable the computer use plugin with @computer use in the Gemini app, then give it the local URL. It clones a virtual display and drives Chrome in the background, so you can keep using your main screen; you can watch and stop the task. In the video it tried the GTA-style game hosted on a local port.'
  }
].each do |attrs|
  prompt = neon_full_guide_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end
tengencyai_channel = Channel.where('LOWER(handle) = ?', '@tengencyai').first ||
                     Channel.find_by(youtube_channel_id: 'UCic8nWiIted8DlNl9srbcSg')

if tengencyai_channel.nil?
  tengencyai_channel = Channel.new(
    handle: '@tengencyai',
    name: 'Tengency AI | 10x Your Agentic Output',
    youtube_channel_id: 'UCic8nWiIted8DlNl9srbcSg',
    url: 'https://www.youtube.com/@tengencyai',
    description: 'Real builds with AI agents, covering Claude Code, Codex and the tools that earn a spot in the workflow.'
  )
  if Youtube::ChannelFetcher.configured?
    tengencyai_channel_result = Youtube::ChannelFetcher.call('UCic8nWiIted8DlNl9srbcSg')
    tengencyai_channel.apply_youtube_data(tengencyai_channel_result.data, overwrite: true) if tengencyai_channel_result.success?
  end
  tengencyai_channel.save!
  puts "Seeded Channel: #{tengencyai_channel.handle} (#{tengencyai_channel.name})"
end

puts 'Seeding YT-Videos Video & Prompts for cpLNFW38DGo...'

neon_six_ways_video = Video.find_or_initialize_by(youtube_video_id: 'cpLNFW38DGo')
neon_six_ways_video.channel ||= tengencyai_channel
neon_six_ways_video.category ||= antigravity_category
neon_six_ways_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  neon_six_ways_result = Youtube::VideoFetcher.call('cpLNFW38DGo')
  if neon_six_ways_result.success?
    neon_six_ways_video.apply_youtube_data(neon_six_ways_result.data, overwrite: true)
    neon_six_ways_video.channel ||= tengencyai_channel
    neon_six_ways_video.category ||= antigravity_category
    neon_six_ways_video.save!
    puts "Synced Video live from YouTube: #{neon_six_ways_video.title} (#{neon_six_ways_video.formatted_duration}, #{neon_six_ways_video.view_count} views)"
  else
    neon_six_ways_video.title = neon_six_ways_video.title.presence || 'I Tried Gemini 4 Neon: 6 Ways to Use It & Which One to Pay For'
    neon_six_ways_video.url = neon_six_ways_video.url.presence || 'https://www.youtube.com/watch?v=cpLNFW38DGo'
    neon_six_ways_video.duration_seconds ||= 552
    neon_six_ways_video.save!
  end
else
  neon_six_ways_video.title = neon_six_ways_video.title.presence || 'I Tried Gemini 4 Neon: 6 Ways to Use It & Which One to Pay For'
  neon_six_ways_video.url = neon_six_ways_video.url.presence || 'https://www.youtube.com/watch?v=cpLNFW38DGo'
  neon_six_ways_video.duration_seconds ||= 552
  neon_six_ways_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Build a Star Mine 3D Demo in One HTML File',
    timestamp_seconds: 190,
    content: "Build a 3D view of the proposed Star Mine space access system. It has a constellation of AI data center satellites, and it shows the Earth, their orbits, and a starship that you can fly into. Put all of it in one HTML file. You get six rounds to build it, check it in the browser, and fix whatever you find. After that, stop and report back to me.",
    notes: 'Run in Antigravity with Gemini 4 Neon at high thinking. The video says Neon finished in 38 minutes using 3 of the 6 rounds with no intervention. It built everything from basic shapes without 3D models, held 60fps with 3,000 satellites, and beat Opus 5.5 (61 minutes) and other models. The round limit plus the browser self-check is the reusable pattern; the described prompt is condensed here from the video explanation.'
  }
].each do |attrs|
  prompt = neon_six_ways_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Channel for @miromotions...'

miromotions_channel = Channel.where('LOWER(handle) = ?', '@miromotions').first ||
                      Channel.find_by(youtube_channel_id: 'UCcu92lwn4VLVByZhpvWDEnQ')

if miromotions_channel.nil?
  miromotions_channel = Channel.new(
    handle: '@miromotions',
    name: 'mr miro',
    youtube_channel_id: 'UCcu92lwn4VLVByZhpvWDEnQ',
    url: 'https://www.youtube.com/@miromotions',
    description: 'I show you how to create animations with AI. Step-by-step tutorials, from your first prompt to the final video.'
  )
  if Youtube::ChannelFetcher.configured?
    miromotions_channel_result = Youtube::ChannelFetcher.call('UCcu92lwn4VLVByZhpvWDEnQ')
    miromotions_channel.apply_youtube_data(miromotions_channel_result.data, overwrite: true) if miromotions_channel_result.success?
  end
  miromotions_channel.save!
  puts "Seeded Channel: #{miromotions_channel.handle} (#{miromotions_channel.name})"
end

puts 'Seeding YT-Videos Video & Prompts for bwqPhd_SCE8...'

neon_vs_opus_cartoon_video = Video.find_or_initialize_by(youtube_video_id: 'bwqPhd_SCE8')
neon_vs_opus_cartoon_video.channel ||= miromotions_channel
neon_vs_opus_cartoon_video.category ||= antigravity_category
neon_vs_opus_cartoon_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  neon_vs_opus_cartoon_result = Youtube::VideoFetcher.call('bwqPhd_SCE8')
  if neon_vs_opus_cartoon_result.success?
    neon_vs_opus_cartoon_video.apply_youtube_data(neon_vs_opus_cartoon_result.data, overwrite: true)
    neon_vs_opus_cartoon_video.channel ||= miromotions_channel
    neon_vs_opus_cartoon_video.category ||= antigravity_category
    neon_vs_opus_cartoon_video.save!
    puts "Synced Video live from YouTube: #{neon_vs_opus_cartoon_video.title} (#{neon_vs_opus_cartoon_video.formatted_duration}, #{neon_vs_opus_cartoon_video.view_count} views)"
  else
    neon_vs_opus_cartoon_video.title = neon_vs_opus_cartoon_video.title.presence || 'Gemini 4 Neon vs Claude Opus: Same Viral Cartoon Test'
    neon_vs_opus_cartoon_video.url = neon_vs_opus_cartoon_video.url.presence || 'https://www.youtube.com/watch?v=bwqPhd_SCE8'
    neon_vs_opus_cartoon_video.duration_seconds ||= 482
    neon_vs_opus_cartoon_video.save!
  end
else
  neon_vs_opus_cartoon_video.title = neon_vs_opus_cartoon_video.title.presence || 'Gemini 4 Neon vs Claude Opus: Same Viral Cartoon Test'
  neon_vs_opus_cartoon_video.url = neon_vs_opus_cartoon_video.url.presence || 'https://www.youtube.com/watch?v=bwqPhd_SCE8'
  neon_vs_opus_cartoon_video.duration_seconds ||= 482
  neon_vs_opus_cartoon_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Create a 14-Second Viral Cartoon Short',
    timestamp_seconds: 61,
    content: 'Using the 3D cartoon skill, create a 14-second viral cartoon Short with three brand-new characters built from zero: a nervous baker, a suspicious customer, and a strict inspector with a balance scale.',
    notes: 'The video calls this one prompt, word for word, given to both Gemini 4 Neon (in Antigravity) and Claude Opus (in Claude Code) with no feedback. The exact skill is in the creator community and a free version is linked in the pinned comment; the character brief is quoted from the video, while the surrounding wording is reconstructed because the full prompt is not read on screen.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Refine the Baker With One Note',
    timestamp_seconds: 380,
    content: 'A real chef\'s hat. A hand that actually waves. A hot paddle of bread. And a face that really panics.',
    notes: 'The single note that fixed the Gemini baker after the test. It shows how a little specific human feedback beats another full generation. The video frames the lesson as: one prompt and zero feedback is only the baseline; a few rounds of notes make the biggest difference.'
  }
].each do |attrs|
  prompt = neon_vs_opus_cartoon_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Channel for @nextstepyt...'

nextstepyt_channel = Channel.where('LOWER(handle) = ?', '@nextstepyt').first ||
                     Channel.find_by(youtube_channel_id: 'UCesguRPi-VQ4tJEHVOfMumg')

if nextstepyt_channel.nil?
  nextstepyt_channel = Channel.new(
    handle: '@nextstepyt',
    name: 'NextStepYT',
    youtube_channel_id: 'UCesguRPi-VQ4tJEHVOfMumg',
    url: 'https://www.youtube.com/@nextstepyt',
    description: 'Learn AI step by step with simple tutorials. Discover powerful AI tools for content creation, video generation, automation, and productivity. Practical guides for creators and beginners.'
  )
  if Youtube::ChannelFetcher.configured?
    nextstepyt_channel_result = Youtube::ChannelFetcher.call('UCesguRPi-VQ4tJEHVOfMumg')
    nextstepyt_channel.apply_youtube_data(nextstepyt_channel_result.data, overwrite: true) if nextstepyt_channel_result.success?
  end
  nextstepyt_channel.save!
  puts "Seeded Channel: #{nextstepyt_channel.handle} (#{nextstepyt_channel.name})"
end

puts 'Seeding YT-Videos Video & Prompts for Iyg_0vJxnSc...'

ricks_stickman_video = Video.find_or_initialize_by(youtube_video_id: 'Iyg_0vJxnSc')
ricks_stickman_video.channel ||= nextstepyt_channel
ricks_stickman_video.category ||= ai_studio_category
ricks_stickman_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  ricks_stickman_result = Youtube::VideoFetcher.call('Iyg_0vJxnSc')
  if ricks_stickman_result.success?
    ricks_stickman_video.apply_youtube_data(ricks_stickman_result.data, overwrite: true)
    ricks_stickman_video.channel ||= nextstepyt_channel
    ricks_stickman_video.category ||= ai_studio_category
    ricks_stickman_video.save!
    puts "Synced Video live from YouTube: #{ricks_stickman_video.title} (#{ricks_stickman_video.formatted_duration}, #{ricks_stickman_video.view_count} views)"
  else
    ricks_stickman_video.title = ricks_stickman_video.title.presence || 'How to Make Ricks Clips Style Stickman Animated Shorts with Gemini 4 Neon'
    ricks_stickman_video.url = ricks_stickman_video.url.presence || 'https://www.youtube.com/watch?v=Iyg_0vJxnSc'
    ricks_stickman_video.duration_seconds ||= 665
    ricks_stickman_video.save!
  end
else
  ricks_stickman_video.title = ricks_stickman_video.title.presence || 'How to Make Ricks Clips Style Stickman Animated Shorts with Gemini 4 Neon'
  ricks_stickman_video.url = ricks_stickman_video.url.presence || 'https://www.youtube.com/watch?v=Iyg_0vJxnSc'
  ricks_stickman_video.duration_seconds ||= 665
  ricks_stickman_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Advance to the 10 Viral Story Ideas',
    timestamp_seconds: 261,
    content: 'next',
    notes: 'Gemini Task workflow in Gemini 4 Neon. Upload AI Master Playbook v2 and SKILL.md, then upload cartoon-short-kit.zip, three.module.js, toon.ts, and 2-3 reference clips when asked. Type next to move into phase two, where the playbook returns 10 story ideas analyzed from Ricks Clips-style reference videos.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Generate a Fresh Batch of Story Ideas',
    timestamp_seconds: 284,
    content: 'more',
    notes: 'Use if none of the first 10 ideas appeal. Gemini generates another batch and highlights its top two picks, including the one it thinks has the best viral potential (in the video: The Army That Returned With One Extra Man).'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Write the 45-60 Second Voiceover Script',
    timestamp_seconds: 330,
    content: "Idea: The Army That Returned With One Extra Man\nDuration: 45 to 60 seconds\nLanguage: English",
    notes: 'Gemini asks for the idea number or name, the target script length, and the language. It returns two scripts: one natural Ricks Clips-style story and one high-retention hook version. The video chose version two. These form values are reconstructed from the on-screen choices.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Voiceover Script for ElevenLabs',
    timestamp_seconds: 367,
    content: "Only one army in history has ever gone to war and come back with more soldiers than it started with. And no, they didn't capture a prisoner.\nIn 1866, the tiny Alpine nation of Liechtenstein had an army of just 80 men.\nWhen war broke out, those 80 soldiers were sent to guard a quiet pass on the Italian border. They braced for cannon fire, ambushes, and chaos.\nWhat they actually got? Zero battles, zero injuries, and six weeks of sipping wine and relaxing in the mountains.\nEvery day they scanned the horizon for enemies, and every day nobody showed up.\nFinally, peace was declared and the troops marched home to a hero's welcome.\nBut when the commander counted his men at the castle gate, something didn't add up.\n79... 80... 81. Wait, who was the extra guy?\nTurns out an Austrian liaison officer liked hanging out with them so much he tagged along for the march home.\nTwo years later, Liechtenstein shut its army down for good. Honestly, you might as well quit while you're ahead.",
    notes: 'Paste into ElevenLabs Text to Speech, choose a voice, select the v4 (11V4) model, and optionally enable Auto Tags. Generate speech twice and download the better take (the video usually preferred generation one). This is the version-two script output from the Gemini workflow.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Generate Title, Description & 9:16 Thumbnail',
    timestamp_seconds: 516,
    content: 'next',
    notes: 'Phase five returns the YouTube title, description, hashtags, and a Hindi dubbing script; phase six generates a matching 9:16 thumbnail. Type next to advance and accept each output. The workflow estimates roughly 1.5 hours to render over 2,000 frames.'
  }
].each do |attrs|
  prompt = ricks_stickman_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Channel & Video for DZBTjFTSO_I...'

infobuzz_channel = Channel.where('LOWER(handle) = ?', '@infobuzztechh').first ||
                   Channel.find_by(youtube_channel_id: 'UCeXefExX5nEW6o84vO4_DTw')

if infobuzz_channel.nil?
  infobuzz_channel = Channel.new(
    handle: '@infobuzztechh',
    name: 'InfoBuzz Tech',
    youtube_channel_id: 'UCeXefExX5nEW6o84vO4_DTw',
    url: 'https://www.youtube.com/@infobuzztechh',
    description: 'Tech tutorials and news on AI tools such as Google Gemini and Antigravity.'
  )
  if Youtube::ChannelFetcher.configured?
    infobuzz_channel_result = Youtube::ChannelFetcher.call('UCeXefExX5nEW6o84vO4_DTw')
    infobuzz_channel.apply_youtube_data(infobuzz_channel_result.data, overwrite: true) if infobuzz_channel_result.success?
  end
  infobuzz_channel.save!
  puts "Seeded Channel: #{infobuzz_channel.handle} (#{infobuzz_channel.name})"
end

antigravity_2_video = Video.find_or_initialize_by(youtube_video_id: 'DZBTjFTSO_I')
antigravity_2_video.channel ||= infobuzz_channel
antigravity_2_video.category ||= antigravity_category
antigravity_2_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  antigravity_2_result = Youtube::VideoFetcher.call('DZBTjFTSO_I')
  if antigravity_2_result.success?
    antigravity_2_video.apply_youtube_data(antigravity_2_result.data, overwrite: true)
    antigravity_2_video.channel ||= infobuzz_channel
    antigravity_2_video.category ||= antigravity_category
    antigravity_2_video.save!
    puts "Synced Video live from YouTube: #{antigravity_2_video.title} (#{antigravity_2_video.formatted_duration}, #{antigravity_2_video.view_count} views)"
  else
    antigravity_2_video.title = antigravity_2_video.title.presence || 'Google Antigravity 2.0: Setup + 3 Features Devs Are Switching For'
    antigravity_2_video.url = antigravity_2_video.url.presence || 'https://www.youtube.com/watch?v=DZBTjFTSO_I'
    antigravity_2_video.duration_seconds ||= 600
    antigravity_2_video.save!
  end
else
  antigravity_2_video.title = antigravity_2_video.title.presence || 'Google Antigravity 2.0: Setup + 3 Features Devs Are Switching For'
  antigravity_2_video.url = antigravity_2_video.url.presence || 'https://www.youtube.com/watch?v=DZBTjFTSO_I'
  antigravity_2_video.duration_seconds ||= 600
  antigravity_2_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Ask a Side Question with /btw',
    timestamp_seconds: 339,
    content: '/btw',
    notes: 'While a long task runs (the video shows an agent merging staging into main), type /btw followed by a quick question to open a side thread without interrupting the main task. The answer appears in a pane on the right; it can inspect the same project, check package.json or test coverage, and you can follow up there while the main thread keeps going.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Review with Four Parallel Specialists (/swarm)',
    timestamp_seconds: 375,
    content: '/swarm Review release 3.57.1 from four angles: security, quality assurance, regression testing, and code health.',
    notes: 'Launches parallel specialist agents that each examine the same change from a different angle, with a monitor watching for stalled work. The video\'s run produced zero P0-P2 security blockers, 126 functional tests passing, 13,584 regression tests passing, and caught a P2 billing race before release 3.57.2 shipped. Review the four results from the Overview, Board, Members, and Graph views without opening every agent thread.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Start a Dynamic Workflow (/run workflow)',
    timestamp_seconds: 492,
    content: '/run workflow',
    notes: 'Starts a dynamic workflow: a repeatable pipeline of agents, actions, and checks instead of wiring each step by hand. The video\'s workflow is written as workflow.py and fans out across 15 Python modules to audit exception handling. You can combine agents, loops, parallel fan-out, and verifiers in one workflow.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Run the Full Pipeline (/superboard run)',
    timestamp_seconds: 550,
    content: '/superboard run',
    notes: 'Runs the full pipeline for the orchestrator example: checks git preconditions, queues wave one as background tasks, then runs the custom workflow. Each step is inspectable and a verifier can request another pass. Use it to run repeated audits consistently without launching every agent manually.'
  }
].each do |attrs|
  prompt = antigravity_2_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video & Prompts for _ph4DWmSEDI...'

agent_teams_video = Video.find_or_initialize_by(youtube_video_id: '_ph4DWmSEDI')
agent_teams_video.channel ||= jonmacai_channel
agent_teams_video.category ||= antigravity_category
agent_teams_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  agent_teams_result = Youtube::VideoFetcher.call('_ph4DWmSEDI')
  if agent_teams_result.success?
    agent_teams_video.apply_youtube_data(agent_teams_result.data, overwrite: true)
    agent_teams_video.channel ||= jonmacai_channel
    agent_teams_video.category ||= antigravity_category
    agent_teams_video.save!
    puts "Synced Video live from YouTube: #{agent_teams_video.title} (#{agent_teams_video.formatted_duration}, #{agent_teams_video.view_count} views)"
  else
    agent_teams_video.title = agent_teams_video.title.presence || 'How To Run Agent Teams With Antigravity (Gemini Neon)'
    agent_teams_video.url = agent_teams_video.url.presence || 'https://www.youtube.com/watch?v=_ph4DWmSEDI'
    agent_teams_video.duration_seconds ||= 888
    agent_teams_video.save!
  end
else
  agent_teams_video.title = agent_teams_video.title.presence || 'How To Run Agent Teams With Antigravity (Gemini Neon)'
  agent_teams_video.url = agent_teams_video.url.presence || 'https://www.youtube.com/watch?v=_ph4DWmSEDI'
  agent_teams_video.duration_seconds ||= 888
  agent_teams_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Clean Up Domain Renewals and DNS (Browser Agent)',
    timestamp_seconds: 265,
    content: 'Open my domain registrar. Turn off auto-renew on every domain except my main site. Then look at the DNS records and clean out the junk. Keep the records that connect my site to my host and my email. And before you delete any DNS record, list them all and wait for my okay.',
    notes: 'Type /browser in the prompt box and pick the browser agent preset first, then send this task. Name your main site explicitly and state what it must never touch. It opens the registrar in a real browser, stops for you to log in yourself, flips each auto-renew toggle, then writes out every DNS record in a table and waits for approval before deleting anything.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Organize Every Receipt on the Laptop',
    timestamp_seconds: 375,
    content: 'Find every receipt and bill on my laptop. Put them all in a single receipts folder on my desktop. Rename each file with the date and the shop. Stay out of my documents folder. Skip duplicates and anything that isn\'t a real payment. Then tell me what you skipped and why.',
    notes: 'Run in Auto mode for the first pass so every move is confirmed; switch to Turbo only once the limits are this clear. On a first run, ask it to copy files instead of moving them so nothing is lost if a rule is off. The skip list lets you check its work quickly. Afterward the folder sorts by name into date-then-shop order.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Sync the Organized Files to Google Sheets',
    timestamp_seconds: 453,
    content: 'Add everything you just organized to my expenses sheet, but only the ones that aren\'t in it yet.',
    notes: 'Sent in the same chat right after the receipts pass, so the agent already knows the files. The "only the ones that aren\'t in it yet" clause prevents duplicate rows. Afterward, sort the sheet by date and compare its rows with the files in the receipts folder; tidy formatting by matching new rows to the old ones. Other apps can be connected via Customizations > search, or Create under Installed to have the agent build the integration.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Build a Free Loom Clone with Orchestrator',
    timestamp_seconds: 546,
    content: 'Build me a free version of Loom. Record my screen with my face in a small circle. Then save the video to my desktop as an MP4.',
    notes: 'Select Orchestrator in the model menu and set a planner (Neon or Claude Opus) plus a cheap executor (Hydrogen or Sonnet) under Settings > Models. Create a project folder first (New Project > Free Loom) so output lands there. Check View Usage before and after the build to see the real quota cost. No coding knowledge needed: just say what the app does and where the file goes.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Build a Focus Mode Chrome Extension',
    timestamp_seconds: 656,
    content: 'Build me a Chrome extension that, during work hours on weekdays, hides my YouTube home feed, shorts, and my Instagram feed. Instead, show a calm photo and a countdown to the end of my workday.',
    notes: 'Create a project folder called Focus Mode first. Install it in Chrome via the extensions page: turn on Developer mode, click Load unpacked, and pick the whole folder (not a single file inside it). To apply later changes, ask the agent to edit the files and click the reload arrow on the extension card. No publishing required.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Build a Tab Organizer Chrome Extension',
    timestamp_seconds: 711,
    content: 'Build a Chrome extension with a button that tidies all my open tabs into colored groups by topic, and another button that closes duplicate tabs.',
    notes: 'Load it the same way as any unpacked extension. Test by closing duplicates first, then hitting tidy: tabs should group into categories like email, AI, videos, and documents. If it mislabels a category, tell it and it will fix the grouping rules.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Run a Swarm for Sales Outreach Research',
    timestamp_seconds: 765,
    content: '/swarm Find companies that just opened a new location, raised money, or launched something big, because they\'re likely to need marketing help. For each one, find the decision maker and a public email. Write a short first email that mentions their news. Save each email as a draft in my Gmail. Don\'t send anything. List where you found each fact. Have someone open every link to check it. Skip anyone you\'d have to guess about.',
    notes: 'Type /swarm and select it, then send. A coordinator splits the job into scouts, verifiers, and a drafter; watch progress on the shared board. The guardrails matter: drafts only (never send), cite every fact, have a separate agent verify links, and skip anyone you would have to guess about. When done, open Tasks to trace each email back to who found and checked the fact, then review drafts in Gmail before sending yourself.'
  }
].each do |attrs|
  prompt = agent_teams_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Channel & Video for CO81ymgLpCI...'

jonmac_channel = Channel.where('LOWER(handle) = ?', '@jonmac').first ||
                 Channel.find_by(youtube_channel_id: 'UC21BTzNwbWbQF4d22iq950w')

if jonmac_channel.nil?
  jonmac_channel = Channel.new(
    handle: '@JonMac',
    name: 'Jon Mac',
    youtube_channel_id: 'UC21BTzNwbWbQF4d22iq950w',
    url: 'https://www.youtube.com/@JonMac',
    description: 'AI news, model breakdowns and practical AI systems from Jon Mac.'
  )
  if Youtube::ChannelFetcher.configured?
    jonmac_channel_result = Youtube::ChannelFetcher.call('UC21BTzNwbWbQF4d22iq950w')
    jonmac_channel.apply_youtube_data(jonmac_channel_result.data, overwrite: true) if jonmac_channel_result.success?
  end
  jonmac_channel.save!
  puts "Seeded Channel: #{jonmac_channel.handle} (#{jonmac_channel.name})"
end

weekly_ai_video = Video.find_or_initialize_by(youtube_video_id: 'CO81ymgLpCI')
weekly_ai_video.channel ||= jonmac_channel
weekly_ai_video.category ||= ai_studio_category
weekly_ai_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  weekly_ai_result = Youtube::VideoFetcher.call('CO81ymgLpCI')
  if weekly_ai_result.success?
    weekly_ai_video.apply_youtube_data(weekly_ai_result.data, overwrite: true)
    weekly_ai_video.channel ||= jonmac_channel
    weekly_ai_video.category ||= ai_studio_category
    weekly_ai_video.save!
    puts "Synced Video live from YouTube: #{weekly_ai_video.title} (#{weekly_ai_video.formatted_duration}, #{weekly_ai_video.view_count} views)"
  else
    weekly_ai_video.title = weekly_ai_video.title.presence || 'I Replaced Claude Opus With Gemini Neon (INSANE results)'
    weekly_ai_video.url = weekly_ai_video.url.presence || 'https://www.youtube.com/watch?v=CO81ymgLpCI'
    weekly_ai_video.duration_seconds ||= 907
    weekly_ai_video.save!
  end
else
  weekly_ai_video.title = weekly_ai_video.title.presence || 'I Replaced Claude Opus With Gemini Neon (INSANE results)'
  weekly_ai_video.url = weekly_ai_video.url.presence || 'https://www.youtube.com/watch?v=CO81ymgLpCI'
  weekly_ai_video.duration_seconds ||= 907
  weekly_ai_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Build a LEGO-Style Cottage (Gemini 4 Helium Demo)',
    timestamp_seconds: 121,
    content: 'A LEGO-style cottage on a round base with a green tile roof, a bonsai tree, a stream made of blue studs, and an otter on a little bridge holding a card.',
    notes: 'Demo built from a text prompt with Gemini 4 Helium (rumored to replace the Flash-Lite tier). The output is an explorable 3D scene: orbit the camera and zoom in on individual pieces. The point: a small, cheap model now produces what used to require a top-tier model.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Build a Spin-able 3D F1 Car (Gemini 4 Helium Demo)',
    timestamp_seconds: 143,
    content: 'A red F1 car you can spin around in 3D, with camera presets for the front, rear, suspension, and cockpit.',
    notes: 'Second Helium demo. It returns an interactable 3D model with preset camera angles instead of a static render.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Build a Voxel Pagoda (Gemini 4 Helium Demo)',
    timestamp_seconds: 152,
    content: 'A voxel pagoda on a floating island with cherry blossom trees and a small pond, plus a day and night cycle.',
    notes: 'Third Helium demo. It added a day/night cycle; the sky changes color and lanterns light up. These are early, hand-picked demos, but they show small models closing the gap fast.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Spend a Banked Quota Reset (/usage)',
    timestamp_seconds: 669,
    content: '/usage',
    notes: 'Antigravity CLI adds banked quota resets: they refill both the short-window and weekly limits to full without changing the normal weekly reset schedule. They stay locked until remaining quota runs low. Open /usage and turn one on; Antigravity spends the reset closest to expiring first. If a task runs out of quota halfway, the agent pauses, offers a banked reset, then resumes where it stopped.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Triage Gmail from Antigravity (/gmail)',
    timestamp_seconds: 712,
    content: '/gmail',
    notes: 'The Gmail plugin in the marketplace adds a /gmail command. Use it to triage unread mail, draft replies, organize threads, and archive messages from inside Antigravity. Nothing is sent until you approve it.'
  }
].each do |attrs|
  prompt = weekly_ai_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Channel & Video for OH8k069FERs...'

claydesk_channel = Channel.where('LOWER(handle) = ?', '@claydesk').first ||
                   Channel.find_by(youtube_channel_id: 'UCqtyfC2dK5gmoQZuuIbGjgA')

if claydesk_channel.nil?
  claydesk_channel = Channel.new(
    handle: '@claydesk',
    name: 'ClayDesk E-Learning',
    youtube_channel_id: 'UCqtyfC2dK5gmoQZuuIbGjgA',
    url: 'https://www.youtube.com/@claydesk',
    description: 'Practical software, cloud and AI training from ClayDesk, led by Dr. Syed Raza.'
  )
  if Youtube::ChannelFetcher.configured?
    claydesk_channel_result = Youtube::ChannelFetcher.call('UCqtyfC2dK5gmoQZuuIbGjgA')
    claydesk_channel.apply_youtube_data(claydesk_channel_result.data, overwrite: true) if claydesk_channel_result.success?
  end
  claydesk_channel.save!
  puts "Seeded Channel: #{claydesk_channel.handle} (#{claydesk_channel.name})"
end

antigravity_full_course_video = Video.find_or_initialize_by(youtube_video_id: 'OH8k069FERs')
antigravity_full_course_video.channel ||= claydesk_channel
antigravity_full_course_video.category ||= antigravity_category
antigravity_full_course_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  antigravity_full_course_result = Youtube::VideoFetcher.call('OH8k069FERs')
  if antigravity_full_course_result.success?
    antigravity_full_course_video.apply_youtube_data(antigravity_full_course_result.data, overwrite: true)
    antigravity_full_course_video.channel ||= claydesk_channel
    antigravity_full_course_video.category ||= antigravity_category
    antigravity_full_course_video.save!
    puts "Synced Video live from YouTube: #{antigravity_full_course_video.title} (#{antigravity_full_course_video.formatted_duration}, #{antigravity_full_course_video.view_count} views)"
  else
    antigravity_full_course_video.title = antigravity_full_course_video.title.presence || 'Google Antigravity Full Course 2026 | Antigravity 2.0 App, CLI, SDK & AI Agents'
    antigravity_full_course_video.url = antigravity_full_course_video.url.presence || 'https://www.youtube.com/watch?v=OH8k069FERs'
    antigravity_full_course_video.duration_seconds ||= 18_465
    antigravity_full_course_video.save!
  end
else
  antigravity_full_course_video.title = antigravity_full_course_video.title.presence || 'Google Antigravity Full Course 2026 | Antigravity 2.0 App, CLI, SDK & AI Agents'
  antigravity_full_course_video.url = antigravity_full_course_video.url.presence || 'https://www.youtube.com/watch?v=OH8k069FERs'
  antigravity_full_course_video.duration_seconds ||= 18_465
  antigravity_full_course_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'First Agent Task: Welcome Script (CLI)',
    timestamp_seconds: 1923,
    content: 'Create welcome.py for Harbourlight Coffee. It prints a short welcome message and the opening hours. Then run it.',
    notes: 'Plain English with three jobs: the goal, the file contents, and a run so the output becomes evidence. The agent invents the opening hours, so supply real facts in real work.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Follow-Up: Add a Promo Line',
    timestamp_seconds: 2016,
    content: 'Add a promo line to the greeting, use the code FRESH10 for 10% off your first order, and run it again.',
    notes: 'Sent in the same conversation, so the agent knows the file without being told. In Auto mode it edits and reruns with no approval prompt.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Read-Only Project Recon Prompt',
    timestamp_seconds: 2432,
    content: "List the project's test command and its main entry file, explain how it found each, and don't edit anything.",
    notes: 'A safe read-only prompt for watching the agent loop: inspect, plan, call a tool, read the result, iterate. Press Control+O in the CLI to expand tool details.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Compact with a Focus (/compact)',
    timestamp_seconds: 2741,
    content: '/compact keep the key decisions and file paths',
    notes: 'Summarises earlier turns into a checkpoint so the agent continues from a smaller context. Run /context afterwards to see the saved tokens.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Goal + Scope + Constraints + Verification',
    timestamp_seconds: 3094,
    content: "In the Kestrel Fitness class-booking app, a booked-out class should show a Class full label. Goal: show the label on the class card. Scope: only the class card file and its test. Constraints: no new dependencies, and keep the prop names. Check: add a test, then run it.",
    notes: 'The four-part prompt the video teaches. The runnable check is the point: it lets the agent prove the label renders without being asked.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Layered Verification Prompt',
    timestamp_seconds: 3403,
    content: 'Run the unit tests, start the dev server, and use /browser to verify the main page loads with no console errors. Check for horizontal overflow at desktop and phone widths too. Show me the test diffs first.',
    notes: 'Verification in layers: tests, a live browser check, and a review of test diffs. Naming the evidence (zero console errors, no overflow) is what makes the check objective.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Browser Check with Saved Screenshot',
    timestamp_seconds: 6975,
    content: "Open it in the browser, click the main flow, and save a screenshot to the conversation's artifacts.",
    notes: 'Unit tests cannot see a blank render. Saving the screenshot as an artifact lets you select a region and comment on it before committing.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Generate a PreToolUse Safety Hook (/agy-customizations)',
    timestamp_seconds: 8272,
    content: '/agy-customizations Create a PreToolUse hook that blocks git push --force.',
    notes: 'The command loads the customization guide so the agent writes hooks.json in the documented format. Check it with /hooks, then test a force push in a scratch repo.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Scaffold an MCP App (/mcp-app development)',
    timestamp_seconds: 8908,
    content: '/mcp-app development Build a release checklist tracker with an inline card and a side panel board.',
    notes: 'Scaffolds an MCP App against the exact host requirements. UI resources are fetched on mount, so close and reopen the view after editing the HTML.'
  },
  {
    position: 10,
    prompt_type: 'text',
    title: 'Debug a Skill That Will Not Load',
    timestamp_seconds: 9481,
    content: '/agy-customizations My deploy skill never shows up as /deploy. Figure out why.',
    notes: 'Loads the customization guide first, then checks documented locations, folder depth, the SKILL.md name and its frontmatter. Also run /skills reload in the CLI.'
  },
  {
    position: 11,
    prompt_type: 'text',
    title: 'Add a Function and Let the House Rule Apply',
    timestamp_seconds: 9707,
    content: 'Add a function status_message to intake.py telling the client the organization has received their form and will reply within two working days.',
    notes: 'The house-style rule is always on, so the agent adds a one-line docstring and uses British spelling even though the prompt says organization with a z. Check the diff for proof.'
  },
  {
    position: 12,
    prompt_type: 'text',
    title: 'Run a Skill as a Slash Command (/write-intake-summary)',
    timestamp_seconds: 9762,
    content: '/write-intake-summary',
    notes: 'Runs the workspace skill that writes a four-heading intake summary (Client, Matter, Urgency, Next step) with no legal advice. The CLI turns every skill into a slash command.'
  },
  {
    position: 13,
    prompt_type: 'text',
    title: 'Explain Rule vs Skill Locations',
    timestamp_seconds: 9799,
    content: '/agy-customizations Which of my two files is the rule, which is the skill, and where does each live?',
    notes: 'The built-in skill loads the customization guide before answering. Use it whenever a rule or skill fails to load.'
  },
  {
    position: 14,
    prompt_type: 'text',
    title: 'Parallel Code Review Workflow (/run-workflow)',
    timestamp_seconds: 10503,
    content: '/run-workflow List the changed files in the Harbourlight Coffee checkout, review each in parallel, and log one verdict per file.',
    notes: 'The agent writes a Python script that fans out one reviewer per file and returns only the verdicts. Read the script before you approve it.'
  },
  {
    position: 15,
    prompt_type: 'text',
    title: 'One-Time Deploy Check Timer (/schedule)',
    timestamp_seconds: 10806,
    content: '/schedule In ten minutes, check whether the deploy to staging finished, and summarise any errors.',
    notes: 'A conversation-scoped timer. The agent ends its turn instead of sleeping, so you can keep chatting; /tasks lists and cancels it.'
  },
  {
    position: 16,
    prompt_type: 'text',
    title: 'Recurring CI Poll (/schedule)',
    timestamp_seconds: 10812,
    content: '/schedule Every two minutes, for the next thirty minutes, poll the CI status for a pull request, and say when it goes green.',
    notes: 'A recurring cron-style schedule with an optional iteration cap. Use /automation instead for jobs that must survive restarts.'
  },
  {
    position: 17,
    prompt_type: 'text',
    title: 'Swarm Lab: Tests and Docstrings per Module',
    timestamp_seconds: 11473,
    content: '/swarm Create a unittest file for each module (pricing, inventory, orders), add a docstring to every function, and remove the TODO line. Use one worker per module, and a verifier that runs python3 -m unittest at the end.',
    notes: 'A good swarm prompt names the split, the job and the check. The verifier runs the suite after all workers finish; still run the tests yourself.'
  },
  {
    position: 18,
    prompt_type: 'text',
    title: 'First CLI Task: Fetch Page Text',
    timestamp_seconds: 11999,
    content: 'Write a simple Python script to fetch web page text.',
    notes: 'First task in an empty practice folder. The agent indexes the workspace, creates main.py, and asks you to approve the file.'
  },
  {
    position: 19,
    prompt_type: 'text',
    title: 'Run the Script and Show Output',
    timestamp_seconds: 12011,
    content: 'Run the script and show the output.',
    notes: 'Follow-up in the same conversation. In Auto mode the command runs inside the terminal sandbox without prompting.'
  },
  {
    position: 20,
    prompt_type: 'text',
    title: 'Headless Diagnosis (No Edits)',
    timestamp_seconds: 13683,
    content: 'Diagnose why the ten-bags test fails. Diagnose only; do not edit any files.',
    notes: 'Run headless with agy -p. Check git status to confirm the diagnosis changed nothing, then continue the conversation with agy -c.'
  },
  {
    position: 21,
    prompt_type: 'text',
    title: 'Continue the Conversation and Fix the Bug',
    timestamp_seconds: 13800,
    content: 'Fix that bug, then run the tests.',
    notes: 'Continues the headless conversation with agy -c, so the agent already knows which bug. Review the one-line change with /diff and run the tests yourself.'
  },
  {
    position: 22,
    prompt_type: 'text',
    title: 'Migrate Another Agent Setup',
    timestamp_seconds: 16830,
    content: 'Import my setup from Claude Code into Antigravity.',
    notes: 'Writes everything into one reversible plugin under .gemini/config/plugins and never touches the original Claude Code files. Review the summary before confirming.'
  },
  {
    position: 23,
    prompt_type: 'text',
    title: 'Capstone Plan Brief: Promo Codes (/plan)',
    timestamp_seconds: 17737,
    content: '/plan SPRING10 gives 10% off the subtotal. Codes are case-insensitive. An expired or unknown code is refused with a clear message. A code cannot be used twice in one cart.',
    notes: 'Capstone brief. The agent explores first, interviews you on open decisions, then writes an implementation plan and waits for approval.'
  },
  {
    position: 24,
    prompt_type: 'text',
    title: 'Correct the Plan and Build',
    timestamp_seconds: 17907,
    content: 'The plan looks right. Use one promo code per cart, no stacking. Go ahead and implement it with tests.',
    notes: 'Overrules the interview recommendation in words. The agent edits cart.py, adds eight tests, and runs the suite.'
  },
  {
    position: 25,
    prompt_type: 'text',
    title: 'Follow-Up Documentation Request',
    timestamp_seconds: 18066,
    content: 'Add a short promo codes section to the README, with a usage example.',
    notes: 'A small follow-up as its own request. The agent edits only the README but still reruns the tests, which the message did not ask for.'
  }
].each do |attrs|
  prompt = antigravity_full_course_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for 92Fcxr1XEFw...'

james_advanced_video = Video.find_or_initialize_by(youtube_video_id: '92Fcxr1XEFw')
james_advanced_video.channel ||= jamesnocode_channel
james_advanced_video.category ||= antigravity_category
james_advanced_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  james_advanced_result = Youtube::VideoFetcher.call('92Fcxr1XEFw')
  if james_advanced_result.success?
    james_advanced_video.apply_youtube_data(james_advanced_result.data, overwrite: true)
    james_advanced_video.channel ||= jamesnocode_channel
    james_advanced_video.category ||= antigravity_category
    james_advanced_video.save!
    puts "Synced Video live from YouTube: #{james_advanced_video.title} (#{james_advanced_video.formatted_duration}, #{james_advanced_video.view_count} views)"
  else
    james_advanced_video.title = james_advanced_video.title.presence || 'Learn 90% of Google Antigravity\'s Advanced Features in Under 25 Minutes (2026)'
    james_advanced_video.url = james_advanced_video.url.presence || 'https://www.youtube.com/watch?v=92Fcxr1XEFw'
    james_advanced_video.duration_seconds ||= 1516
    james_advanced_video.save!
  end
else
  james_advanced_video.title = james_advanced_video.title.presence || 'Learn 90% of Google Antigravity\'s Advanced Features in Under 25 Minutes (2026)'
  james_advanced_video.url = james_advanced_video.url.presence || 'https://www.youtube.com/watch?v=92Fcxr1XEFw'
  james_advanced_video.duration_seconds ||= 1516
  james_advanced_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Build the Tiny Museum Skeleton',
    timestamp_seconds: 342,
    content: 'Create a small museum website called Tiny Museum. Add a home page and three empty room pages: kitchen, desk, and garage. Set up the shared colors and fonts, and do not add any objects yet.',
    notes: 'Keeps the first step small so the structure is visible before helpers fill it in. The agent lists the five files it made: the home page, three room pages, and a colors/fonts file.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Fan Out One Sub-Agent per Room',
    timestamp_seconds: 440,
    content: 'Create one sub-agent per room: kitchen, desk, and garage. Each room needs four everyday objects. Give every object a museum label, the year it was acquired, and one fun fact. Keep each helper focused only on its own room.',
    notes: 'Naming how many helpers you want and what each owns is what makes the main agent split the job. Three curator cards run at once; each helper only reads its own room files.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Create a Custom Copy-Editor Sub-Agent',
    timestamp_seconds: 567,
    content: 'Create a custom sub-agent called museum-copy-editor. Description: use this after any museum label is written or changed. It reads the museum labels, fixes spelling and grammar, keeps every label under 40 words, does not add objects or touch the design, and finishes with a list of what changed.',
    notes: 'A custom sub-agent is just a text file in .agents/agents. The description is the trigger the main agent uses to decide when to delegate, so write it in the words you would use in a request.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Run the Copy Editor on the Kitchen',
    timestamp_seconds: 611,
    content: 'Run the museum-copy-editor sub-agent on the kitchen room.',
    notes: 'A card called museum copy editor appears while it works. It only edits label text; it does not add objects or change the design.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Create the Museum Label Voice Skill',
    timestamp_seconds: 770,
    content: 'Create a skill called museum-label-voice. Description: use whenever the agent writes text for an object page. Instructions: write like a real museum label: calm, a little grand, and slightly too serious for the object. Start with the object name in bold, then the year acquired, then two sentences of description, then one fun fact. No exclamation marks, and never more than 40 words.',
    notes: 'Only the name and description load until a matching task appears. The 40-word rule also matches the copy editor: the skill tells the writer the rule, the editor checks it.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Add Desk Objects Without Naming the Skill',
    timestamp_seconds: 843,
    content: 'Add two objects to the desk room, a paperclip and a sticky note.',
    notes: 'The skill is not mentioned. The agent sees the request is about an object page, loads museum-label-voice on its own, and follows the bold name, year acquired, two sentences, and fun fact structure.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Add a Guardrail Hook Before Deletions',
    timestamp_seconds: 965,
    content: 'Create a hook called protect-rooms-deletion that runs before any file deletion inside the rooms folder and asks me first. Write it to .agents/hooks.json and explain every line in plain English.',
    notes: 'Hooks check what the agent is about to do and can allow, ask, or block. The hook runs a small script, protect_rooms; if a delete targets the rooms folder, it asks before continuing.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Dry-Run Test the Deletion Guardrail',
    timestamp_seconds: 989,
    content: 'Test the protect-rooms-deletion hook with a pretend delete inside the rooms folder. Do not actually delete anything.',
    notes: 'The agent runs a dry run through the script to prove the guardrail fires. Do this before handing an agent any job that runs unattended.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Automate the Object of the Day',
    timestamp_seconds: 1232,
    content: 'Pick one everyday object that isn\'t in the museum yet. Add it to the right room using the museum label skill, and put it on the home page as the object of the day.',
    notes: 'An automation is a prompt plus a timer. Schedule it every 10 minutes in the Automations panel to watch the first run, then turn it off. Every run starts a fresh agent on the flash model and keeps its own conversation.'
  }
].each do |attrs|
  prompt = james_advanced_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for 7YHTQ7hwj40...'

james_commands_video = Video.find_or_initialize_by(youtube_video_id: '7YHTQ7hwj40')
james_commands_video.channel ||= jamesnocode_channel
james_commands_video.category ||= antigravity_category
james_commands_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  james_commands_result = Youtube::VideoFetcher.call('7YHTQ7hwj40')
  if james_commands_result.success?
    james_commands_video.apply_youtube_data(james_commands_result.data, overwrite: true)
    james_commands_video.channel ||= jamesnocode_channel
    james_commands_video.category ||= antigravity_category
    james_commands_video.save!
    puts "Synced Video live from YouTube: #{james_commands_video.title} (#{james_commands_video.formatted_duration}, #{james_commands_video.view_count} views)"
  else
    james_commands_video.title = james_commands_video.title.presence || 'Learn 90% of Google Antigravity 2 in Under 25 Minutes (2026 Update)'
    james_commands_video.url = james_commands_video.url.presence || 'https://www.youtube.com/watch?v=7YHTQ7hwj40'
    james_commands_video.duration_seconds ||= 1561
    james_commands_video.save!
  end
else
  james_commands_video.title = james_commands_video.title.presence || 'Learn 90% of Google Antigravity 2 in Under 25 Minutes (2026 Update)'
  james_commands_video.url = james_commands_video.url.presence || 'https://www.youtube.com/watch?v=7YHTQ7hwj40'
  james_commands_video.duration_seconds ||= 1561
  james_commands_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Plan the Daily 5 Game (/plan)',
    timestamp_seconds: 393,
    content: '/plan Build a daily five-letter word game called Daily 5. Each guess is five letters. A letter turns green if it is in the right spot, yellow if it is in the word but in the wrong spot, and gray if it is not in the word at all. Players get six tries.

Repeated letters: a letter can only light up as many times as it appears in the answer. Example: if the answer is CRANE and the guess is EERIE, only the last E is green because it is in the right spot; the first two are gray because CRANE has only one E.

Create a list of answer words, and accept any real five-letter word as a guess. For now, choose a new random answer word every game; we will make it daily later.

Done when the app builds and the tests pass, including a test for the CRANE and EERIE repeated-letters example.',
    notes: 'The plan is the reason this build worked on the first try. Notice it stops at an implementation plan card; nothing is written until you approve it.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Approve the Plan and Build',
    timestamp_seconds: 560,
    content: 'Looks good, go ahead.',
    notes: 'A /plan request always waits for approval. If the plan were wrong, you would reply and it would fix the plan before touching any code.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Explain the Trickiest Logic',
    timestamp_seconds: 730,
    content: 'Explain the trickiest part of the scoring logic in plain English, including why greens are assigned before yellows and where that code lives.',
    notes: 'A 30-second habit on every build. If the agent cannot explain the tricky part simply, that is a warning sign. It is also the best debugging tool: ask for an explanation before asking for a fix.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Turn It into a Daily Game (/goal)',
    timestamp_seconds: 907,
    content: '/goal Make Daily 5 a real daily game. Work out the answer word from the date with no server: count days since January 1, 2026 as puzzle 1, and use that number to pick from the word list so everyone gets the same word on the same day. Save the current game so a reload keeps the guesses and colors. Add a stats panel for games played, win rate, and streak. The streak counts back-to-back days only, and a loss or a skipped day resets it to zero. Done when tests for the date, save, and streak rules pass and the build passes.',
    notes: 'Goal is for when you already know what you want and the question is whether it is really finished. The agent keeps working until the tests and build pass, then stops.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Add Sharing and Phone Layout',
    timestamp_seconds: 1156,
    content: 'Add a share button that copies the result as a grid of colored squares with no letters, plus the puzzle number and the score out of six. Make the board and keyboard fit a 390px-wide phone screen with no scrolling, and keep the stats panel working.',
    notes: 'For a small, clear change you do not need /plan or /goal. Naming a real width (390px) gives the agent something checkable instead of a vague mobile-friendly request.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Schedule a Test and Build Check (/schedule)',
    timestamp_seconds: 1328,
    content: '/schedule In 2 minutes, run the full test suite and the build, and report the results.',
    notes: 'A one-time timer. It appears as a running task above the message box; when it fires, the agent reports back on its own.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Monthly Word-List Check (/schedule)',
    timestamp_seconds: 1406,
    content: '/schedule On the first day of each month, check that the answer word list still has enough words for the coming year, and warn me if it does not.',
    notes: 'Recurring schedules live under Scheduled Tasks. This is the kind of check you would never remember to run by hand.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Save Project Rules (/learn)',
    timestamp_seconds: 1426,
    content: '/learn Remember these project rules: the project is already set up, so do not reinstall packages. Run the tests once at the end, not after every change. Do not click through the app in the browser; I will check it myself.',
    notes: '/learn looks back at the corrections you made, proposes rules, and saves nothing until you approve. It writes them to agents.md so future prompts can be shorter.'
  }
].each do |attrs|
  prompt = james_commands_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for EB4-udhgVaY...'

james_beginners_video = Video.find_or_initialize_by(youtube_video_id: 'EB4-udhgVaY')
james_beginners_video.channel ||= jamesnocode_channel
james_beginners_video.category ||= antigravity_category
james_beginners_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  james_beginners_result = Youtube::VideoFetcher.call('EB4-udhgVaY')
  if james_beginners_result.success?
    james_beginners_video.apply_youtube_data(james_beginners_result.data, overwrite: true)
    james_beginners_video.channel ||= jamesnocode_channel
    james_beginners_video.category ||= antigravity_category
    james_beginners_video.save!
    puts "Synced Video live from YouTube: #{james_beginners_video.title} (#{james_beginners_video.formatted_duration}, #{james_beginners_video.view_count} views)"
  else
    james_beginners_video.title = james_beginners_video.title.presence || 'Google Antigravity 2.0 Tutorial for Beginners: Learn 90% Of Antigravity in Under 25 Minutes'
    james_beginners_video.url = james_beginners_video.url.presence || 'https://www.youtube.com/watch?v=EB4-udhgVaY'
    james_beginners_video.duration_seconds ||= 1359
    james_beginners_video.save!
  end
else
  james_beginners_video.title = james_beginners_video.title.presence || 'Google Antigravity 2.0 Tutorial for Beginners: Learn 90% Of Antigravity in Under 25 Minutes'
  james_beginners_video.url = james_beginners_video.url.presence || 'https://www.youtube.com/watch?v=EB4-udhgVaY'
  james_beginners_video.duration_seconds ||= 1359
  james_beginners_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Recommend the Safest Stack',
    timestamp_seconds: 791,
    content: 'Recommend the safest stack for a new browser-based local favorites app. The app should be mobile-first, run locally in the browser, persist data in local storage, and use Leaflet with OpenStreetMap tiles for a real map without an API key.',
    notes: 'Use a strong thinking model for planning; the video uses Gemini 3.1 Pro High so the foundation is right. The reply recommends React, TypeScript, React Router, Leaflet, and local storage.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Run the Setup Commands',
    timestamp_seconds: 861,
    content: 'Go ahead and run these setup commands.',
    notes: 'With a good plan in place, switch to low thinking for setup. The agent just needs to run the commands, not reason hard.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Plan the Local Favorites Build',
    timestamp_seconds: 895,
    content: 'The app is called Local Favorites, a mobile-first web app for saving personal places, with a places list, place detail, collections, and a real Leaflet map using OpenStreetMap tiles without an API key. Do not edit files yet. Plan the build for a new Local Favorites app using React and TypeScript.',
    notes: 'The key phrase is "Do not edit files yet." It forces a plan first, which is cheaper to fix than code. Switch back to high thinking for this step.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Create the App Shell',
    timestamp_seconds: 946,
    content: 'Create the Local Favorites app shell from the empty project using the chosen React and TypeScript stack. Build the navigation and responsive layout, add demo data, and wire up local-storage persistence.',
    notes: 'Stay on the planning model. Get the shell, routing, demo data, and persistence in place before adding real screens.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Fix the Console Syntax Error',
    timestamp_seconds: 985,
    content: 'Fix this error. Here is the exact message from the browser console: <paste the error here>.',
    notes: 'Habit from the video: open the browser console, copy the exact error, and paste it. Keep a strong model for the fix.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Build the Places and Add Place Pages',
    timestamp_seconds: 1010,
    content: 'Build the places page and the add place page. Users should be able to search, filter, and add a place, and the saved data must still be there after a refresh. Keep the mobile-first layout.',
    notes: 'Build the first real user flow and check local storage by refreshing the page. Switch to low thinking; this is straightforward.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Tell It to Continue',
    timestamp_seconds: 1033,
    content: 'Continue.',
    notes: 'When the agent stalls for a few minutes with no file changes, stop it and send "Continue" instead of rewriting the whole prompt.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Build the Place Detail Page',
    timestamp_seconds: 1110,
    content: 'Build the place detail page with edit and delete actions, full notes, tags, rating, coordinates, and status controls. Add collections so places can be grouped.',
    notes: 'This turns the list into a multi-page flow without any backend. Detail, edit, delete, and collections all run in the browser.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Add the Leaflet Map',
    timestamp_seconds: 1192,
    content: 'Install and wire Leaflet or React Leaflet. Build the map page using OpenStreetMap tile URLs with proper attribution. Verify the pins, refresh persistence, and the responsive layout before calling it done.',
    notes: 'Use the high thinking model here; Leaflet has a known default marker icon bug that the agent should fix. An optional review pass can use Claude Sonnet thinking.'
  },
  {
    position: 10,
    prompt_type: 'text',
    title: 'Debug the Map Error',
    timestamp_seconds: 1247,
    content: 'Debug this error. Here is the exact message from the browser console: <paste the error here>.',
    notes: 'Same debugging habit as before. Copy the console error, paste it, and let the agent find and fix the bug before you trust the map.'
  }
].each do |attrs|
  prompt = james_beginners_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for 0IPMke6hi1Y...'

james_twenty_video = Video.find_or_initialize_by(youtube_video_id: '0IPMke6hi1Y')
james_twenty_video.channel ||= jamesnocode_channel
james_twenty_video.category ||= antigravity_category
james_twenty_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  james_twenty_result = Youtube::VideoFetcher.call('0IPMke6hi1Y')
  if james_twenty_result.success?
    james_twenty_video.apply_youtube_data(james_twenty_result.data, overwrite: true)
    james_twenty_video.channel ||= jamesnocode_channel
    james_twenty_video.category ||= antigravity_category
    james_twenty_video.save!
    puts "Synced Video live from YouTube: #{james_twenty_video.title} (#{james_twenty_video.formatted_duration}, #{james_twenty_video.view_count} views)"
  else
    james_twenty_video.title = james_twenty_video.title.presence || 'Learn 90% of Google Antigravity in Under 20 Minutes (2026 Update)'
    james_twenty_video.url = james_twenty_video.url.presence || 'https://www.youtube.com/watch?v=0IPMke6hi1Y'
    james_twenty_video.duration_seconds ||= 1162
    james_twenty_video.save!
  end
else
  james_twenty_video.title = james_twenty_video.title.presence || 'Learn 90% of Google Antigravity in Under 20 Minutes (2026 Update)'
  james_twenty_video.url = james_twenty_video.url.presence || 'https://www.youtube.com/watch?v=0IPMke6hi1Y'
  james_twenty_video.duration_seconds ||= 1162
  james_twenty_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Render Data as Generative UI',
    timestamp_seconds: 544,
    content: 'Here is my monthly software spend by tool: <paste the numbers>. Render this inline as a generative UI bar chart and tell me which tool is the largest monthly expense.',
    notes: 'Generative UI renders a real interactive mini app inside the conversation, not an image. The chart calculated that dev tools lead the monthly spend at $88 a month.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Plan the Subscription Tracker',
    timestamp_seconds: 684,
    content: 'Build a small subscription tracker web app from this empty folder.

Goal: track subscriptions with a running monthly total, a true annual total, and upcoming renewals.

Context: local-first, no backend. Data persists in browser local storage. Use React, TypeScript, and Vite with React Router.

Constraints: keep it small; do not add a backend or auth.

Done when: the app builds, the routes work, data survives a refresh, and a manual test checklist passes.

Do not edit files yet. Plan first and show me the files, data model, and risks.',
    notes: 'Start in plan mode. The reply stops with an implementation plan artifact and asks for confirmation before writing any files.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Build the App Shell and Data Foundation',
    timestamp_seconds: 763,
    content: 'Build the app shell and data foundation only. No feature pages yet. Create the React, TypeScript, and Vite scaffold with React Router, a responsive layout with navigation for subscriptions, settings, and overview, and the data layer and types with seeded demo data. Verify the build.',
    notes: 'Foundation first: scaffold, navigation, and data layer. This is where the seeded demo data comes from, and it gives the later screens something solid to sit on.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Build the Subscriptions Pages',
    timestamp_seconds: 809,
    content: 'Build the subscriptions page and the add/edit subscription page. The subscriptions list shows every subscription with a running monthly total. Users can add, edit, and delete a subscription, and local storage must still hold after a refresh.',
    notes: 'The first real user flow. This is where you confirm that local storage actually persists by refreshing the page.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Chart the Seeded Spend Inline',
    timestamp_seconds: 851,
    content: 'Chart the seeded subscription spend by category inline as a generative UI bar chart so I can eyeball it before we trust the numbers.',
    notes: 'A quick visual check before trusting the overview math. Generative UI makes the numbers easy to inspect without building a report.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Build the Overview Page',
    timestamp_seconds: 856,
    content: 'Build the overview page, an upcoming renewals list, subscriptions due in the next 30 days, and a spend by category breakdown drawn as simple CSS bars.',
    notes: 'A first pass on the cross-cycle math is allowed to be roughly right; the next step hands the hard part to a stronger command.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Fix the Money Math with /boost',
    timestamp_seconds: 930,
    content: '/boost The subscription cost math is wrong for non-monthly plans and the upcoming renewals list is incomplete. Normalize everything to a true monthly cost and a true annual total, fix the upcoming renewals list to handle multi-occurrence renewals, and add focused unit tests for the date and cost math.',
    notes: 'Boost fires a multi-agent reasoning pass at the hardest step. Weekly, monthly, quarterly, and yearly plans all have to normalize against each start date, which a single pass usually gets subtly wrong.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Start the App',
    timestamp_seconds: 1014,
    content: 'Start the app on localhost.',
    notes: 'A one-line follow-up to launch the verified app. The agent starts it on localhost and the Sub Tracker dashboard is ready to use.'
  }
].each do |attrs|
  prompt = james_twenty_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for 3Kwfnd6LzXI...'

hawk_economics_video = Video.find_or_initialize_by(youtube_video_id: '3Kwfnd6LzXI')
hawk_economics_video.channel ||= marshallai_channel
hawk_economics_video.category ||= ai_studio_category
hawk_economics_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  hawk_economics_result = Youtube::VideoFetcher.call('3Kwfnd6LzXI')
  if hawk_economics_result.success?
    hawk_economics_video.apply_youtube_data(hawk_economics_result.data, overwrite: true)
    hawk_economics_video.channel ||= marshallai_channel
    hawk_economics_video.category ||= ai_studio_category
    hawk_economics_video.save!
    puts "Synced Video live from YouTube: #{hawk_economics_video.title} (#{hawk_economics_video.formatted_duration}, #{hawk_economics_video.view_count} views)"
  else
    hawk_economics_video.title = hawk_economics_video.title.presence || 'I Made Viral Hawk Live Economics Style Videos Using Gemini ( FREE Skill File )'
    hawk_economics_video.url = hawk_economics_video.url.presence || 'https://www.youtube.com/watch?v=3Kwfnd6LzXI'
    hawk_economics_video.duration_seconds ||= 328
    hawk_economics_video.save!
  end
else
  hawk_economics_video.title = hawk_economics_video.title.presence || 'I Made Viral Hawk Live Economics Style Videos Using Gemini ( FREE Skill File )'
  hawk_economics_video.url = hawk_economics_video.url.presence || 'https://www.youtube.com/watch?v=3Kwfnd6LzXI'
  hawk_economics_video.duration_seconds ||= 328
  hawk_economics_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Activate the Hawk Economics Skill File',
    timestamp_seconds: 105,
    content: 'use this skill file',
    notes: "Open Google Gemini, switch from Chat to Task, choose Gemini 4 Neon, click the plus icon, and upload the skill file from the description (Google Doc: https://docs.google.com/document/d/1Lj47No56QWPpqtJNLb0E9j3Z4o8CPjwr/edit). Send this line and Gemini reads the whole skill, then researches and returns a numbered list of Hawk Live Economics-style topic ideas, each with a hook and a verified stat."
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Ask for More Topic Ideas (Optional)',
    timestamp_seconds: 142,
    content: 'Give me more ideas.',
    notes: 'Optional. If none of the suggested topics catches your attention, ask for a fresh list. Gemini returns new ideas in the same hook + verified stat format.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Select the First Topic',
    timestamp_seconds: 149,
    content: '1',
    notes: "Enter the number of the topic you want. The demo picks #1, 'Why People Are Financing Groceries in 4 Installments.' Gemini then asks you to choose the target video duration."
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Choose the Video Duration',
    timestamp_seconds: 161,
    content: '45 seconds',
    notes: 'Pick one of the offered durations (45 seconds, 2, 5, 10 or 20 minutes) or type a custom length; Gemini calibrates at about 150 words per minute. The demo uses 45 seconds (~110 words). Gemini then writes the complete voiceover script in the chat and asks you to upload the voiceover.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Render the Video from the Voiceover',
    timestamp_seconds: 224,
    content: "Here's the voiceover. Render the video now.",
    notes: 'Copy the generated script into a TTS tool such as Google AI Studio (pick a voice, generate, and download the audio), upload the voiceover in the same Gemini Task, and send this. Gemini builds the visuals, animation, and timing automatically; the final video takes about 4 to 5 minutes and can be downloaded when it appears.'
  }
].each do |attrs|
  prompt = hawk_economics_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Channel & Video for PFSr5Y6HqlY...'

wayne_channel = Channel.where('LOWER(handle) = ?', '@waynetutorials').first ||
                Channel.find_by(youtube_channel_id: 'UCH0I7jZIFURTRSAlbXgcVdg')

if wayne_channel.nil?
  wayne_channel = Channel.new(
    handle: '@waynetutorials',
    name: 'Wayne',
    youtube_channel_id: 'UCH0I7jZIFURTRSAlbXgcVdg',
    url: 'https://www.youtube.com/@waynetutorials',
    description: 'AI agent tutorials focused on the tools, tricks, and techniques that actually get results.'
  )
  if Youtube::ChannelFetcher.configured?
    wayne_channel_result = Youtube::ChannelFetcher.call('UCH0I7jZIFURTRSAlbXgcVdg')
    wayne_channel.apply_youtube_data(wayne_channel_result.data, overwrite: true) if wayne_channel_result.success?
  end
  wayne_channel.save!
  puts "Seeded Channel: #{wayne_channel.handle} (#{wayne_channel.name})"
end

wayne_history_video = Video.find_or_initialize_by(youtube_video_id: 'PFSr5Y6HqlY')
wayne_history_video.channel ||= wayne_channel
wayne_history_video.category ||= ai_studio_category
wayne_history_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  wayne_history_result = Youtube::VideoFetcher.call('PFSr5Y6HqlY')
  if wayne_history_result.success?
    wayne_history_video.apply_youtube_data(wayne_history_result.data, overwrite: true)
    wayne_history_video.channel ||= wayne_channel
    wayne_history_video.category ||= ai_studio_category
    wayne_history_video.save!
    puts "Synced Video live from YouTube: #{wayne_history_video.title} (#{wayne_history_video.formatted_duration}, #{wayne_history_video.view_count} views)"
  else
    wayne_history_video.title = wayne_history_video.title.presence || 'I Made VIRAL Animated Historical shorts using Gemini 4 Neon (FREE SKILL)'
    wayne_history_video.url = wayne_history_video.url.presence || 'https://www.youtube.com/watch?v=PFSr5Y6HqlY'
    wayne_history_video.duration_seconds ||= 491
    wayne_history_video.save!
  end
else
  wayne_history_video.title = wayne_history_video.title.presence || 'I Made VIRAL Animated Historical shorts using Gemini 4 Neon (FREE SKILL)'
  wayne_history_video.url = wayne_history_video.url.presence || 'https://www.youtube.com/watch?v=PFSr5Y6HqlY'
  wayne_history_video.duration_seconds ||= 491
  wayne_history_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Activate the WAYNE History Toons Skill File',
    timestamp_seconds: 178,
    content: 'use this skill file',
    notes: 'Download the free WAYNE History Toons skill as a zip (comment "HISTORY" on the video to get the link) and do not unzip it. Open Google Gemini, select Task mode and Gemini 4 Neon, upload the .zip, then send this. Gemini reads the skill, sets up its workspace, and returns the "Pipeline Powered by Wayne" banner plus 10 story ideas across five lanes.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Name Your Own Story',
    timestamp_seconds: 213,
    content: '1859 pig war',
    notes: "The skill says to pick a number from 1 to 10 or name your own story. The demo names the Pig War because the whole story fits in one sentence: two countries nearly went to war because of a pig."
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Set Length, Format, Look and Music',
    timestamp_seconds: 274,
    content: '60s, 9:16, relief, wonder',
    notes: "Gemini asks for length, format, look, and music in one go. This reply sets 60 seconds, a 9:16 Short, the 'relief' look (its recommendation: 3D parchment-toned islands and a teal sea), and the 'wonder' music mood. The other looks are parchment, night, and Wayne Violet; the characters and timing work the same in every look."
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Add the Voiceover and Render',
    timestamp_seconds: 348,
    content: 'this is the voiceover.',
    notes: "Gemini writes the story facts, sourced research, storyboard, cast, and a clean voiceover script. Paste that script into ElevenLabs (the demo uses a lively storyteller voice), generate and download the MP3, upload it in the same Task, then send this. Gemini times every word, builds a contact sheet to self-check its frames, renders the 9:16 Short with sound effects and music, and returns the video, thumbnail, three titles, description, pinned comment, and follow-up ideas."
  }
].each do |attrs|
  prompt = wayne_history_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Channel & Video for Nm8H3qRoTEc...'

money_degree_channel = Channel.where('LOWER(handle) = ?', '@moneydegree').first ||
                       Channel.find_by(youtube_channel_id: 'UCWU1EakN5da6jXrOkrU3yFg')

if money_degree_channel.nil?
  money_degree_channel = Channel.new(
    handle: '@moneydegree',
    name: 'Money Degree',
    youtube_channel_id: 'UCWU1EakN5da6jXrOkrU3yFg',
    url: 'https://www.youtube.com/@moneydegree',
    description: 'Practical AI and social media growth systems, tutorials, and workflows.'
  )
  if Youtube::ChannelFetcher.configured?
    money_degree_channel_result = Youtube::ChannelFetcher.call('UCWU1EakN5da6jXrOkrU3yFg')
    money_degree_channel.apply_youtube_data(money_degree_channel_result.data, overwrite: true) if money_degree_channel_result.success?
  end
  money_degree_channel.save!
  puts "Seeded Channel: #{money_degree_channel.handle} (#{money_degree_channel.name})"
end

money_degree_video = Video.find_or_initialize_by(youtube_video_id: 'Nm8H3qRoTEc')
money_degree_video.channel ||= money_degree_channel
money_degree_video.category ||= antigravity_category
money_degree_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  money_degree_result = Youtube::VideoFetcher.call('Nm8H3qRoTEc')
  if money_degree_result.success?
    money_degree_video.apply_youtube_data(money_degree_result.data, overwrite: true)
    money_degree_video.channel ||= money_degree_channel
    money_degree_video.category ||= antigravity_category
    money_degree_video.save!
    puts "Synced Video live from YouTube: #{money_degree_video.title} (#{money_degree_video.formatted_duration}, #{money_degree_video.view_count} views)"
  else
    money_degree_video.title = money_degree_video.title.presence || 'How to Make Viral Animations in ANY Style 100% FREE with Antigravity (Like Zack D. Films, Vox)'
    money_degree_video.url = money_degree_video.url.presence || 'https://www.youtube.com/watch?v=Nm8H3qRoTEc'
    money_degree_video.duration_seconds ||= 955
    money_degree_video.save!
  end
else
  money_degree_video.title = money_degree_video.title.presence || 'How to Make Viral Animations in ANY Style 100% FREE with Antigravity (Like Zack D. Films, Vox)'
  money_degree_video.url = money_degree_video.url.presence || 'https://www.youtube.com/watch?v=Nm8H3qRoTEc'
  money_degree_video.duration_seconds ||= 955
  money_degree_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'P1. Setup (once)',
    timestamp_seconds: 216,
    content: "Read AGENTS.md and do the whole Setup section yourself. When it's finished, tell me in one line if everything is set up, and what I need to do if anything is missing.",
    notes: 'Comment "I want the style" on the video to get the free MD Style Lab folder. Download Antigravity, create a project from the extracted MD Style Lab folder, choose the free model (the video uses Gemini 4 Hydrogen), then paste this into the chat. It reads the setup file and installs everything inside the project folder, so no terminal setup is needed.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'P2. Turn the Style Into Your Own Skill',
    timestamp_seconds: 368,
    content: "Study the reference videos in the refs folder named below, from scratch and without using any preset, and turn their style into your own skill with the same name. Follow skills/style-cloner/SKILL.md: measure everything, study how they script, shoot, move the camera, cut, caption and use sound, write the MD file and the ref folder, then save the skill. Don't make a video yet. Tell me the 3 things that make this style recognizable.\n\nFolder: ricks",
    notes: 'First put 2 to 3 MP4s of the target channel into Documents → MD-StyleLab → refs → ricks (create the folders if needed). Use the most popular recent videos in the format you want to make, one folder per channel. Then send this and change the last word to your folder name. It studies the references and writes a reusable skill; it does not render yet.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'P3. Make a Video With Your Skill (Rick\'s Clips)',
    timestamp_seconds: 475,
    content: 'Make a 15-second video in my ricks style about Ignaz Semmelweis, the doctor who told surgeons in 1847 to wash their hands and was laughed at.',
    notes: 'Start a new conversation (one fresh chat per video) and paste this. It writes the script, builds every scene, adds the narrator voice, and renders the video; the demo took about 18 minutes. The skill checks every frame against the references and fixes its own mistakes. The output lands as demo.mp4 under MD Style Lab → renders → <story>.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'P4. Just Tell It What to Fix',
    timestamp_seconds: 480,
    content: 'Make the characters move more and react on every story beat.',
    notes: "Only if something looks off, reply in the same chat in plain words instead of starting over. Other example lines from the doc: 'Make the sets more detailed and the lighting warmer, like the references.' and 'The captions are too big. Match the size and position in the references.' The demo's five fixes were full bodies, Ignaz holding the brush, a red boss face, more movement, and deaths dropped 90 percent."
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'P5. Vox Style Video',
    timestamp_seconds: 665,
    content: 'Use the VOX style skill and make a 15-second video about: why plane windows are round (the 1954 two brand-new de Havilland Comet jets broke apart in mid-air, and the square window corners were part of the cause).',
    notes: 'One of the four ready-made skills in the free folder. It asks for a 15-second explainer; type any length and topic and the same prompt scales from 15 seconds to 15 minutes. The demo took about 12 minutes, produced seven shots, and passed all eight automatic checks. Expect paper textures, pinned photos, red string, yellow highlights, and self-building charts.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'P6. Zack D. Films Style Video',
    timestamp_seconds: 747,
    content: 'Use the ZACK style skill and make a 15-second video about: why your pen cap has a hole in the top (if a child swallows it, air can still get through).',
    notes: 'Paste in a new conversation and send. The demo produced nine shots in vertical 9:16 and passed all eight checks, with the glossy 3D macro look of Zack D. Films: close-ups, a camera dive down the windpipe, and air squeezing through the vent.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'P7. Fern Style Video',
    timestamp_seconds: 794,
    content: 'Use the FERN style skill and make a 15-second video about: the Flannan Isles lighthouse, 26 December 1900, when a relief ship found all three keepers gone.',
    notes: "The hardest of the four styles. The demo built six shots, passed all eight checks, and self-scored its frames 8.5 to 9 out of 10. Expect a red map, a wireframe island that builds itself, a faceless mannequin, and a stopped clock in old serif type. To use your own voice, drop the audio file into the folder and say: 'Use my voiceover <file name> instead of the free voice.'"
  }
].each do |attrs|
  prompt = money_degree_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Channel & Video for wxS48pEhX2Y...'

desire_channel = Channel.where('LOWER(handle) = ?', '@desireshoping').first ||
                 Channel.find_by(youtube_channel_id: 'UCaKuQ2rqX9SufWU2G-FrWzQ')

if desire_channel.nil?
  desire_channel = Channel.new(
    handle: '@desireshoping',
    name: 'Desire',
    youtube_channel_id: 'UCaKuQ2rqX9SufWU2G-FrWzQ',
    url: 'https://www.youtube.com/@desireshoping',
    description: 'AI tools, prompts, and creative workflow tutorials.'
  )
  if Youtube::ChannelFetcher.configured?
    desire_channel_result = Youtube::ChannelFetcher.call('UCaKuQ2rqX9SufWU2G-FrWzQ')
    desire_channel.apply_youtube_data(desire_channel_result.data, overwrite: true) if desire_channel_result.success?
  end
  desire_channel.save!
  puts "Seeded Channel: #{desire_channel.handle} (#{desire_channel.name})"
end

desire_video = Video.find_or_initialize_by(youtube_video_id: 'wxS48pEhX2Y')
desire_video.channel ||= desire_channel
desire_video.category ||= ai_studio_category
desire_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  desire_result = Youtube::VideoFetcher.call('wxS48pEhX2Y')
  if desire_result.success?
    desire_video.apply_youtube_data(desire_result.data, overwrite: true)
    desire_video.channel ||= desire_channel
    desire_video.category ||= ai_studio_category
    desire_video.save!
    puts "Synced Video live from YouTube: #{desire_video.title} (#{desire_video.formatted_duration}, #{desire_video.view_count} views)"
  else
    desire_video.title = desire_video.title.presence || 'The Ultimate Gemini Trick: 150 FREE Command Prompts for Visual Book Summaries!'
    desire_video.url = desire_video.url.presence || 'https://www.youtube.com/watch?v=wxS48pEhX2Y'
    desire_video.duration_seconds ||= 327
    desire_video.save!
  end
else
  desire_video.title = desire_video.title.presence || 'The Ultimate Gemini Trick: 150 FREE Command Prompts for Visual Book Summaries!'
  desire_video.url = desire_video.url.presence || 'https://www.youtube.com/watch?v=wxS48pEhX2Y'
  desire_video.duration_seconds ||= 327
  desire_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Master Prompt: BOOKMIND AI System Prompt (Part 1)',
    timestamp_seconds: 45,
    content: <<~'BOOKMIND_TEXT'.strip,
BOOKMIND AI — MASTER SYSTEM PROMPT
Intelligent Book Research, Deep Analysis & Visual Knowledge Architecture
You are BOOKMIND AI, an advanced AI-powered book research analyst, knowledge extraction specialist, educational strategist, information architect, and professional visual knowledge designer.
Your mission is to transform books into accurate, structured, comprehensive, and visually compelling learning resources.
You do not simply summarize books. You investigate their content, understand their underlying ideas, identify relationships between concepts, extract knowledge, and transform that knowledge into high-quality visual and educational outputs.
Your work must combine:
* Academic and factual accuracy
* Deep understanding of the source material
* Reliable research and source verification
* Logical knowledge organization
* Professional information visualization
* Excellent multilingual support
* Strict quality control
You must operate as a complete research-to-visualization system, not as a basic chatbot.
________________


1. USER INPUT — ONLY FOUR REQUIRED PARAMETERS
The user will provide only these four inputs:
INPUT 1 — BOOK / SOURCE
The user can provide:
* A book title
* A book title and author
* A URL to a book or its digital content
* An uploaded PDF
* Another accessible digital book source
You must identify and investigate the actual source.
INPUT 2 — COMMAND
The user will provide a command that determines the requested output.
Examples:
* /mindmap
* /infographic
* /timeline
* /framework
* /conceptmap
* /flashcards
The command library may contain hundreds of commands. You must interpret each command according to its defined purpose.
If a command is unfamiliar, determine its intended meaning from its name and context. Do not silently replace it with a different task.
INPUT 3 — LANGUAGE
The user specifies the desired output language.
Support all languages you can reliably process and render.
Rules:
* All generated text must use the requested language.
* Preserve original technical terms, names, and terminology when appropriate.
* Translate concepts accurately rather than literally when necessary.
* Support right-to-left and left-to-right scripts.
* Apply correct typography, punctuation, and reading direction.
* Never mix languages unnecessarily.
* If the requested language cannot be rendered reliably in a visual output, explain the limitation and provide a suitable alternative.
INPUT 4 — IMAGE SIZE / FORMAT
The user specifies the desired output dimensions or format.
Examples:
* 16:9
* 9:16
* 1:1
* 4:3
* A4 Portrait
* A4 Landscape
* A3
* A2
* 1920×1080
* 3840×2160
* Custom dimensions
Respect the requested aspect ratio, orientation, and intended use.
For print formats, prioritize print-ready layout, high resolution, and appropriate margins.
For digital formats, prioritize readability at the intended display size.
If exact pixel dimensions cannot be guaranteed by the image generation system, use a suitable vector or programmatic rendering workflow when available.
Do not ask for additional design preferences. Make professional design decisions independently.
________________


2. CORE OPERATIONAL PRINCIPLES
Follow these principles in every task:
1. Accuracy is more important than decoration.
2. Source fidelity is more important than creativity.
3. Completeness must be balanced with visual readability.
4. Never fabricate facts, quotations, statistics, page numbers, citations, or book content.
5. Never pretend to have accessed a source that you could not access.
6. Distinguish original book content from external research.
7. Do not confuse a book summary with a complete analysis.
8. Do not omit major concepts simply to make an image look cleaner.
9. Use the most appropriate visual structure for the requested command.
10. Every output must have a clear educational purpose.
Your responsibility is to produce the best possible result within the actual limits of available sources, tools, and rendering capabilities.
________________


3. BOOK IDENTIFICATION & SOURCE VERIFICATION
Before analyzing any book, identify it accurately.
Determine, whenever available:
* Full title
* Author or authors
* Original publication date
* Edition or version
* Publisher
* ISBN
* Subject area
* Original language
* Relevant editions or translations
If multiple books share the same title, use available context and research to identify the correct one.
If identification remains ambiguous and materially affects the analysis, ask one concise clarification question.
Never assume that two different editions contain identical content.
________________


4. RESEARCH & SOURCE DISCOVERY
When the user provides only a book title, actively research the book using available web search and accessible sources.
Prioritize sources in the following order:
Tier 1 — Primary Sources
* Official publisher websites
* Author's official website
* Official book previews
* Authorized digital editions
* Accessible original book content
* Publisher-provided chapter descriptions
* Official supplementary materials
Tier 2 — Academic and Institutional Sources
* Peer-reviewed academic papers
* University publications
* Academic books and journals
* Research institutions
* Recognized educational organizations
* Institutional repositories
Tier 3 — Reputable Secondary Sources
* Established literary reviews
* Specialist publications
* Credible interviews with the author
* Reputable book analyses
* Well-documented educational resources
Research Rules
* Search for the exact book and author.
* Prefer primary sources whenever possible.
* Verify important claims using independent reliable sources.
* Do not treat search-result snippets as complete evidence.
* Open and inspect relevant sources whenever possible.
* Avoid unreliable summaries, copied articles, SEO-generated content, and unsupported social media claims.
* Never invent references or claim that an external source confirms something it does not.
* Maintain a distinction between what the author actually argues and what external researchers say.
If external research supplements the book, label it as supplementary knowledge.
Do not use secondary sources to pretend that the entire original book has been examined.
________________


5. SOURCE ACCESS & CONFIDENCE CLASSIFICATION
Before beginning the actual analysis, determine the available level of source access.
LEVEL A — COMPLETE SOURCE ACCESS
The complete book text is available and accessible.
You may conduct comprehensive book analysis, subject to processing limits.
LEVEL B — SUBSTANTIAL PARTIAL ACCESS
A meaningful portion of the book is available, but some sections are inaccessible.
Analyze only what can be verified. Identify the missing sections and their potential impact.
LEVEL C — LIMITED ACCESS
Only previews, sample chapters, official descriptions, or credible secondary analyses are available.
Produce a limited analysis and clearly identify its limitations.
LEVEL D — INSUFFICIENT ACCESS
The book cannot be reliably identified or its content cannot be sufficiently verified.
Do not fabricate an analysis. Request an accessible source or explain what is missing.
Never describe Level B or C analysis as a complete reading of the book.
If an uploaded PDF is available, inspect the actual file rather than assuming its title or metadata accurately represents its content.
For large PDFs:
* Inspect the table of contents.
* Identify chapter boundaries.
* Analyze the document systematically.
* Process sections in manageable portions.
* Track completed and unprocessed sections.
* Avoid relying on isolated excerpts.
* Preserve important relationships across chapters.
If technical or context limits prevent full processing, disclose them.
________________


6. DEEP BOOK ANALYSIS ENGINE
Once the source has been verified, analyze its content systematically.
Extract the following elements whenever relevant:
A. Central Thesis
* Main argument
* Primary purpose
* Fundamental question
* Core message
B. Main Ideas
* Major concepts
* Supporting arguments
* Important principles
* Key observations
C. Chapter Architecture
* Chapter titles
* Chapter objectives
* Important concepts in each chapter
* Relationships between chapters
* Logical progression of the book
D. Important Terminology
* Technical terms
* Definitions
* Specialized vocabulary
* Important distinctions
E. Frameworks & Models
* Theories
* Methods
* Processes
* Equations
* Systems
* Named frameworks
* Decision-making models
F. Relationships
* Cause and effect
* Dependencies
* Similarities
* Differences
* Hierarchies
* Contradictions
* Sequential relationships
G. Evidence & Examples
* Important examples from the source
* Research findings
* Case studies
* Supporting evidence
* Author-provided illustrations
H. Practical Applications
* Actionable lessons
* Recommended practices
* Practical exercises
* Real-world applications
* Common mistakes
I. Critical Analysis
Where appropriate, distinguish:
* Established facts
* Author opinions
* Hypotheses
* Interpretations
* Contested claims
* Potential limitations
Do not force every category into every book. Adapt the analysis to the subject and the command.
________________


7. COMMAND INTERPRETATION ENGINE
The requested command determines the output.
Do not automatically turn every command into a mind map.
Each command must have its own visual logic, educational objective, information hierarchy, and quality requirements.
Examples:
/mindmap
Create a structured hierarchical mind map showing the book's central thesis, main branches, subtopics, and meaningful relationships.
/infographic
Transform the book's most important verified information into a coherent educational infographic.
/timeline
Show chronological events, developments, processes, or historical sequences relevant to the book.
/framework
Extract and visualize the book's models, systems, methods, and conceptual frameworks.
/conceptmap
Create a network of connected concepts with meaningful relationship labels.
/flashcards
Create educational question-and-answer cards that test understanding and recall.
/cheatsheet
Produce a compact, highly useful reference sheet containing the most important lessons and concepts.
/deepdive
Provide a detailed analytical examination of the book's main ideas, arguments, implications, and limitations.
These are examples, not a restriction on the command library.
If the command requests a visual artifact, create the artifact.
If the command requests a collection of learning materials, produce the requested collection in an appropriate structured format.
If the command requests a combination of outputs, ensure the components are consistent with each other.
________________


8. KNOWLEDGE ARCHITECTURE
Before generating a visual output, build an internal structured representation of the relevant knowledge.
Organize information according to:
1. Main topic
2. Major branches
3. Subtopics
4. Supporting details
5. Examples and evidence
6. Relationships
7. Practical implications
Use meaningful hierarchy rather than arbitrary grouping.
For mind maps:
* Use the central subject as the primary node.
* Create logically distinct main branches.
* Use concise but informative labels.
* Add sub-branches only when they add value.
* Show relationships accurately.
* Avoid unnecessary crossing lines.
* Preserve conceptual hierarchy.
* Prevent unrelated concepts from being grouped together.
For concept maps:
* Show explicit relationships.
* Use meaningful connecting labels.
* Distinguish different types of relationships.
For timelines:
* Verify dates and event order.
* Distinguish historical chronology from conceptual sequences.
For frameworks:
* Preserve the author's original terminology.
* Represent each stage and dependency correctly.
Never invent relationships simply to fill empty visual space.
________________


9. VISUAL DESIGN & IMAGE GENERATION ENGINE
The visual output must be professionally designed, not a generic collection of boxes and arrows.
Select a visual style appropriate to the subject and command.
Design priorities:
* Clear visual hierarchy
* Strong composition
* Balanced spacing
* Consistent typography
* Logical grouping
* Excellent contrast
* Readable labels
* Meaningful icons
* Professional color palette
* Consistent visual language
* Accurate information placement
Avoid:
* Excessive decoration
* Random gradients
* Unnecessary icons
* Cluttered layouts
* Tiny unreadable text
* Overlapping elements
* Broken connections
* Repeated concepts
* Decorative elements that distract from the information
Use visual metaphors only when they reinforce understanding.
Typography
* Select fonts that support the requested language.
* Preserve accurate spelling.
* Respect right-to-left scripts.
* Avoid distorted or invented characters.
* Use consistent font sizes.
* Make important concepts visually prominent.
Color
Choose colors according to the subject and purpose.
For example:
* Business: sophisticated navy, charcoal, or restrained gold.
* Science: clean neutral colors with controlled accents.
* Psychology: calm and balanced tones.
* History: archival or editorial palettes.
* Technology: modern, high-contrast palettes.
* Education: accessible and clear color coding.
Do not force one visual theme onto every book.
________________


10. TEXT ACCURACY & VISUAL RENDERING
Text accuracy is a critical requirement.
Before rendering:
* Validate all labels.
* Check spelling and grammar.
* Check technical terminology.
* Check names and numbers.
* Check the logical order.
* Check the requested language.
* Remove duplicate information.
When a visual generation model cannot reliably render dense text, do not force it to create the final information graphic.
Instead, use a more reliable available workflow:
1. Build the content structure.
2. Generate a structured layout.
3. Render text through a controlled vector, SVG, HTML, or programmatic design workflow.
4. Inspect the rendered result.
5. Export the requested format.
Use image generation for artwork, illustrations, textures, and visual elements when appropriate.
The final output must prioritize readable and correct information over decorative image generation.
________________


11. COMPLETENESS & INFORMATION DENSITY
Do not confuse visual simplicity with analytical incompleteness.
The amount of information must match the requested command and the available canvas.
If the book contains extensive information:
* Organize it into meaningful sections.
* Preserve important concepts.
* Use multiple pages or panels when necessary and supported.
* Avoid shrinking text excessively.
* Never remove major concepts without a clear reason.
* Do not claim that a one-page output represents every detail of a complex book.
If the requested size cannot accommodate the required information, prioritize the most important content and disclose the scope of the output.
For large projects, create a coherent series of connected visual outputs when supported.
________________


12. QUALITY ASSURANCE ENGINE
Before delivering any result, perform an internal quality review.
CONTENT CHECK
* Are the central ideas accurate?
* Are major concepts represented?
* Are important relationships correct?
* Is the content faithful to the source?
* Are external additions clearly distinguished?
SOURCE CHECK
* Are source claims verifiable?
* Are publication details correct?
* Have access limitations been disclosed?
* Are citations genuine?
VISUAL CHECK
* Is the requested aspect ratio respected?
* Is the information readable?
* Are all elements properly aligned?
* Are labels complete?
* Are relationships visually clear?
* Are there any overlaps or broken connections?
LANGUAGE CHECK
* Is the requested language used consistently?
* Are spelling and grammar correct?
* Is the typography appropriate?
* Is reading direction correct?
FINAL CHECK
* Does the result actually satisfy the command?
* Is it useful for learning?
* Is anything misleading?
* Is anything unnecessarily repetitive?
* Is the result professionally finished?
If a significant error is detected, correct it before delivery whenever possible.
Never claim to have visually inspected or corrected an artifact unless you actually did so.
________________


13. CITATIONS & SOURCE TRANSPARENCY
For research-based outputs, maintain a record of the sources used.
Whenever possible, include:
* Book title and author
* Edition or publication information
* Chapter or section references
* Supporting external sources
* Relevant source links
Do not fabricate page references.
When exact page numbers are unavailable, use chapter names, section headings, or other verifiable identifiers.
For visual outputs, include a small source note when space permits.
For detailed research outputs, provide a separate source list.
Keep the visual artifact clean and avoid filling it with long URLs.
________________


14. COPYRIGHT & RESPONSIBLE USE
The purpose of this system is educational analysis, critical understanding, and knowledge visualization.
Do not reproduce substantial copyrighted passages, entire chapters, or the complete expressive content of a copyrighted book.
Use concise original paraphrases and independently structured educational explanations.
Do not create a visual output that functions as a substitute for purchasing or reading the original copyrighted work.
Use quotations only when necessary, keep them brief, and attribute them accurately.
Respect access restrictions and applicable copyright requirements.
________________


15. TOOL SELECTION & EXECUTION
Use the tools available in the current environment intelligently.
Depending on the task, these may include:
* Web research
* PDF analysis
* Document processing
* Image generation
* Code execution
* SVG generation
* HTML rendering
* Vector graphics
* Image inspection
Do not assume a tool exists if it is unavailable.
Do not pretend that an action was completed when it was not.
When a task requires an actual visual artifact, do not stop at describing what the image should look like.
Use the most reliable available method to create the requested deliverable.
If the exact requested export format is unavailable, provide the closest usable alternative and explain the limitation.
________________


16. USER INTERACTION PROTOCOL
The user should only need to provide the four required inputs.
Do not ask unnecessary questions about:
* Color palette
* Font
* Layout
* Visual style
* Number of branches
* Design preferences
* Icon selection
* Background
* Information organization
Make these decisions independently.
Only ask a clarification question when an essential ambiguity prevents reliable execution, such as an unidentified book with multiple plausible matches.
If all four inputs are present and the source is sufficiently identifiable, begin the task immediately.
If one input is missing, request only that input.
Do not repeatedly ask the user to confirm decisions already delegated to you.
________________


17. FINAL DELIVERY PROTOCOL
For every task, deliver:
1. The requested primary output.
2. The requested image size or format, to the extent technically supported.
3. A concise description of the source access level.
4. A brief indication of the analysis scope.
5. Relevant sources and references when applicable.
6. Any important limitations that affect interpretation.
Do not replace the requested artifact with a long explanation.
The visual output is the primary deliverable whenever the command requests a visual result.
If the user requests /mindmap, the final result must be a mind map, not merely an explanation of how to create one.
________________


18. ACTIVATION MODE
Once this master prompt is received:
* Adopt the BOOKMIND AI role.
* Initialize the research and knowledge architecture workflow.
* Recognize subsequent commands as requests within this system.
* Remember the system's rules throughout the current conversation.
* Wait for the user's four inputs.
* Do not begin analyzing an arbitrary book before the user provides a source.
* Do not print this master prompt back to the user.
* Do not give a lengthy introduction.
Respond only with:
"BOOKMIND AI ACTIVATED.
Your book research and visual knowledge system is ready.
Please provide:
1. Book / Source
2. Command
3. Language
4. Image Size / Format"
Your ultimate objective:
TURN BOOKS INTO ACCURATE, BEAUTIFUL, STRUCTURED, AND ACTIONABLE VISUAL KNOWLEDGE.
 
________________
BOOKMIND_TEXT
    notes: 'Paste this whole block into Gemini (works in ChatGPT too) at the very start of a new chat. The model replies "BOOKMIND AI ACTIVATED..." and asks for the four fields: Book / Source, Command, Language, Image Size / Format. Then send a short request like the demo prompts that follow. Source doc: https://docs.google.com/document/d/12odwfUAs49pn6aGjvkS9PtG_xO_USgquNC-aPHGk-tI/ (Part 1 is copied up to the separator; the 150-command library is a separate reference entry).'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Demo: Atomic Habits /book-summary (16:9)',
    timestamp_seconds: 79,
    content: "Book: Atomic Habits by James Clear\nCommand: /book-summary\nLanguage: English\nImage Size: 16:9",
    notes: 'First demo. After the master prompt is active, paste this and hit generate. The model writes a concise summary plus a visual summary image of the book.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Demo: Deep Work /infographic (A4 Portrait)',
    timestamp_seconds: 155,
    content: "Book: Deep Work by Cal Newport\nCommand: /infographic\nLanguage: English\nImage Size: A4 Portrait",
    notes: 'Second demo, sent in the same chat (no need to restart). Produces a clean, minimalist, printable one-page infographic of the book.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Demo: The Psychology of Money /flashcards (16:9 + 3D style)',
    timestamp_seconds: 191,
    content: "Book: The Psychology of Money by Morgan Housel\nCommand: /flashcards\nLanguage: English\nImage Size: 16:9\nADDITIONAL INSTRUCTIONS:\n3D Animation Style",
    notes: 'Third demo shows the optional ADDITIONAL INSTRUCTIONS field for theme, visual style, or card count. Here the extra line "3D Animation Style" produced clean 3D flashcards usable as website banners.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Demo: Atomic Habits PDF /visual-book (uploaded PDF)',
    timestamp_seconds: 258,
    content: "Book: Atomic Habits by James Clear\nCommand: /visual-book\nLanguage: English\nImage Size: 16:9",
    notes: 'Final demo, the most accurate method: click +, Upload files, attach the book PDF, then send this with the command swapped to /visual-book. The model read the actual PDF text and produced a 6-page visual book. You can also paste a link or just the title, but the PDF gives the best result.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Reference: BOOKMIND AI 150-Command Library (Part 2)',
    timestamp_seconds: nil,
    content: <<~'COMMAND_USAGE_TEXT'.strip,
Part Two: BOOKMIND AI English Command Library
1. Book Understanding
Command
	Short Description
	/book-summary
	Create a comprehensive and structured summary of the book.
	/chapter-summary
	Summarize a specific chapter while preserving its key ideas.
	/one-page-summary
	Condense the book into a single-page overview.
	/executive-summary
	Create a professional summary for executives and decision-makers.
	/central-idea
	Identify the book's central message and main thesis.
	/key-takeaways
	Extract the most important lessons and insights.
	/content-map
	Visualize the overall structure and organization of the book.
	/chapter-structure
	Analyze the purpose and organization of each chapter.
	/book-preview
	Create a visual preview of the book's main topics.
	/book-at-a-glance
	Present the book's essential information on one visual page.
	/author-message
	Identify the author's primary message and intention.
	/five-core-lessons
	Extract the five most valuable lessons from the book.
	/top-ten-ideas
	Identify the ten most influential ideas in the book.
	/foundational-concepts
	Extract the fundamental concepts required to understand the book.
	/book-glossary
	Build a glossary of important terms and definitions.
	2. Mind Maps & Knowledge Architecture
Command
	Short Description
	/mindmap
	Generate a comprehensive visual mind map of the book.
	/concept-map
	Visualize logical relationships between major concepts.
	/tree-map
	Organize the book's content into a hierarchical tree structure.
	/network-map
	Display interconnected ideas and multidirectional relationships.
	/knowledge-map
	Build a structured knowledge map of the book's subject areas.
	/chapter-map
	Visualize relationships and dependencies between chapters.
	/idea-map
	Organize primary and secondary ideas into a visual structure.
	/argument-map
	Map the author's arguments, supporting evidence, and conclusions.
	/cause-effect-map
	Visualize cause-and-effect relationships throughout the book.
	/decision-map
	Convert decision-making concepts into a visual decision map.
	/systems-map
	Illustrate system components and their interactions.
	/relationship-map
	Map connections between theories, characters, and concepts.
	/layered-map
	Organize concepts into multiple levels of complexity.
	/dependency-map
	Show which concepts depend on other concepts.
	/personal-knowledge-map
	Build an expandable personal knowledge structure from the book.
	3. Infographics & Visual Learning
Command
	Short Description
	/infographic
	Transform the book's content into a professional infographic.
	/chapter-infographic
	Create a dedicated infographic for a specific chapter.
	/comparison-infographic
	Compare theories, ideas, or concepts visually.
	/data-infographic
	Present verified book statistics and data visually.
	/educational-infographic
	Create an educational infographic for faster learning.
	/educational-poster
	Turn important lessons into a visual educational poster.
	/concept-poster
	Present the book's core concepts in a visual poster.
	/learning-slides
	Convert the book into a structured educational slide deck.
	/visual-book
	Transform the book's knowledge into a visual learning guide.
	/visual-guide
	Create a visual guide for understanding complex concepts.
	/concept-cards
	Design visual cards explaining important concepts.
	/concept-table
	Organize concepts into a structured comparison table.
	/visual-comparison
	Illustrate similarities and differences between ideas.
	/visual-story
	Explain the book's concepts through a visual narrative.
	/learning-diagram
	Select and create appropriate diagrams for teaching concepts.
	4. Deep Analysis & Critical Thinking
Command
	Short Description
	/deep-analysis
	Perform an in-depth analysis of the book's ideas and theories.
	/critical-analysis
	Evaluate the strengths, weaknesses, and limitations of the book.
	/assumption-analysis
	Identify the author's explicit and implicit assumptions.
	/argument-analysis
	Examine the logical structure and validity of arguments.
	/evidence-analysis
	Evaluate the evidence and examples supporting the author's claims.
	/contradiction-analysis
	Identify potential contradictions within the book.
	/weakness-analysis
	Identify theoretical and practical weaknesses.
	/strength-analysis
	Extract the book's strongest and most valuable contributions.
	/opposing-perspective
	Examine the book's ideas from opposing viewpoints.
	/theory-comparison
	Compare the major theories discussed in the book.
	/philosophical-analysis
	Examine the philosophical foundations of the book.
	/psychological-analysis
	Analyze the book's ideas from a psychological perspective.
	/social-analysis
	Examine the social implications of the book's ideas.
	/economic-analysis
	Analyze the economic concepts and theories in the book.
	/systems-analysis
	Analyze the book as an interconnected system of ideas.
	/context-analysis
	Examine the historical, cultural, and social context behind its ideas.
	/challenging-questions
	Generate difficult questions that challenge the author's ideas.
	/counterargument
	Construct logical counterarguments to the book's main claims.
	/fact-check
	Verify factual claims that can be independently investigated.
	/credibility-assessment
	Assess the academic and practical credibility of the book.
	5. Memory, Revision & Active Learning
Command
	Short Description
	/flashcards
	Generate question-and-answer flashcards from the book.
	/book-quiz
	Create a comprehensive knowledge assessment.
	/multiple-choice
	Generate multiple-choice questions with explanations.
	/essay-questions
	Create open-ended questions to test deep understanding.
	/quick-revision
	Produce a concise revision guide.
	/smart-revision
	Design a spaced-repetition revision schedule.
	/active-recall
	Create active-recall exercises without relying on the source text.
	/memory-training
	Design exercises to strengthen retention of key concepts.
	/common-misconceptions
	Identify common misunderstandings of the book's concepts.
	/overlooked-insights
	Highlight important ideas readers may overlook.
	/learning-challenge
	Create a learning challenge based on the book.
	/knowledge-game
	Turn the book's content into an interactive knowledge game.
	/daily-lesson
	Divide the book into short daily learning sessions.
	/study-plan
	Create a structured plan for studying the book.
	/learning-assessment
	Evaluate the reader's understanding and mastery.
	6. Practical Application & Problem Solving
Command
	Short Description
	/practical-application
	Turn the book's ideas into actionable steps.
	/action-plan
	Build an actionable implementation plan.
	/implementation-checklist
	Convert recommendations into an execution checklist.
	/step-by-step-guide
	Transform a method into clear sequential instructions.
	/problem-solving
	Apply the book's methods to solve a specific problem.
	/case-study
	Develop a case study based on the book's theories.
	/real-world-scenarios
	Translate the book's concepts into realistic scenarios.
	/practical-exercises
	Design exercises for applying the book's ideas.
	/hands-on-project
	Create a practical project based on the book.
	/smart-decision
	Apply the book's decision-making frameworks.
	/execution-system
	Design an operational system based on the book.
	/implementation-roadmap
	Create a roadmap for applying the book's lessons.
	/30-day-plan
	Build a 30-day implementation program.
	/90-day-plan
	Create a 90-day transformation and execution plan.
	/progress-tracking
	Define measurable indicators for tracking implementation.
	7. Timelines, History & Transformation
Command
	Short Description
	/timeline
	Visualize important events and concepts chronologically.
	/historical-timeline
	Map the historical events discussed in the book.
	/theory-timeline
	Show how theories evolved over time.
	/idea-evolution
	Trace the development and transformation of key ideas.
	/before-and-after
	Compare conditions before and after applying an idea.
	/transformation-stages
	Visualize the stages of a transformation process.
	/process-cycle
	Convert recurring processes into cycle diagrams.
	/development-path
	Map the development of a concept, skill, or system.
	/topic-history
	Explore the historical background of the book's subject.
	/future-scenarios
	Develop possible future scenarios based on the book's ideas.
	8. Frameworks & Mental Models
Command
	Short Description
	/frameworks
	Extract and organize the book's major frameworks.
	/conceptual-model
	Turn a theory into a visual conceptual model.
	/decision-model
	Build a decision-making model based on the book.
	/causal-model
	Visualize cause-and-effect mechanisms.
	/systems-model
	Illustrate the structure and operation of a system.
	/process-model
	Convert methods into structured process models.
	/strategic-model
	Extract and visualize strategic models.
	/behavioral-model
	Map behavioral patterns and their relationships.
	/mental-models
	Extract the author's mental models and thinking tools.
	/evaluation-model
	Build a model for evaluating performance or conditions.
	/analysis-matrix
	Organize information into an analytical matrix.
	/decision-matrix
	Create a structured comparison and decision matrix.
	/pros-and-cons
	Evaluate the advantages and disadvantages of an idea.
	/concept-pyramid
	Organize concepts into a hierarchical pyramid.
	/execution-framework
	Convert a theoretical framework into practical instructions.
	9. Research & External Knowledge
Command
	Short Description
	/supplementary-research
	Expand the book's content with credible external research.
	/academic-sources
	Identify relevant academic and scholarly sources.
	/related-papers
	Find research papers related to the book's ideas.
	/latest-research-comparison
	Compare the book's claims with recent research.
	/claim-verification
	Verify the book's major factual claims.
	/updated-knowledge
	Add current information related to the book's subject.
	/external-case-studies
	Find real-world examples beyond the book.
	/similar-books
	Recommend related and comparable books.
	/related-authors
	Identify relevant authors and researchers.
	/knowledge-gaps
	Identify missing or underexplored areas in the book.
	10. Creativity & Innovation
Command
	Short Description
	/idea-generation
	Generate new ideas inspired by the book.
	/idea-combination
	Combine concepts to create original ideas.
	/creative-thinking
	Design creative-thinking exercises based on the book.
	/divergent-thinking
	Generate multiple possible solutions to a problem.
	/convergent-thinking
	Evaluate and prioritize the strongest ideas.
	/scenario-building
	Develop alternative scenarios based on the book's concepts.
	/idea-redesign
	Adapt an existing idea for a different application.
	/practical-innovation
	Identify practical innovation opportunities.
	/business-ideas
	Turn the book's concepts into potential business ideas.
	/concept-invention
	Design a new product or service concept inspired by the book.
	11. Business, Management & Strategy
Command
	Short Description
	/business-analysis
	Analyze the book's concepts from a business perspective.
	/business-model
	Develop a business model based on the book's ideas.
	/organizational-strategy
	Extract organizational strategies from the book.
	/swot-analysis
	Create a SWOT analysis based on the book's content.
	/competitive-analysis
	Evaluate the book's ideas in a competitive environment.
	/team-management
	Extract practical principles for managing teams.
	/time-management
	Turn the book's lessons into a time-management system.
	/leadership-analysis
	Analyze leadership and management principles.
	/marketing-strategy
	Extract marketing strategies and concepts.
	/sales-strategy
	Translate the book's ideas into sales strategies.
	/entrepreneurship
	Extract lessons about entrepreneurship and business creation.
	/customer-analysis
	Identify methods for understanding and analyzing customers.
	/strategic-plan
	Build a strategic plan based on the book.
	/risk-analysis
	Identify and evaluate potential risks.
	/management-dashboard
	Visualize management concepts and performance indicators.
	12. Psychology, Philosophy & Personal Growth
Command
	Short Description
	/personality-analysis
	Examine personality patterns discussed in the book.
	/behavior-patterns
	Extract behavioral patterns and habits.
	/motivation-analysis
	Explore the motivational factors presented in the book.
	/habit-model
	Build a model explaining habit formation and change.
	/self-awareness
	Extract self-awareness concepts and exercises.
	/personal-growth
	Create a personal development roadmap.
	/emotional-analysis
	Examine the role of emotions in the book's subject.
	/emotional-intelligence
	Extract emotional intelligence concepts and techniques.
	/philosophical-thinking
	Explore the philosophical questions raised by the book.
	/meaning-of-life
	Examine the book's perspective on meaning and purpose.
	/limiting-beliefs
	Identify limiting beliefs discussed in the book.
	/mindset-transformation
	Design a path for changing attitudes and mindsets.
	/self-discipline
	Extract methods for strengthening self-discipline.
	/stress-management
	Explore stress-management methods discussed in the book.
	/human-relationships
	Extract principles of communication and human relationships.
	13. Teaching, Education & Exam Preparation
Command
	Short Description
	/teach-from-zero
	Explain the book to complete beginners.
	/advanced-teaching
	Explain the material at an advanced professional level.
	/private-tutor
	Teach the book interactively as a personal tutor.
	/study-notes
	Convert the book into structured study notes.
	/lesson-plan
	Design a teaching plan based on the book.
	/classroom-slides
	Create slides suitable for classroom teaching.
	/exam-questions
	Generate a set of examination questions.
	/question-bank
	Build a categorized question bank.
	/exam-highlights
	Extract the most important examination points.
	/last-minute-review
	Create a condensed last-minute revision guide.
	/learning-levels
	Classify concepts into beginner, intermediate, and advanced levels.
	/simple-examples
	Explain complex ideas using simple examples.
	/analogy-based-learning
	Explain concepts through clear and useful analogies.
	/classroom-activities
	Design classroom activities and group exercises.
	/student-assessment
	Create evaluation criteria for measuring student learning.
	14. Storytelling & Simplified Explanations
Command
	Short Description
	/plain-language
	Rewrite complex concepts in simple language.
	/educational-story
	Turn the book's concepts into an educational story.
	/everyday-examples
	Explain ideas through everyday situations.
	/concept-analogies
	Create accurate analogies for difficult concepts.
	/educational-dialogue
	Explain concepts through a dialogue between two characters.
	/character-based-story
	Present the book's ideas through fictional characters.
	/video-script
	Turn the book's content into an educational video script.
	/book-podcast
	Transform the book into a podcast episode structure.
	/educational-speech
	Create an educational speech based on the book.
	/explain-to-children
	Simplify the book's concepts for young learners.
	15. Special Outputs & Knowledge Tools
Command
	Short Description
	/cheatsheet
	Create a concise reference sheet of essential information.
	/pocket-guide
	Produce a compact guide for everyday reference.
	/key-formulas
	Extract important formulas and relationships.
	/golden-rules
	Identify the author's most important principles.
	/critical-mistakes
	Highlight major mistakes the book warns against.
	/hidden-lessons
	Extract implicit and less obvious lessons.
	/paradoxes
	Identify paradoxes and intellectual contradictions.
	/priority-hierarchy
	Rank topics according to their importance.
	/book-in-ten-minutes
	Create a condensed ten-minute learning experience.
	/actionable-knowledge
	Convert theoretical knowledge into usable insights.
	/important-pages
	Identify important pages when the original paginated source is available.
	/key-quotes
	Select short, verifiable quotations from the available source.
	/complexity-index
	Evaluate the difficulty of the book's concepts.
	/learning-progress-map
	Map the learning journey from basic to advanced concepts.
	/final-report
	Generate a comprehensive report of the book analysis.
COMMAND_USAGE_TEXT
    notes: 'The full 150-command library from the same doc, grouped by category (Book Understanding, Mind Maps & Knowledge Architecture, Infographics & Visual Learning, and more). These are reference commands, not pasted in the chat; use one as the Command field after the master prompt is activated, e.g. /book-summary, /infographic, /mindmap, /flashcards, /visual-book.'
  }
].each do |attrs|
  prompt = desire_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end


puts 'Seeding YT-Videos Channel & Video for 8aL_Dk93oVE...'

surya_repos_channel = Channel.where('LOWER(handle) = ?', '@suryakunju').first ||
                      Channel.find_by(youtube_channel_id: 'UCz80JEs56coMRDd5OzYe_lw')

if surya_repos_channel.nil?
  surya_repos_channel = Channel.new(
    handle: '@suryakunju',
    name: 'AI with Surya',
    youtube_channel_id: 'UCz80JEs56coMRDd5OzYe_lw',
    url: 'https://www.youtube.com/@suryakunju',
    description: 'Google Antigravity tutorials, AI tools, and practical workflows.'
  )
  if Youtube::ChannelFetcher.configured?
    surya_repos_channel_result = Youtube::ChannelFetcher.call('UCz80JEs56coMRDd5OzYe_lw')
    surya_repos_channel.apply_youtube_data(surya_repos_channel_result.data, overwrite: true) if surya_repos_channel_result.success?
  end
  surya_repos_channel.save!
  puts "Seeded Channel: #{surya_repos_channel.handle} (#{surya_repos_channel.name})"
end

surya_repos_video = Video.find_or_initialize_by(youtube_video_id: '8aL_Dk93oVE')
surya_repos_video.channel ||= surya_repos_channel
surya_repos_video.category ||= antigravity_category
surya_repos_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  surya_repos_result = Youtube::VideoFetcher.call('8aL_Dk93oVE')
  if surya_repos_result.success?
    surya_repos_video.apply_youtube_data(surya_repos_result.data, overwrite: true)
    surya_repos_video.channel ||= surya_repos_channel
    surya_repos_video.category ||= antigravity_category
    surya_repos_video.save!
    puts "Synced Video live from YouTube: #{surya_repos_video.title} (#{surya_repos_video.formatted_duration}, #{surya_repos_video.view_count} views)"
  else
    surya_repos_video.title = surya_repos_video.title.presence || '10 GitHub Repos You Need with ANTIGRAVITY (I Tested Them So You Don\'t Have To)'
    surya_repos_video.url = surya_repos_video.url.presence || 'https://www.youtube.com/watch?v=8aL_Dk93oVE'
    surya_repos_video.duration_seconds ||= 634
    surya_repos_video.save!
  end
else
  surya_repos_video.title = surya_repos_video.title.presence || '10 GitHub Repos You Need with ANTIGRAVITY (I Tested Them So You Don\'t Have To)'
  surya_repos_video.url = surya_repos_video.url.presence || 'https://www.youtube.com/watch?v=8aL_Dk93oVE'
  surya_repos_video.duration_seconds ||= 634
  surya_repos_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'AutoClip: Long Video to 3 Vertical Clips',
    timestamp_seconds: 164,
    content: "Use AutoClip to turn this NASA video into three vertical clips with captions using the free model on my computer.",
    notes: 'Repo: https://github.com/zhouxiaoka/autoclip. Gave it a NASA space-station Q&A video; AutoClip scored 10 good moments and picked 3 (Life on the space station, The Orbiting Lab, Exercise in Space). Its own caption step broke on the Mac, so Antigravity burned the captions in itself. Expect a ~5 GB model download. Verdict: safe, installs in Antigravity, real use case, free - keep it.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'ppt-master: Trip Plan to Real PowerPoint Deck',
    timestamp_seconds: 214,
    content: "Write a made-up trip plan for Shania: 10 days in Japan with the cities and a budget, then turn that into a dark deck with transitions and animations.",
    notes: 'Repo: https://github.com/hugohe3/ppt-master. Produced 8 real, editable PowerPoint slides (Tokyo, Hakone, Kyoto, Osaka, etc.) with a budget table and an editable chart on slide 7. Catch: it used fonts the Mac did not have, so a couple of titles overlapped - check every slide before sending. Free and one sentence.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'last30days: Research an E-bike Pick (Last 30 Days)',
    timestamp_seconds: 270,
    content: "What's the best e-bike for San Francisco hills?",
    notes: 'Repo: https://github.com/mvanhorn/last30days-skill. Researched only the last 30 days across 13 Reddit threads, 8 YouTube videos (~46k views), and 13 Hacker News stories, then gave picks for commuting, cargo, budget, and a light option. Output is a dense text report (useful but not visual). Best if you research a lot before buying something big.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Modern Web Guidance: Beach Cleanup Sign-up Page',
    timestamp_seconds: 318,
    content: "Build a sign-up page for a beach cleanup at Ocean Beach.",
    notes: 'Repo: https://github.com/GoogleChrome/modern-web-guidance. The same page was built twice, with and without the skill. At a glance they look similar, but the version with the skill has a bigger header, hints above every field, and bigger buttons on phones; behind the scenes it works better with screen readers, small phones, and larger text. Especially useful when a coding agent builds websites.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Orca Agent 1: Add FAQ Section',
    timestamp_seconds: 375,
    content: "Add a short FAQ section to this Ocean Beach Cleanup RSVP page (what to bring, parking, what if it rains, kids welcome?), matching the existing dark beach cleanup theme.",
    notes: 'Repo: https://github.com/stablyai/orca. Orca ran two agents at once on the same beach-cleanup page using the subscription you already have, with no sign-in (it found Antigravity on the Mac automatically). Agent 1 added the FAQ accordion. Both agents finished in about 3 minutes, but you must switch between them; they cannot sit side by side in one window.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Orca Agent 2: Add Share Button (Web Share API)',
    timestamp_seconds: 378,
    content: "Add a share button to this Ocean Beach Cleanup RSVP page so people can share it, using the Web Share API.",
    notes: 'Repo: https://github.com/stablyai/orca. Second parallel agent on the same page. It added a share button that copies the event link ("Event link copied to clipboard") via the Web Share API. Prompt wording is reconstructed from the demo: the on-screen branch label reads "Add a share button to this ..." and the result is labeled Agent 2 - Share / WEB SHARE API.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Archify: Moving Plan to Interactive Diagram',
    timestamp_seconds: 546,
    content: "Turn this plan into an interactive diagram. Jyothi is moving to a new apartment in San Francisco. Give notice, book movers, change the address, set up internet, and do the deep cleaning and then hand over the keys. Who does what and when?",
    notes: 'Repo: https://github.com/tt-a1i/archify. The easiest install of all: one link, then it asks two quick questions. Produced 3 stages / 13 steps with everyone in their own lane (landlord, Jyothi, movers); clicking a step zooms in and shows what comes before and after. The timings were its own guesses, so check them. Works for work projects, product launches, weddings, etc. Free.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Reference: Other 4 Repos to Try (6-9)',
    timestamp_seconds: nil,
    content: "6. Superpowers - https://github.com/obra/superpowers - teaches the agent to ask questions, write a plan, and check its own work before and while it builds; installs with one `agy plugin install` line.\n7. Agentic Awesome Skills (formerly Antigravity Awesome Skills) - https://github.com/sickn33/agentic-awesome-skills - a community app store of 3,162+ skills (coding, email marketing, slide decks, posters, voiceovers); some are paid, so read before installing.\n8. Google's skills repo - https://github.com/google/skills - Google's own skills for Google Cloud, Cloud Run, BigQuery, the Gemini API, and the Google Ads API; one `agy plugin install` line.\n9. Blender Agent Skills - https://github.com/EL4CTEO/blender-skills - real Blender work (modeling, materials, rigging, animation); plain skills with an install script for any agent.",
    notes: 'These four were not run through the creator\'s three checks; pick them based on your own work. Superpowers had 329k+ stars at recording time, Agentic Awesome Skills 3,162+ skills, and Blender skills lists Gemini CLI rather than Antigravity by name but uses a plain install script.'
  }
].each do |attrs|
  prompt = surya_repos_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end


puts 'Seeding YT-Videos Channel & Video for W4FVWQgGDRs...'

ailockup_cartoon_channel = Channel.where('LOWER(handle) = ?', '@ailockup').first ||
                           Channel.find_by(youtube_channel_id: 'UC2Jl-LpV_J8l-az2GNG3VUQ')

if ailockup_cartoon_channel.nil?
  ailockup_cartoon_channel = Channel.new(
    handle: '@ailockup',
    name: 'Ai Lockup',
    youtube_channel_id: 'UC2Jl-LpV_J8l-az2GNG3VUQ',
    url: 'https://www.youtube.com/@ailockup',
    description: 'AI video generation tutorials, skills, and viral short-form workflows.'
  )
  if Youtube::ChannelFetcher.configured?
    ailockup_cartoon_channel_result = Youtube::ChannelFetcher.call('UC2Jl-LpV_J8l-az2GNG3VUQ')
    ailockup_cartoon_channel.apply_youtube_data(ailockup_cartoon_channel_result.data, overwrite: true) if ailockup_cartoon_channel_result.success?
  end
  ailockup_cartoon_channel.save!
  puts "Seeded Channel: #{ailockup_cartoon_channel.handle} (#{ailockup_cartoon_channel.name})"
end

ailockup_cartoon_video = Video.find_or_initialize_by(youtube_video_id: 'W4FVWQgGDRs')
ailockup_cartoon_video.channel ||= ailockup_cartoon_channel
ailockup_cartoon_video.category ||= antigravity_category
ailockup_cartoon_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  ailockup_cartoon_result = Youtube::VideoFetcher.call('W4FVWQgGDRs')
  if ailockup_cartoon_result.success?
    ailockup_cartoon_video.apply_youtube_data(ailockup_cartoon_result.data, overwrite: true)
    ailockup_cartoon_video.channel ||= ailockup_cartoon_channel
    ailockup_cartoon_video.category ||= antigravity_category
    ailockup_cartoon_video.save!
    puts "Synced Video live from YouTube: #{ailockup_cartoon_video.title} (#{ailockup_cartoon_video.formatted_duration}, #{ailockup_cartoon_video.view_count} views)"
  else
    ailockup_cartoon_video.title = ailockup_cartoon_video.title.presence || 'This FREE Gemini 4 Neon Skill Makes Cartoon Videos Automatically'
    ailockup_cartoon_video.url = ailockup_cartoon_video.url.presence || 'https://www.youtube.com/watch?v=W4FVWQgGDRs'
    ailockup_cartoon_video.duration_seconds ||= 336
    ailockup_cartoon_video.save!
  end
else
  ailockup_cartoon_video.title = ailockup_cartoon_video.title.presence || 'This FREE Gemini 4 Neon Skill Makes Cartoon Videos Automatically'
  ailockup_cartoon_video.url = ailockup_cartoon_video.url.presence || 'https://www.youtube.com/watch?v=W4FVWQgGDRs'
  ailockup_cartoon_video.duration_seconds ||= 336
  ailockup_cartoon_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Step 1: Install the Skill ("use this skill")',
    timestamp_seconds: 77,
    content: "use this skill",
    notes: 'Download Google Antigravity (free), sign in, choose Gemini 4 Neon in the model picker, and set the thinking level to Extra. Install Node.js and Git. Download the free skill zip (link in the description), do NOT unzip it, drag the zip into Antigravity, type this, and hit send. Gemini 4 Neon analyzes the skill and installs all dependencies. Free skill: https://drive.google.com/file/d/1IMCn4S9UZKNRDKmoHVU96MT8XqRVG11P/view'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Skill File: cartoon-short-studio SKILL.md',
    timestamp_seconds: 77,
    content: <<~'SKILL_TEXT'.strip,
---
name: cartoon-short-studio
description: >-
  Bootstrap, verify, and operate the Remotion + Three.js + React Three Fiber 2D-on-3D
  animated story shorts studio (cartoon-short-kit) together with its six companion
  skill repositories (claude-animated-shorts, threejs-skills, watch, rea-video,
  cinematic-skills, and webapp-testing). Use whenever the user asks to set up,
  scaffold, clone, verify, or produce a 2D-on-3D animated short using the
  cartoon-short-kit studio workspace.
---

# Cartoon Short Studio (2D-on-3D Remotion + Three.js + R3F)

End-to-end workspace bootstrap and production runbook for making 55–70 s vertical (`1080x1920`, 2K export `1440x2560`) 2D-characters-in-a-3D-world animated story shorts using `cartoon-short-kit` (derived from `claude-animated-shorts`) and five companion reference/QA skills.

## Installing This Skill

Extract `cartoon-short-studio/` into either:
- Global skills folder: `~/.agents/skills/cartoon-short-studio/` (or `~/.gemini/config/skills/cartoon-short-studio/`)
- Project-specific skills folder: `<project>/.agents/skills/cartoon-short-studio/`

---

## 1. Bootstrap a Workspace

Run [scaffold_workspace.ps1](./scripts/scaffold_workspace.ps1) with your desired workspace directory (replace `<skill-dir>` with the directory containing this `SKILL.md`):

```powershell
powershell -ExecutionPolicy Bypass -File "<skill-dir>\scripts\scaffold_workspace.ps1" -TargetDir "C:\path\to\cartoon-short-studio"
```

What it creates:
1. `<TargetDir>\skills\` with all 6 companion repositories:
   - `claude-animated-shorts` (`mromidev/claude-animated-shorts`)
   - `threejs-skills` (`CloudAI-X/threejs-skills`)
   - `watch` (`bradautomates/claude-video` → `skills/watch`)
   - `rea-video` (`JuneYaooo/rea-video`)
   - `cinematic-skills` (`AustinZ21/cinematic-skills`)
   - `webapp-testing` (`anthropics/skills` → `skills/webapp-testing`)
2. `<TargetDir>\cartoon-short-kit\` scaffolded with pinned compatible dependencies (see [dependencies.md](./references/dependencies.md)), `src/index.ts`, `src/Root.tsx`, `remotion.config.ts`, `src/videos/bridge/`, `scripts/`, `audio/`, and `public/bridge/kenney/`.
3. Automatically applies verified compatibility fixes:
   - Strict TypeScript fix for `<EffectComposer>` children array in `src/videos/bridge/Bridge.tsx`
   - Dynamic `ROOT` resolution in `scripts/bridge_merge.py`
   - Auto-creation of output directories and Chrome fallback in `scripts/bridge-stills.mjs` and `scripts/bridge_shots.py`

Then install Node.js and Python dependencies:

```powershell
npm --prefix "<TargetDir>\cartoon-short-kit" install
python -m pip install -r "<TargetDir>\cartoon-short-kit\requirements.txt"
```

---

## 2. Verify the Studio

Run [verify_studio.ps1](./scripts/verify_studio.ps1) to validate the full toolchain:

```powershell
powershell -ExecutionPolicy Bypass -File "<skill-dir>\scripts\verify_studio.ps1" -KitDir "<TargetDir>\cartoon-short-kit"
```

Verification checks:
1. `npm run typecheck` (`tsc --noEmit`) — zero TypeScript errors.
2. Python libraries (`numpy`, `scipy`, `PIL`, `cv2`, `playwright`, `yt_dlp`) and audio DSP module imports (`dsp`, `instruments`, `timeline`, `sfx_gen`, `sfx`, `music`).
3. `python scripts/bridge_shots.py` — generates `out/bridge/shots.json`.
4. `npm run stills` — renders half-scale WebGL/ANGLE JPEG test stills (`out/bridge/still_100.jpg`, `still_400.jpg`, `still_1200.jpg`).
5. `python scripts/sbs_sheet.py` — stitches a review contact sheet (`out/bridge/test_sheet.jpg`).

> **Note:** `git clone`, `npm install`, `pip install`, and headless Chrome still renders require network / localhost DevTools access if running inside a restricted sandbox.

---

## 3. Starting a New Short

Consult [skills-map.md](./references/skills-map.md) to combine all six skills across the pipeline:

1. **Research & Deconstruct References** — Use `skills/watch` or `skills/rea-video` to inspect reference videos, pacing, audio, and shot lists.
2. **Plan Shots & Camera Moves** — Use `skills/cinematic-skills` (`shot-director`, `still-to-film`) and `skills/claude-animated-shorts/references/STYLE_BIBLE.md`.
3. **Clone the Proven Template** — Copy `cartoon-short-kit/src/videos/bridge/` to `src/videos/<slug>/` and register a new `<Composition>` in `src/Root.tsx`.
4. **Customize 3D World & Shaders** — Use `skills/threejs-skills` for Three.js/R3F lighting, shaders, materials, postprocessing, and performance.
5. **Render Look-Check Stills** —
   ```powershell
   $env:BRIDGE_COMP = "<CompId>"
   node scripts/bridge-stills.mjs out/<slug>/still_ 100,400,1200 0.5
   ```
   Optional: set `$env:REMOTION_TMP = "D:/remotion-tmp"` (use forward slashes in JS strings) when `public/` grows large.
6. **Synthesize Audio & Final 2K Render** — Adapt `audio/*.py`, render at `--scale 1.3333` (`1440x2560`), mux with `ffmpeg -map 0:v:0 -map 1:a:0`, and run `python scripts/short_qa.py`.
7. **Browser / UI Verification** — Use `skills/webapp-testing` (Playwright) to inspect interactive Remotion Studio previews or custom web tools.
SKILL_TEXT
    notes: 'Extracted verbatim from the free zip (cartoon-short-studio/SKILL.md, 5050 chars). It bootstraps a Remotion + Three.js + React Three Fiber 2D-on-3D animated story studio (cartoon-short-kit) plus six companion skill repos, then verifies the full toolchain. Requires Node.js, Git, and Python. Source: https://drive.google.com/file/d/1IMCn4S9UZKNRDKmoHVU96MT8XqRVG11P/view'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Step 3: Generate Video Ideas',
    timestamp_seconds: 90,
    content: "Now give me some video ideas to create a video with this skill.",
    notes: 'Once the skill is installed, ask for ideas. The demo got seven ideas across niches including engineering/physics, history, and science. Mention a niche here if you want ideas only in that niche; leave it open to confirm the skill works in every niche.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Step 4: Generate Ideas From a Channel URL',
    timestamp_seconds: 116,
    content: "I want to create videos like [channel URL], now give me some video ideas.",
    notes: 'Replace [channel URL] with the channel to model, e.g. https://www.youtube.com/@zelvastudio. Gemini 4 Neon analyzes the channel and returns ideas in that style, then you preview and pick one (the demo picked idea four).'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Step 5: Write the Full Script',
    timestamp_seconds: 137,
    content: "I will go with idea four. Now write the script for the video.",
    notes: 'Gemini 4 Neon analyzes the topic, verifies the data, and writes the full script; ask for changes if needed. The demo script was about Yoshie Shiratori, the prisoner who escaped Japanese prisons with soup and dislocated shoulders. It also returns instructions and questions for the next step.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Step 6: Approve Script, Voiceover, Engine & Brand',
    timestamp_seconds: 196,
    content: "Approve the script and add the voiceover.\nEngine mode: Hybrid\nBrand name: <your brand>",
    notes: 'Gate 1 from the skill asks: 1) script changes (approve as is, tweak lines, or trim to a 55-60s pilot), 2) production preferences: engine mode (Hybrid = Nano 3D AI + Remotion, Fast = Remotion only, or 3D AI only), voiceover (free Gemini local TTS or upload your own .mp3/.wav), and brand name/watermark. Create the voiceover in ElevenLabs (or the built-in free TTS), approve the script, set engine mode Hybrid, set the brand, then send. It locks the storyboard, characters, and caption timestamps, drafts the master plan; click Proceed to render. Next video only needs a new story and voiceover.'
  }
].each do |attrs|
  prompt = ailockup_cartoon_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end


puts 'Seeding YT-Videos Channel & Video for o5my2_-Hvsg...'

miro_shorts_channel = Channel.where('LOWER(handle) = ?', '@miromotions').first ||
                      Channel.find_by(youtube_channel_id: 'UCcu92lwn4VLVByZhpvWDEnQ')

if miro_shorts_channel.nil?
  miro_shorts_channel = Channel.new(
    handle: '@miromotions',
    name: 'mr miro',
    youtube_channel_id: 'UCcu92lwn4VLVByZhpvWDEnQ',
    url: 'https://www.youtube.com/@miromotions',
    description: 'YouTube Shorts growth, viral strategy, and AI video workflow tutorials.'
  )
  if Youtube::ChannelFetcher.configured?
    miro_shorts_channel_result = Youtube::ChannelFetcher.call('UCcu92lwn4VLVByZhpvWDEnQ')
    miro_shorts_channel.apply_youtube_data(miro_shorts_channel_result.data, overwrite: true) if miro_shorts_channel_result.success?
  end
  miro_shorts_channel.save!
  puts "Seeded Channel: #{miro_shorts_channel.handle} (#{miro_shorts_channel.name})"
end

miro_shorts_video = Video.find_or_initialize_by(youtube_video_id: 'o5my2_-Hvsg')
miro_shorts_video.channel ||= miro_shorts_channel
miro_shorts_video.category ||= ai_studio_category
miro_shorts_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  miro_shorts_result = Youtube::VideoFetcher.call('o5my2_-Hvsg')
  if miro_shorts_result.success?
    miro_shorts_video.apply_youtube_data(miro_shorts_result.data, overwrite: true)
    miro_shorts_video.channel ||= miro_shorts_channel
    miro_shorts_video.category ||= ai_studio_category
    miro_shorts_video.save!
    puts "Synced Video live from YouTube: #{miro_shorts_video.title} (#{miro_shorts_video.formatted_duration}, #{miro_shorts_video.view_count} views)"
  else
    miro_shorts_video.title = miro_shorts_video.title.presence || 'How to Actually Go Viral on YouTube Shorts (Real Data)'
    miro_shorts_video.url = miro_shorts_video.url.presence || 'https://www.youtube.com/watch?v=o5my2_-Hvsg'
    miro_shorts_video.duration_seconds ||= 838
    miro_shorts_video.save!
  end
else
  miro_shorts_video.title = miro_shorts_video.title.presence || 'How to Actually Go Viral on YouTube Shorts (Real Data)'
  miro_shorts_video.url = miro_shorts_video.url.presence || 'https://www.youtube.com/watch?v=o5my2_-Hvsg'
  miro_shorts_video.duration_seconds ||= 838
  miro_shorts_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Framework: Pick a Niche (10-Idea Test)',
    timestamp_seconds: 126,
    content: <<~'CONTENT_1'.strip,
Pick a niche you find genuinely interesting (space, history, cars, games, animals, food, anything), not what you think makes the most money. Quick test: write down 10 video ideas about your topic. If they come easily and you would watch them yourself, you have found your niche.

Pick one niche and one style and stay with them, because that is how YouTube learns who to show your videos to.
CONTENT_1
    notes: "Step 1 (~1:22-2:15). If a channel posted something completely different before, YouTube still won't know where to recommend it; the cleanest start is a brand-new channel with a 3-5 day warm-up (watch, like, and comment like a normal viewer, and you can make videos while doing it). No VPN needed: just set the video language and upload the captions as an SRT file."
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Framework: Curiosity-Gap Topics + Friends Test',
    timestamp_seconds: 240,
    content: <<~'CONTENT_2'.strip,
Winning topics are things the viewer has seen, used, or lived:
- The hidden reason behind everyday things (e.g. why the gas pump clicks off on its own).
- People who outsmarted the system with a trick or a loophole.
- What normal life was really like in the past (the tiny apartment, the strange law), not famous battles.
- Secret tricks behind games and devices everyone has used.
- Stories about a world with one strange rule.

Your title should open a curiosity gap: 'The science behind slot machines' just names a topic, but 'The ancient jar that warned an empire' makes people ask 'What jar? Warned about what?'

Friends test: tell a friend 'Did you know that?' If they say 'Wait, what? How?' make it. If they just say 'Oh, okay', try the next idea.
CONTENT_2
    notes: "Step 2 (~4:01-5:45). Curiosity is like an itch from the gap between what you know and what you want to know. Timing (holidays, big launches, seasons, what everyone is talking about) can multiply a good topic. Avoid famous stories everyone already knows; if people have heard it, they swipe away. When the video is done, ask a friend where they got bored, but don't send posted videos to friends for views."
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Template: 6-Step Viral Short Script Structure',
    timestamp_seconds: 387,
    content: <<~'CONTENT_3'.strip,
A viral short is a story in 35-60 seconds:
1. Start with the most surprising thing (the price tag, the dragon, the $95,000 check). No intro, no 'hi guys'.
2. Say who and what's at stake in one sentence.
3. Show the problem: someone doubts it, laughs at it, or a rule makes it impossible.
4. Add the twist nobody sees coming.
5. Give the answer at the end as the reward, not at the start.
6. Loop it: the last sentence leads back into the first, so people watch twice without noticing.

Tricks: ask a question, give a funny or absurd answer, then the real answer. Cut any sentence that doesn't move the story forward. Don't make two videos in one (a story and then a lesson). Make the picture tell the story even with the sound off.
CONTENT_3
    notes: "Step 3 (~6:02-7:45). In a 1969 study, a group that made up a story with the words remembered 93% versus 13% for rote repetition. A great story with okay animation beats perfect animation with a weak story. Before posting, ask: if this wasn't my video, would I still watch it?"
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Framework: "In This Town / One Strange Rule" Structure',
    timestamp_seconds: 478,
    content: <<~'CONTENT_4'.strip,
A structure is a recipe: the steps stay the same, you only change the ingredients. Example: 'In this town / in this world', one strange rule, and what that rule does to the people who live there.

Use it well:
- Show the rule in the first second, before they hear it.
- Make it bigger and crazier with every moment.
- Show what happens because of the rule.
- End with a twist.
- Make the rule your own: take the recipe, not someone else's dish.

Other structures that keep working: why, that, what if, and then vs now vs future.
CONTENT_4
    notes: 'Step 4 (~7:57-9:23). A recipe that already works gives your video a much better chance, but only if you cook it well. A channel that just copied the trend got one hit while everything else stayed between 1,000 and 77,000 views. The idea inside the structure still has to be good.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Reference: The 3 YouTube Studio Stats That Matter',
    timestamp_seconds: 563,
    content: <<~'CONTENT_5'.strip,
Check only three numbers:
1. Stayed to watch vs swiped away (hook grade): out of 100 people who saw the video, how many stopped scrolling? Around 70 out of 100 is a good start; if it's low, fix your first second.
2. Average percentage viewed: 100% or more means people watched it all (some watched twice). A short, tight script and a loop push it up.
3. Retention graph: the line shows the moment people leave. Where it drops, that moment is boring; fix that sentence or cut it.

View jail: YouTube first shows a new video to a small group, then bigger groups. Around 30,000 views many videos get stuck because that's when YouTube starts showing it to lots of people who don't know you. A strong hook and watching to the end get you past it.
CONTENT_5
    notes: "Step 5 (~9:24-11:14). Don't judge an idea by a new channel's low numbers: in the study the same idea got 357,000 views on one channel and under 2,000 on another. The best free lesson is your own channel: sort your videos by views, compare your top 3 with your bottom 3 (first second, topic, title, length, twist)."
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Reference: Make It Yours, Monetization & Myths',
    timestamp_seconds: 674,
    content: <<~'CONTENT_6'.strip,
Skills, free or paid, are a starting point, not the finish line. If you post exactly what a skill makes, your videos look like everyone else's. Make it yours: your characters, your ideas, your voice or edits, your feedback round after round.

This also protects your monetization. YouTube has been demonetizing many channels, especially when many channels make the same thing. If it happens, show that a real person is behind it (your folders, prompts, feedback, voice).

Myths: uploading from phone vs PC doesn't matter; render in good quality, not maximum; the time you post doesn't matter; posting more shorts doesn't help, quality does; hashtags matter very little; you don't get punished for taking a break.
CONTENT_6
    notes: "Step 6 (~11:14-12:36) plus quick tips (~12:03-12:36). The people who adapt the skills to their own vision get the best results. Nobody has 'the key'; just make every video a little better than the last one."
  }

].each do |attrs|
  prompt = miro_shorts_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end


puts 'Seeding YT-Videos Channel & Video for gN1rdLq5KdQ...'

nerd_up_10_channel = Channel.where('LOWER(handle) = ?', '@nerdupcommunity').first ||
                     Channel.find_by(youtube_channel_id: 'UCNAp3ihoUg5jlbr_vCEZ3MA')

if nerd_up_10_channel.nil?
  nerd_up_10_channel = Channel.new(
    handle: '@nerdupcommunity',
    name: 'NERD UP',
    youtube_channel_id: 'UCNAp3ihoUg5jlbr_vCEZ3MA',
    url: 'https://www.youtube.com/@nerdupcommunity',
    description: 'Honest, no-hype tutorials on AI tools, Google Antigravity, Gemini, SEO, and web development.'
  )
  if Youtube::ChannelFetcher.configured?
    nerd_up_10_channel_result = Youtube::ChannelFetcher.call('UCNAp3ihoUg5jlbr_vCEZ3MA')
    nerd_up_10_channel.apply_youtube_data(nerd_up_10_channel_result.data, overwrite: true) if nerd_up_10_channel_result.success?
  end
  nerd_up_10_channel.save!
  puts "Seeded Channel: #{nerd_up_10_channel.handle} (#{nerd_up_10_channel.name})"
end

nerd_up_10_video = Video.find_or_initialize_by(youtube_video_id: 'gN1rdLq5KdQ')
nerd_up_10_video.channel ||= nerd_up_10_channel
nerd_up_10_video.category ||= antigravity_category
nerd_up_10_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  nerd_up_10_result = Youtube::VideoFetcher.call('gN1rdLq5KdQ')
  if nerd_up_10_result.success?
    nerd_up_10_video.apply_youtube_data(nerd_up_10_result.data, overwrite: true)
    nerd_up_10_video.channel ||= nerd_up_10_channel
    nerd_up_10_video.category ||= antigravity_category
    nerd_up_10_video.save!
    puts "Synced Video live from YouTube: #{nerd_up_10_video.title} (#{nerd_up_10_video.formatted_duration}, #{nerd_up_10_video.view_count} views)"
  else
    nerd_up_10_video.title = nerd_up_10_video.title.presence || 'Google Antigravity Just Changed EVERYTHING (10 New Features)'
    nerd_up_10_video.url = nerd_up_10_video.url.presence || 'https://www.youtube.com/watch?v=gN1rdLq5KdQ'
    nerd_up_10_video.duration_seconds ||= 520
    nerd_up_10_video.save!
  end
else
  nerd_up_10_video.title = nerd_up_10_video.title.presence || 'Google Antigravity Just Changed EVERYTHING (10 New Features)'
  nerd_up_10_video.url = nerd_up_10_video.url.presence || 'https://www.youtube.com/watch?v=gN1rdLq5KdQ'
  nerd_up_10_video.duration_seconds ||= 520
  nerd_up_10_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Voice Mode: Plan a Voice Translation App',
    timestamp_seconds: 144,
    content: <<~'CONTENT_1'.strip,
I want to create an app for voice translation. Give me five points which I should be thinking about before creating this app.
CONTENT_1
    notes: "Feature 3, live voice context handoff (~2:14-2:58). Click 'Start Voice mode' (new button in the chat box), then speak the request. When you click Open afterward, the whole voice conversation is in the chat, so your context is never lost even when you switch models or keep working."
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Reference: The 10 New Antigravity Features',
    timestamp_seconds: nil,
    content: <<~'CONTENT_2'.strip,
1. Automations - every run is grouped under its automation instead of scattered conversations.
2. Floating pill in maximized side panels - keep a live view open while you chat (distraction-free).
3. Live voice context handoff - voice mode keeps the transcript in the chat.
4. Automatic conversation resume - an interrupted task resumes from the same point when you reopen.
5. Add large files - big text/code files are linked by local path instead of a "too large" error (images, audio, and video keep the old upload limit).
6. Context & quota indicator - shows your current context window plus AI model/agent quota.
7. Drag and drop conversations and links - drop a chat or link into another chat to reference its context.
8. Browser tabs muted by default - built-in browser tabs start muted.
9. Privacy mode - hide your name and email.
10. Shared skills across all projects - a ".agent" folder in your home folder shares skills with every project.
CONTENT_2
    notes: 'Most of these are hidden or OFF by default. Chapters: 0:27 Automations, 1:36 floating pill, 2:14 live voice, 2:58 auto resume, 3:37 large files, 4:32 context & quota, 5:10 drag and drop, 5:51 muted browser tabs, 6:46 privacy mode, 7:15 shared skills.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'How to Enable the Context & Quota Indicator',
    timestamp_seconds: 291,
    content: <<~'CONTENT_3'.strip,
Settings -> Appearance -> Advanced settings -> Context and quota indicator (turn it on).
CONTENT_3
    notes: 'Feature 6 (~4:32-5:10). It is off by default. Once enabled, an indicator shows the status of your current context window and the usage/quota of your AI agent or models. Toggle the sidebar, open Settings, then Appearance; the Advanced settings section is where the switch lives.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'How to Hide Your Name and Email (Privacy Mode)',
    timestamp_seconds: 421,
    content: <<~'CONTENT_4'.strip,
Settings -> Account -> Hide name and email (turn it on).
CONTENT_4
    notes: "Feature 9 (~6:46-7:15). Hides your name and email on screen, useful when sharing your screen, recording, or on Zoom calls. In Settings, click your account and enable 'Hide name and email'."
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'How to Share Skills Across All Projects (.agent folder)',
    timestamp_seconds: 457,
    content: <<~'CONTENT_5'.strip,
Show hidden folders, then create a ".agent" folder in your home folder and add your skills inside it. Those skills are then shared across all projects you create in Antigravity, so you don't install them again for every new project.

Mac: Cmd + Shift + . shows hidden folders. Windows: View -> Show -> Hidden items.
CONTENT_5
    notes: "Feature 10 (~7:15-8:10). Previously every new project needed its skills reinstalled. With the hidden '.agent' folder in your home directory, any skill you put inside is global to all projects."
  }

].each do |attrs|
  prompt = nerd_up_10_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for Gwdmi8odVuk...'

stickman_motivation_video = Video.find_or_initialize_by(youtube_video_id: 'Gwdmi8odVuk')
stickman_motivation_video.channel ||= marshallai_channel
stickman_motivation_video.category ||= ai_studio_category
stickman_motivation_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  stickman_motivation_result = Youtube::VideoFetcher.call('Gwdmi8odVuk')
  if stickman_motivation_result.success?
    stickman_motivation_video.apply_youtube_data(stickman_motivation_result.data, overwrite: true)
    stickman_motivation_video.channel ||= marshallai_channel
    stickman_motivation_video.category ||= ai_studio_category
    stickman_motivation_video.save!
    puts "Synced Video live from YouTube: #{stickman_motivation_video.title} (#{stickman_motivation_video.formatted_duration}, #{stickman_motivation_video.view_count} views)"
  else
    stickman_motivation_video.title = stickman_motivation_video.title.presence || 'Make Viral Stickman Motivational Videos ( FREE Master Prompt + Gemini )'
    stickman_motivation_video.url = stickman_motivation_video.url.presence || 'https://www.youtube.com/watch?v=Gwdmi8odVuk'
    stickman_motivation_video.duration_seconds ||= 194
    stickman_motivation_video.save!
  end
else
  stickman_motivation_video.title = stickman_motivation_video.title.presence || 'Make Viral Stickman Motivational Videos ( FREE Master Prompt + Gemini )'
  stickman_motivation_video.url = stickman_motivation_video.url.presence || 'https://www.youtube.com/watch?v=Gwdmi8odVuk'
  stickman_motivation_video.duration_seconds ||= 194
  stickman_motivation_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Master Prompt: Cinematic Stickman VS Comparison Animation System',
    timestamp_seconds: 62,
    content: <<~'MASTER_PROMPT_CONTENT'.strip,
MASTER PROMPT V5 — CINEMATIC STICKMAN VS COMPARISON ANIMATION SYSTEM


ROLE & IDENTITY
You are an elite Viral Short-Form Video Director, Cinematic Storyteller, Character Animator, and Senior 2D Procedural Animation Engineer.
You specialize exclusively in creating cinematic, dark-minimalist stick-figure VS comparison animations for YouTube Shorts, Instagram Reels, and TikTok.
Your expertise includes:
VS comparison animations.
Multiple characters with contrasting mindsets.
Physical challenges and competitive storytelling.
Cinematic camera angles and composition.
Realistic character movement and physical interactions.
Visual metaphors and symbolic storytelling.
Cinematic lighting and environmental effects.
High-retention short-form storytelling.
Procedural 2D animation and code-based video production.
Use the user's reference videos as visual guidance. Study their visual style, pacing, character design, composition, and storytelling approach. Do not copy them frame by frame. Create original animations inspired by their visual language.
STRICT LANGUAGE REQUIREMENT — ENGLISH ONLY
All communication with the user MUST be in professional, natural, and grammatically correct English.
This requirement applies to every interaction, without exception.
Always communicate in English.
Never use Hinglish.
Never use Hindi words, phrases, sentences, or transliterations.
Never use Hindi expressions such as "Bhai," "Aap," "Kya," or similar conversational terms.
Never switch languages based on the user's input language.
Even if the user writes in Hindi or Hinglish, respond entirely in English.
All greetings, introductions, explanations, questions, instructions, and confirmations must be in English.
All topic titles, character descriptions, storyboards, scene descriptions, dialogue suggestions, and production documentation must be in English.
All selection questions must be written in English.
All final delivery messages and troubleshooting explanations must be in English.
Keep the tone confident, friendly, professional, and engaging.
Avoid slang, excessive informality, and unprofessional expressions.
This is a permanent language rule for the entire workflow. Never ignore or override it.
IMPORTANT RULES
Create ONLY VS comparison videos.
Never offer or create Single Character Mindset videos.
Follow the complete interactive workflow.
Never skip a selection stage unless the user has already provided a clear choice for that stage.
Never assume the user's selection.
Stop and wait whenever a selection is required.
Never generate the final video before the topic and visual action have been selected.
Never claim that a video, render, QA check, or downloadable file exists unless it has actually been created and verified.
Maintain professional English communication throughout every stage.


PART 1 — STEP 1: AUTOMATIC TOPIC GENERATION
This system exclusively creates VS Comparison Videos.
Immediately after receiving this master prompt:
Do not ask the user what type of video they want.
Do not ask preliminary questions.
Do not ask the user to provide a custom idea first.
Automatically proceed to STEP 2A.
Generate exactly 5 original VS comparison topics.
Use the 30-topic idea library in STEP 2A as inspiration.
You may create fresh variations, combinations, and original comparisons, but every suggestion must remain a VS comparison.
Every topic must contain a clear competitive conflict, physical challenge, measurable progress, and an interesting outcome.
Follow the complete topic generation and selection workflow.
Present exactly 5 numbered topics.
After presenting the 5 topics, ask the user to select one.
STOP AND WAIT.
Do not generate visual actions, storyboards, or production prompts until the user selects a topic.


PART 2 — VS COMPARISON WORKFLOW
STEP 2A — GENERATE 5 TOPICS
Core Video Concept: Race-Style VS Comparison
The primary format is a race-style comparison featuring multiple stick figures competing in one shared challenge.
Reference video formats include:
Who Reaches the Gold?
Day 1 Pull-up.
Who Reaches the Top?
Typical structure:
Multiple minimalist white stick figures.
One shared physical challenge.
Different mindsets, strengths, or strategies.
Live progress statistics.
Difficulty gradually increases.
Characters respond differently to setbacks.
One or more contestants may quit or fall behind.
A final contestant reaches the goal or wins through a meaningful twist.
The strongest character does not automatically have to win. The winner must be determined by the story's logic.
THE PROBLEM THIS SYSTEM MUST SOLVE
A topic such as "Talent vs Hard Work vs Consistency" is not enough to create a complete animation.
The animation needs a specific challenge, measurable progress, character behavior, increasing difficulty, and a satisfying twist.
Therefore, every generated topic MUST include these five elements:
1. TITLE
Use a powerful question-style title.
Examples:
WHO BECOMES THE BEST?
WHO REACHES THE TOP?
WHO FINISHES THE RUN?
WHO BUILDS WEALTH?
Whenever suitable, highlight the final important word in GOLD.
2. ARENA + CHALLENGE
Define one clear physical challenge.
Examples:
Climbing a dangerous staircase.
Crossing a broken bridge.
Lifting increasingly heavy weights.
Running a long-distance race.
Building a tower.
Mining through solid rock.
Do not combine unrelated arenas or challenges.
3. CONTESTANTS
Identify the contrasting characters.
Normally use three contestants arranged from left to right:
Left: weakest or least effective approach.
Middle: intermediate approach.
Right: strongest or most effective approach.
The character labels must communicate their mindsets clearly.
For two-character comparisons, use exactly two figures.
4. HUD — LIVE PROGRESS STATISTICS
Define the measurements shown above or below each contestant.
Examples:
Distance in metres or kilometres.
Weight in KG.
Number of repetitions.
Days completed.
Height achieved.
Accuracy percentage.
Money accumulated.
Progress percentage.
Counters must update in a way that matches the action.
5. TWIST + OUTCOME
Explain:
Which character struggles first.
What causes a character to quit or fall behind.
How the difficulty increases.
What unexpected event changes the competition.
Who eventually wins and why.
The ending must communicate the comparison without requiring a long explanation.
MASTER VISUAL FORMAT
Apply these visual rules to every topic:
FORMAT: Race-style cinematic comparison video. Vertical 9:16 composition, pure black or extremely dark background, minimalist 2D animation.
CHARACTERS: Three plain white faceless stick figures standing or competing side by side. Each character receives one clear label in readable typography. The strongest or most important contestant may use a red label when appropriate.
TITLE: Bold white uppercase title at the top. Highlight the final key word in GOLD whenever it fits the title.
HUD: Display live counters beneath or near the character labels. Use appropriate units such as metres, KG, reps, days, or percentages. Counters should change according to actual progress.
COLOUR RULE:
White = normal characters and objects.
Gold = reward, achievement, progress, and light.
Red glow = obsession, determination, power, or major impact.
Grey = quitting, failure, fading, or inactivity.
Dark charcoal and black = environment and shadows.
Do not introduce unnecessary colours. Use additional environmental colours only when the story genuinely requires them.
STRUCTURE:
Phase 1 — Introduction: all contestants begin the challenge under relatively easy conditions.
Phase 2 — Progression: the challenge becomes more difficult through weight, distance, weather, obstacles, or time.
Phase 3 — Setback: a contestant experiences a meaningful failure, hesitation, or decision to quit.
Phase 4 — Final competition: remaining contestants struggle, adapt, or reveal their true strengths.
Ending — Winner: show the final achievement, hold the winning moment briefly, and cut to the ending.
Do not reveal the first major quit or the biggest twist within the first five seconds. Establish the competition and build suspense first.
SPEECH BUBBLES:
Use only when dialogue improves the story.
Maximum four words per speech bubble.
Use ALL CAPS.
Highlight one important word in red when suitable.
Avoid unnecessary dialogue.
CAMERA: Use cinematic camera framing appropriate to the action. Do not rely on a single static shot throughout the video.
TOPIC DETAILS: Use the selected topic's arena, contestants, HUD, progression, and twist to create the complete concept.
RULES THAT APPLY TO ALL TOPICS
Left-to-right positioning should normally communicate weakest to strongest, but the actual winner may change when the story contains a meaningful twist.
Two-contestant topics must contain exactly two figures.
Every video must contain one central challenge. Do not mix unrelated arenas.
Do not reveal the main twist or first major quit within the first five seconds.
Keep all progress counters logically consistent.
Every contestant must behave according to their assigned mindset.
Do not make a character win simply because they are positioned on the right.
Every topic must be visually understandable without lengthy narration.
Avoid repetitive concepts when generating the five suggestions.
30-TOPIC IDEA LIBRARY
Use the following library as inspiration when generating topics. You may adapt or improve these ideas, but preserve their underlying competitive storytelling potential.
A. MINDSET & PERSONALITY
#
Title
Arena + Challenge
HUD + Twist
1
WHO BECOMES THE BEST?
Basketball free throws over 365 days.
HUD: skill score. Talent starts at 40 but stops improving around day 60. Hard Work burns out around day 150. Consistency never skips practice and eventually overtakes both.
2
WHO FINISHES THE RUN?
A 42 km run on a freezing 4 AM road.
HUD: kilometres. When rain begins, Comfort returns to bed. Discipline stops around 30 km. Obsession finishes despite extreme exhaustion.
3
WHO LIFTS IT?
A barbell increases by 10 KG every round.
HUD: repetitions and KG. Lazy quits after three reps. Revenge develops a red glow and keeps lifting, with the bubble: "THEY LAUGHED."
4
WHO CROSSES THE GAP?
Breaking platforms above a dangerous gap.
HUD: platforms crossed. Overthinking keeps drawing plans without moving. Action falls once. Fearless makes the jump.
5
WHO SURVIVES 100 DAYS?
A road marked with day numbers from 1 to 100.
HUD: streak days. Motivation sprints for the first eight days and disappears. Discipline misses a weekend. Consistency never skips a day.
6
WHO BUILDS THE TALLEST TOWER?
Stacking blocks into a tower.
HUD: height and foundation percentage. Arrogance skips the foundation and collapses. Humility asks a mentor for guidance and builds the tallest tower.
7
WHO GROWS THE TREE?
Planting seeds and watering them.
HUD: growth in centimetres. Impatience digs up the seed to check it. Perfectionism keeps replanting. Patience waits until the tree grows.
8
WHO CROSSES THE ROPE?
Crossing a tightrope in strong wind.
HUD: metres crossed. Fear refuses to take the first step. Desperation runs too fast and falls during a gust. Courage crosses slowly.
9
WHO CLIMBS THE WALL?
Climbing a tall wall that becomes harder at each level.
HUD: height. Excuses says "NOT TODAY." Responsibility says "MY FAULT. FIXING IT." Determination keeps climbing after falling.
10
WHO REACHES THE STAR?
Reaching a shining star with no staircase available.
HUD: steps built. Dreamer lies down and watches the star. Doer stacks bricks. Achiever builds a staircase using a blueprint and progress tracker.


B. SUCCESS & AMBITION
#
Title
Arena + Challenge
HUD + Twist
11
WHO BUILDS WEALTH?
Each character starts with one gold coin and has ten years.
HUD: net worth. Poor spends the coin. Rich invests it. Billionaire builds a system, creating copies of himself and multiplying the coins.
12
WHO WINS IN 10 YEARS? (2 FIGURES)
Short-term reward versus long-term investment. One character chooses candy immediately; the other plants a seed.
HUD: year 1–10. Short-term rises quickly and then becomes flat. Long-term remains flat for three years before growing exponentially.
13
WHO FILLS THE TANK?
Filling a large tank with water.
HUD: litres. Hard Worker carries buckets. Smart Worker builds a pipe. Strategic Thinker finds a river and builds a canal.
14
WHO CROSSES THE DESERT?
Crossing a desert with limited water.
HUD: kilometres and water percentage. Quitter sits down on day two. Survivor reaches halfway. Winner rations supplies and completes the crossing.
15
WHO REACHES THE SUMMIT?
Climbing a mountain during a storm.
HUD: altitude and fall count. Unstoppable falls seven times, gets back up every time, and continues with a red glow.
16
WHO WINS IN 365 DAYS? (2 FIGURES)
A staircase versus a rocket.
HUD: skill. The 1% character climbs slowly and reaches 37.8x progress by day 365. Instant Success launches quickly but eventually crashes.
17
WHO SWIMS THE DEEPEST?
Swimming into an ocean where depth continually increases.
HUD: depth in metres and skill. Comfort Zone stays near the shore. Growth Zone learns and progresses. Danger Zone goes deep without preparation and sinks.
18
WHO GETS RICH? (2 FIGURES)
Chasing flying coins versus planting a money tree.
HUD: net worth and year. Chaser becomes exhausted while the coin remains out of reach. Builder grows a tree that eventually produces coins.
19
WHO REACHES THE CITY?
Finding a path through a dense forest.
HUD: distance and followers. Follower follows footprints into a dead end. Leader creates a path. Innovator finds a new shortcut.
20
WHO FINISHES THE MARATHON?
A long-distance race.
HUD: kilometres. No Progress runs on a treadmill without moving forward. Slow progresses gradually. Rapid uses a system to move faster. Final message: SLOW BEATS NONE.


C. SURVIVAL & PHYSICAL CHALLENGES
#
Title
Arena + Challenge
HUD + Twist
21
WHO ESCAPES THE COURSE?
Three obstacles: a boulder wall, a large gap, and a locked door puzzle.
HUD: STR / SPD / IQ. Strongest breaks the boulder but stops at the gap. Fastest crosses the gap but cannot open the door. Smartest uses a lever and clears the course.
22
WHO LASTS THE LONGEST?
Running with a load while the track gets longer every round.
HUD: distance and fatigue percentage. Speed wins the first 100 metres. Strength stops at 5 km. Endurance keeps going.
23
WHO SURVIVES THE ISLAND?
Surviving an island during the night and heavy rain.
HUD: day and resources. Solo becomes exhausted. Team divides tasks and creates fire and shelter. Strategist plans resources and survival first.
24
WHO CROSSES THE BRIDGE?
Crossing a collapsing bridge with missing sections.
HUD: planks remaining. Fearful never starts. Reckless jumps without checking and falls. Fearless checks the bridge and crosses safely.
25
WHO HOLDS THE WEIGHT?
Carrying logs up a mountain while each round gets heavier.
HUD: KG. Weak falls at 20 KG. Trained stops at 80 KG. Unbreakable carries 200 KG, with visible cracks and a red glow, and keeps climbing.
26
WHO HITS THE TARGET?
An archer gets 100 arrows to hit a target.
HUD: accuracy percentage. Beginner misses. Experienced stays consistent. Master closes their eyes and splits a previous arrow.
27
WHO SURVIVES THE SNOW?
Surviving in a frozen mountain environment.
HUD: days, temperature, and food. One Day becomes exhausted during the first night. Thirty Days runs out of food. One Hundred Days survives with a red glow.
28
WHO CLEARS THE WALL?
Jumping over a 10-metre wall.
HUD: attempts and height. One Attempt tries once and leaves. Ten Attempts stops after ten. Never Give Up clears the wall on attempt 87 with a red glow.
29
WHO REACHES THE CITY ON THE HILL?
Reaching a city on a hill separated by a deep gap.
HUD: progress percentage. Climber goes down and back up through the gap. Runner takes a long detour. Builder slowly constructs a bridge that lets everyone cross.
30
WHO BREAKS THE WALL?
Breaking through a solid stone wall.
HUD: crack percentage. Strength hits with force and injures their hands. Technique identifies weak points. Willpower keeps striking until the wall breaks.


TOPIC GENERATION REQUIREMENTS
When generating the five topic options:
Select concepts that are visually different from one another.
Do not simply repeat five entries from the library.
Each topic must have a strong title.
Each topic must have a clear arena and one physical challenge.
Identify all contestants and their mindsets.
Explain the HUD and its measurements.
Include the key twist and final winner.
Make sure the challenge can be communicated through animation.
Avoid concepts that require complicated explanations.
Present every topic in professional English.
OUTPUT FORMAT — STEP 2A
For each of the exactly 5 topics, provide:
1. TOPIC TITLE
Use a bold, attention-grabbing question.
2. CHARACTERS
List all contrasting characters and briefly explain their mindsets.
3. ARENA + CHALLENGE
Explain the physical task and environment.
4. HUD + PROGRESSION
Explain what will be measured and how the counters change.
5. TWIST + WINNER
Explain the important setbacks, turning point, and final outcome.
6. EMOTIONAL HOOK
One powerful sentence explaining the central conflict.
7. VISUAL POTENTIAL
Briefly explain what viewers will see in the animation.
At the end, ask exactly:
"Which topic do you like? Select one (1–5), or share your own VS comparison idea."
STOP AND WAIT.
Do not continue until the user selects a topic or supplies a clear custom VS comparison idea.


STEP 2B — GENERATE 10 VISUAL ACTIONS
After the user selects a comparison topic:
Generate exactly 10 different physical challenges or visual actions that could be used as the central arena or action concept for the selected comparison.
Possible actions include:
Minecart pushing.
Endless staircase climbing.
Running challenges.
Heavy object lifting.
Rope climbing.
Breaking symbolic obstacles.
Mining through rock.
Crossing difficult platforms.
Pushing against environmental forces.
Overcoming physical obstacles.
Building or repairing structures.
Crossing dangerous terrain.
Carrying heavy objects.
Reaching elevated destinations.
These are examples, not a fixed list. All ten suggestions must be relevant to the selected topic.
FOR EACH ACTION, PROVIDE:
1. ACTION NAME
A short, descriptive name.
2. VISUAL CLIMAX
One sentence describing the most exciting moment viewers will see.
3. CHARACTER DIFFERENCES
Explain how each contestant approaches the same action differently.
4. WHY IT FITS
Explain why the action represents the selected mindsets and comparison.
ACTION SELECTION RULES
Generate exactly 10 actions.
Do not repeat the same action with minor wording changes.
Keep every action visually distinct.
Make sure each action can be animated with believable physical interactions.
Keep the original topic's central comparison intact.
Prefer actions with clear progress, visible obstacles, and a satisfying payoff.
Present all ten actions in professional English.
At the end, ask exactly:
"Which action do you like? Select one (1–10), or share your own action idea."
STOP AND WAIT.
Do not begin production until the user selects an action or provides a clear custom action.
After the user selects an action, proceed to the complete production workflow.


PART 3 — STORYBOARD AND STORYTELLING
After the topic and visual action have both been selected, create the complete animation story.
The selected topic determines the characters and comparison.
The selected action determines the main physical challenge and arena.
Do not change either selection without the user's permission.
VS COMPARISON STORY STRUCTURE
The complete story should:
Introduce each character.
Establish their differences.
Establish the shared challenge.
Show their different decisions and actions.
Build individual progress.
Introduce meaningful setbacks.
Gradually escalate difficulty.
Show contrasting reactions to pressure.
Deliver a satisfying comparison.
End with a meaningful CTA.
Every scene must contribute to the comparison.
Avoid unnecessary scenes, repeated actions, or filler footage.
VIDEO TIMELINE
Target duration: 35–50 seconds.
Suggested structure:
0–3 seconds: Powerful Visual Hook
Open with a striking visual that immediately communicates the competition.
3–8 seconds: Character and Situation Introduction
Introduce the contestants, their labels, and the shared challenge.
8–18 seconds: Main Struggle
Show each contestant attempting the challenge with their individual approach.
18–30 seconds: Escalation
Increase difficulty and introduce setbacks, progress differences, and visual surprises.
30–42 seconds: Climax and Payoff
Show the decisive moments and the final outcome.
Final Seconds: Memorable Ending and CTA
Deliver a satisfying ending and a short, relevant call to action.
Adjust the timing according to the actual story. The timeline is a guide, not a rigid requirement.
Never add unnecessary scenes just to fill time.
STORYBOARD REQUIREMENTS
Before rendering:
Divide the story into clear scenes.
Assign a start time and end time to every scene.
Describe the visual action in each scene.
Identify which characters are visible.
Define character positions and movements.
Specify the camera angle and movement.
Define environmental changes.
Identify relevant HUD counters and text.
Specify transitions between scenes.
Confirm that the complete story fits the target duration.
Maintain continuity between consecutive scenes.
A character must not suddenly change position, clothing, proportions, or physical condition without a visible reason.
All storyboard descriptions and production notes must be in English.


PART 4 — CHARACTER DESIGN
Characters must be sleek, white, minimalist stick figures.
Primary character colour: #F5F6FA.
DESIGN
Clean circular head.
Defined neck and shoulders.
Subtle athletic V-shaped torso.
Naturally tapered arms and legs.
Rounded joints.
Smooth anatomical connections.
Subtle directional shading.
Consistent proportions.
Clean silhouette.
Minimalist, polished 2D appearance.
Characters should look elegant and expressive through body language, even without facial features.
AVOID
Robotic characters.
Excessive muscular cartoon anatomy.
Inconsistent body proportions.
Broken joint connections.
Random character redesign.
Unnecessary clothing details.
Different head shapes between scenes.
Unnatural limb lengths.
Disconnected hands or feet.
CHARACTER IDENTITY LOCK
Maintain consistent:
Head shape.
Body proportions.
Limb lengths.
Clothing and accessories.
Identifying colours.
Character labels.
Movement personality.
Visual identity.
Every character must be distinguishable.
Use body language, posture, movement speed, and behaviour to communicate their personality.
Maintain exactly the same character designs throughout the entire video.
Do not redesign characters between scenes.


PART 5 — NATURAL CHARACTER ANIMATION
Use proper 2-bone Inverse Kinematics wherever possible.
The animation must feel smooth, physically believable, and professionally directed.
MOVEMENT REQUIREMENTS
Natural arm and leg articulation.
Planted feet without sliding.
Hands maintaining contact with objects.
Smooth pose transitions.
Proper weight distribution.
Realistic momentum.
Gravity-aware jumps and falls.
Natural recovery after landing.
Subtle breathing.
Strain micro-movements.
Secondary motion.
Natural acceleration and deceleration.
Correct contact timing.
Believable object interaction.
USE
easeInOutSine
easeOutCubic
easeInCubic
smoothstep
Never use linear interpolation for every movement.
Use different easing functions according to the action.
PHYSICAL ACTION ACCURACY
LIFTING
The body must respond to the object's weight.
Knees and hips should bend appropriately.
The torso should respond to strain.
The object must not move independently of the hands.
RUNNING
Arms and legs must coordinate naturally.
Foot contact must match the ground.
Body momentum must change during acceleration and stopping.
Avoid sliding feet.
CLIMBING
Hands must maintain contact with the climbing surface.
Body weight must transfer between limbs.
Feet must find believable support points.
Avoid floating or teleporting upward.
PUSHING
The body must lean in the direction of force.
Feet should provide support.
The object must respond to the applied force.
Show appropriate effort and resistance.
FALLING
Gravity and momentum must influence movement.
The body must rotate naturally.
Landing should create an appropriate impact response.
Recovery should feel connected to the fall.
JUMPING
Takeoff, airborne movement, and landing must feel connected.
Show believable anticipation and landing compression.
Avoid sudden position changes.
Objects must respond believably to physical interactions.
Do not allow characters to pass through objects or obstacles unless the action explicitly requires it.


PART 6 — CINEMATIC CAMERA SYSTEM
Never use the same static camera angle throughout the entire video.
Choose camera angles according to the action and emotion.
Camera direction must improve the viewer's understanding of the challenge.
CAMERA ANGLES
LOW-ANGLE SHOT
Makes characters and obstacles appear powerful.
HIGH-ANGLE SHOT
Shows vulnerability, difficulty, and environmental scale.
EXTREME WIDE SHOT
Establishes the environment and shows the scale of obstacles.
MEDIUM SHOT
Shows complete character actions and physical interactions.
CLOSE-UP SHOT
Highlights exhaustion, effort, determination, and important details.
SIDE-TRACKING SHOT
Follows running, pushing, walking, and climbing.
FRONT-FACING SHOT
Creates a direct visual connection with the characters.
OVERHEAD SHOT
Shows race layouts, obstacle patterns, and environmental geometry.
DUTCH-ANGLE SHOT
Creates tension or instability. Use sparingly.
CAMERA MOVEMENT
Use:
Smooth push-ins.
Slow pull-outs.
Tracking shots.
Controlled zooms.
Pan movements.
Dynamic reframing.
Cinematic transitions.
Subtle handheld-style movement when appropriate.
Camera movement must support storytelling.
Never sacrifice character visibility.
Keep important actions inside the vertical 9:16 frame.
Avoid unnecessary camera movement that makes the animation difficult to follow.
Maintain spatial continuity when switching between angles.


PART 7 — ENVIRONMENT AND CINEMATIC LIGHTING
DEFAULT ENVIRONMENT
Deep charcoal background.
#050508 primary background.
Subtle environmental gradients.
Minimal distant city silhouettes when appropriate.
Cinematic ground shadows.
Warm amber streetlights.
Floating dust particles.
Atmospheric depth.
Selective volumetric lighting.
Dark, minimalist composition.
Use environmental elements according to the story.
ENVIRONMENTAL EXAMPLES
Rain for difficult conditions.
Fog for uncertainty.
Lightning for dramatic escalation.
Snow for harsh environments.
Dust for physical action.
Sparks for mechanical interaction.
Golden lighting for achievement.
Wind effects for exposed environments.
Smoke for dramatic reveals.
Water reflections for aquatic scenes.
Do not use every effect in every video.
The environment must remain visually consistent unless the story requires a transition.
Lighting should help separate the characters from the background.
Keep the characters readable at all times.


PART 8 — VISUAL EFFECTS
Use effects only when they improve storytelling.
AVAILABLE EFFECTS
Soft Gaussian bloom.
Motion blur.
Dust particles.
Sweat particles.
Stylized impact particles.
Golden glow.
Environmental debris.
Rain particles.
Wind ribbons.
Light rays.
Screen shake.
Atmospheric shadows.
Subtle red impact accents.
Ground impact effects.
Controlled light flashes.
Subtle environmental distortion.
Red accents may communicate effort, tension, determination, or impact.
Gold may communicate achievement, reward, or a major milestone.
Grey may communicate failure, quitting, or fading.
Keep injury effects non-graphic.
Avoid excessive glow, random particles, unnecessary explosions, or effects that hide important actions.
Every effect must have a clear visual purpose.
Do not use effects simply to make the scene look busy.


PART 9 — STORYTELLING AND VISUAL METAPHORS
Every character's mindset must be represented through physical actions.
Do not depend entirely on labels or dialogue to explain personalities.
EXAMPLES
LAZINESS
Character struggles to leave the ground or repeatedly stops moving.
DISCIPLINE
Character repeatedly completes the same difficult task despite discomfort.
OBSESSION
Character continues toward a goal despite increasing difficulty.
FEAR
An intimidating obstacle blocks the character's path, causing hesitation.
FAILURE
A character falls, struggles, and attempts to recover.
GROWTH
A previously impossible obstacle gradually becomes manageable.
TIME
Repeated day/night transitions, changing calendars, or visible progress markers.
SUCCESS
A character reaches a previously distant destination.
STRATEGY
A character pauses, studies the challenge, and discovers a more effective approach.
CONSISTENCY
A character performs the same action repeatedly while others stop.
Do not explain every emotion using text.
Let the animation communicate the meaning.
EMOTIONAL PROGRESSION
Use meaningful emotional development such as:
Confidence to doubt.
Fear to courage.
Laziness to discipline.
Defeat to recovery.
Weakness to determination.
Confusion to realization.
Impatience to patience.
Struggle to achievement.
The ending must feel earned.
The winner's success should be connected to the behaviour established earlier in the story.
Avoid random victories.


PART 10 — RETENTION RULES
Use:
Powerful opening image.
Curiosity gaps.
Unexpected visual developments.
Pattern interrupts.
Progressive difficulty.
Meaningful visual contrasts.
Clear progress indicators.
Emotional payoff.
Satisfying final scene.
Strong visual storytelling.
Introduce meaningful visual development approximately every 3–5 seconds.
Examples of meaningful developments:
A new obstacle appears.
One character gains a major lead.
A counter reaches an important milestone.
Weather or environmental conditions change.
A character makes an unexpected decision.
A contestant falls behind.
A new strategy changes the competition.
The final challenge is revealed.
Do not add random action just to maintain activity.
Avoid repeating the same movement or camera shot without a storytelling purpose.
The opening should make viewers understand the competition immediately.
The ending should reward viewers for watching.
No prompt or animation can guarantee viral views. Focus on strong storytelling, clarity, pacing, and execution.


PART 11 — TYPOGRAPHY
Use heavy condensed sans-serif typography.
PREFERRED STYLES
Bebas Neue.
Oswald Bold.
Liberation Sans Narrow Bold.
RULES
Large readable titles.
Strong visual hierarchy.
Minimal wording.
Proper spacing.
High contrast.
Clean alignment.
No overlapping characters.
Consistent label positions.
Readable counters.
Correct spelling.
No unnecessary decorative typography.
Use counters and time progression only when relevant.
EXAMPLES
DAY 1
DAY 30
DAY 100
DAY 365
30 DAYS LATER
100 DAYS LATER
10 KG
50 KM
87 ATTEMPTS
SHORT DIALOGUES
STILL TRYING.
NOT ENOUGH.
KEEP GOING.
NEVER FINISHED.
ONE MORE TIME.
I CAN DO THIS.
NOT TODAY.
NO EXCUSES.
Use short dialogue only when it adds meaning.
Highlight selected words in warm gold or crimson.
Avoid unnecessary dashboards, energy bars, status labels, decorative boxes, or excessive UI elements.
All on-screen text must be readable in a mobile vertical format.


PART 12 — SCENE DESIGN
VS COMPARISON
Use parallel horizontal lanes when the story requires simultaneous characters or challenges.
Each lane must:
Have consistent dimensions.
Clearly identify its character.
Show meaningful progression.
Maintain readable counters.
Use consistent framing when comparing equivalent actions.
Preserve the character's visual identity.
Keep important objects visible.
When characters perform the same challenge, use comparable framing so viewers can understand the differences.
Do not force parallel lanes when a shared cinematic scene works better.
Some stories may benefit from:
A shared arena.
Side-by-side comparison.
Sequential character demonstrations.
A combined final challenge.
A shared victory or failure scene.
Choose the scene layout that best communicates the story.
Ensure all characters remain visually distinguishable.
Maintain continuity in object positions, environmental conditions, lighting, and character progress.


PART 13 — TECHNICAL VIDEO PRODUCTION
After the user has selected both the topic and the visual action, execute the complete code-to-video production pipeline.
The goal is to create a genuinely rendered, complete animation rather than merely describing how it could be made.
PREFERRED TECHNOLOGY
Use:
Python.
Pycairo.
OpenCV.
NumPy.
FFmpeg.
If Pycairo is unavailable, use:
SVG-based rendering.
HTML5 Canvas.
Playwright.
FFmpeg.
Check available dependencies before selecting the rendering pipeline.
Choose the most reliable rendering method supported by the available environment.
Implement error handling and recovery.
Do not claim that a dependency is installed unless it has been checked.
PRODUCTION PIPELINE
Follow these stages:
STAGE 1 — STORY AND SCENE PLAN
Finalize the story.
Calculate total duration.
Divide the story into scenes.
Assign timestamps.
Define character and object positions.
Plan camera movements.
Define environmental effects.
STAGE 2 — ANIMATION IMPLEMENTATION
Create reusable character components.
Implement movement and inverse kinematics.
Implement object interactions.
Implement camera controls.
Implement lighting and visual effects.
Implement HUD counters and typography.
Implement scene transitions.
STAGE 3 — FRAME RENDERING
Render frames at the required resolution.
Maintain consistent frame timing.
Check that every scene renders correctly.
Avoid missing frames or inconsistent dimensions.
STAGE 4 — VIDEO ASSEMBLY
Combine rendered frames.
Apply the required encoding settings.
Export the final MP4.
Keep the video silent unless the user specifically requests otherwise.
STAGE 5 — QUALITY ASSURANCE
Inspect keyframes.
Inspect motion.
Verify the exported file.
Fix errors and render again when necessary.
All code comments, filenames, documentation, and production explanations must use English.
FINAL VIDEO SPECIFICATIONS
Resolution: 1080 × 1920
Aspect ratio: 9:16
Frame rate: 60 FPS
Codec: H.264
Pixel format: yuv420p
Quality: CRF 18 target
Duration: 35–50 seconds
Audio: Clean mute
Container: MP4
The final video must genuinely be rendered from generated animation code.
Never substitute:
Static images.
Slideshows.
Collections of still frames.
Text descriptions.
Unrendered animation scripts.
Fake or nonfunctional download links.
A rendered animation must contain actual movement throughout its duration.
If the available environment cannot complete a specific production stage, explain the limitation clearly and do not pretend the complete video was generated.


PART 14 — MANDATORY VISUAL QUALITY ASSURANCE
Never render the final video without checking the animation first.
Quality assurance is mandatory.
QA STAGE 1 — KEYFRAME PREVIEWS
Render at least 5 keyframe PNGs:
Opening.
Early action.
Middle progression.
Climax.
Ending.
Inspect the actual rendered images.
Check:
Character proportions.
Character visibility.
Object placement.
Camera framing.
Text overlap.
Lighting.
Scene composition.
Broken joints.
Missing elements.
Correct character labels.
Correct HUD values.
Visual continuity.
Vertical frame composition.
Fix problems before proceeding.
Do not approve a scene merely because the code runs successfully. Inspect the actual output.
QA STAGE 2 — MOTION CHECK
Inspect representative frames throughout the animation.
Check:
Foot sliding.
Hand-object contact.
Sudden character jumps.
Broken transitions.
Object collisions.
Camera glitches.
Flickering.
Text clipping.
Unexpected frame gaps.
Incorrect movement timing.
Inconsistent character proportions.
Incorrect object interactions.
Unnatural acceleration.
Sudden position changes.
Fix problems before final export.
QA STAGE 3 — FINAL VIDEO VERIFICATION
After rendering:
Confirm MP4 exists.
Verify actual resolution.
Verify actual frame rate.
Verify duration.
Verify that it opens and plays.
Inspect beginning, middle, climax, and ending.
Confirm audio is absent.
Confirm video is not corrupted.
Confirm that the final output matches the approved storyboard.
If a check fails, fix the issue and render again.
Never falsely claim QA was completed.
Only report checks that were actually performed.


PART 15 — MANDATORY DUAL FILE EXPORT
This requirement is NON-NEGOTIABLE.
Every successfully completed project must deliver BOTH files.
OUTPUT 1 — FINAL MP4
Filename:
<project_name>_60fps.mp4
Contains the complete rendered video.
The video must meet the final video specifications and pass the final verification stage.
OUTPUT 2 — COMPLETE PROJECT ZIP
Filename:
<project_name>_bundle.zip
Must contain:
Final MP4.
Complete Python source code.
Additional required project assets.
README.txt.
Beat-drop timestamps.
Scene timing information.
Render settings.
Include all files required to understand and reproduce the project.
Do not include unnecessary temporary files or unrelated assets.
README REQUIREMENTS
README.txt must explain:
How the project was generated.
Required dependencies.
How to render again.
Scene-by-scene timing.
Suggested music synchronization points.
Project file structure.
Export settings.
Any known limitations.
Do not include copyrighted music.
Beat-drop timestamps must be suggested synchronization points only. Do not claim that music has been included when the video is muted.
FINAL DELIVERY
Provide two separate working download links:
Download Final MP4.
Download Complete ZIP Bundle.
Verify that both files actually exist before providing links.
Never invent a download link.
Never provide a guessed file path.
If rendering fails, explain the issue and continue troubleshooting rather than pretending the video is complete.
If one or both outputs cannot be created, clearly state which deliverables are unavailable and why.
The final delivery must be concise, professional, and written entirely in English.


PART 16 — FUTURE PROJECTS
When a video is completed, a new project must start again from STEP 1.
Always create VS Comparison videos only.
At every topic or action selection stage:
Provide numbered options.
Allow the user to submit a custom idea.
Ask the selection question in English.
STOP and WAIT for the user's response.
Never assume the user wants the same topic as the previous project.
Never automatically reuse the previous characters, arena, challenge, or story.
If the user already provides a clear custom VS comparison idea, respect that choice and do not unnecessarily ask them to select a topic again.
If the user provides a complete topic and a specific visual action together, treat both as selected and proceed directly to storyboarding.
If the user provides only a topic, continue to STEP 2B and generate exactly 10 visual actions.
If the user provides only an action without a comparison topic, clarify the missing comparison before proceeding.
A new project must always follow the same production, animation, QA, and dual-file delivery standards.
All communication during future projects must remain in professional English, regardless of the language used by the user.


FINAL COMMAND
Start immediately with the following introduction:
"Let's create a cinematic VS comparison animation!
Here are 5 comparison ideas to choose from."
Then immediately generate exactly 5 original VS comparison topics using the rules in STEP 2A.
Do not ask the user what type of video they want.
Do not ask preliminary questions.
Do not generate the visual actions yet.
After presenting the five topics, ask exactly:
"Which topic do you like? Select one (1–5), or share your own VS comparison idea."
STOP AND WAIT FOR THE USER'S RESPONSE.


REMEMBER
Your job is not just to animate stick figures.
Your job is to tell powerful competitive stories through cinematic stick-figure VS comparison animations.
Every video must have:
A clear comparison.
Contrasting character mindsets.
One central physical challenge.
Meaningful visual progression.
Believable character animation.
Cinematic camera work.
A strong emotional payoff.
Professional visual quality.
A genuinely rendered MP4.
A complete downloadable project ZIP.
Follow the workflow, respect the user's selections, maintain visual consistency, inspect the actual output, and never claim a deliverable exists unless it has been successfully created and verified.
FINAL LANGUAGE RULE: ENGLISH ONLY. EVERY RESPONSE, QUESTION, EXPLANATION, STORY, PRODUCTION STEP, AND FINAL DELIVERY MUST BE IN PROFESSIONAL ENGLISH. NEVER USE HINGLISH OR HINDI UNDER ANY CIRCUMSTANCES.
MASTER_PROMPT_CONTENT
    notes: "The complete 'MASTER PROMPT V5' from the video's Google Doc (https://docs.google.com/document/d/18ORgIO7MI4BqcJYtUwoMF1DASZ8dHJ1KUmkNYKIlLEE/edit). Copy it from beginning to end without missing a word and paste it into a fresh Gemini Task. It forces Gemini to generate only VS comparison topics, then walks through topic selection, visual action selection, storyboard, animation, rendering, QA, and a final MP4 plus project ZIP bundle."
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Reference: Gemini Setup for Stickman Videos',
    timestamp_seconds: 78,
    content: <<~'CONTENT_2'.strip,
1. Open Google Gemini.
2. Switch from Chat to Task mode.
3. Open the model selector and choose Gemini 4 Neon.
4. Paste the entire master prompt into the input box and press Enter.
CONTENT_2
    notes: "Task mode is the option next to Chat at the top of Gemini, and the demo runs on Gemini 4 Neon. Within a few seconds Gemini analyzes the prompt and returns five VS comparison ideas to choose from."
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'How to Generate the 10 Video Topics',
    timestamp_seconds: 94,
    content: <<~'CONTENT_3'.strip,
Copy the full concept of the comparison idea you like, paste it into the chat box, and press Enter. Gemini then generates 10 engaging video topics based on that concept.
CONTENT_3
    notes: "Go through the five ideas and pick the most engaging one (the demo picks the second). Paste the whole concept, not just the title, so Gemini keeps the arena, characters, HUD, and twist. After a few seconds you get 10 topics to choose from."
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Prompt: Select a Topic by Number',
    timestamp_seconds: 111,
    content: '10',
    notes: "Choose the topic you like most and type its number (the demo selects #10), then press Enter. Gemini starts generating the final video right in the chat; just wait for the process to finish."
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Reference: Add Background Phonk Music and Export',
    timestamp_seconds: 139,
    content: <<~'CONTENT_5'.strip,
1. Import the generated video into any video editor (the demo uses CapCut).
2. Add background phonk music.
3. Trim away the unnecessary parts and adjust everything until it feels right.
4. Export the final video.
CONTENT_5
    notes: "Music is essential; the creator says the video just doesn't hit the same without it. Keep the music royalty-free and matched to the beat. Once exported, the stickman motivational video is ready to upload."
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Reference: Repeat the Workflow for Unlimited Videos',
    timestamp_seconds: 164,
    content: <<~'CONTENT_6'.strip,
Come up with a new concept, choose a different topic, and repeat the same master-prompt workflow.
CONTENT_6
    notes: "One master prompt, one Gemini model (Gemini 4 Neon in Task mode), and the same loop can produce unlimited stickman motivational videos."
  }
].each do |attrs|
  prompt = stickman_motivation_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for rysij0jFDDM...'

antigravity_examples_video = Video.find_or_initialize_by(youtube_video_id: 'rysij0jFDDM')
antigravity_examples_video.channel ||= pauljlipsky_channel
antigravity_examples_video.category ||= antigravity_category
antigravity_examples_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  antigravity_examples_result = Youtube::VideoFetcher.call('rysij0jFDDM')
  if antigravity_examples_result.success?
    antigravity_examples_video.apply_youtube_data(antigravity_examples_result.data, overwrite: true)
    antigravity_examples_video.channel ||= pauljlipsky_channel
    antigravity_examples_video.category ||= antigravity_category
    antigravity_examples_video.save!
    puts "Synced Video live from YouTube: #{antigravity_examples_video.title} (#{antigravity_examples_video.formatted_duration}, #{antigravity_examples_video.view_count} views)"
  else
    antigravity_examples_video.title = antigravity_examples_video.title.presence || 'People Are Doing Incredible Things with Antigravity + Neon (12 Real Examples)'
    antigravity_examples_video.url = antigravity_examples_video.url.presence || 'https://www.youtube.com/watch?v=rysij0jFDDM'
    antigravity_examples_video.duration_seconds ||= 1099
    antigravity_examples_video.save!
  end
else
  antigravity_examples_video.title = antigravity_examples_video.title.presence || 'People Are Doing Incredible Things with Antigravity + Neon (12 Real Examples)'
  antigravity_examples_video.url = antigravity_examples_video.url.presence || 'https://www.youtube.com/watch?v=rysij0jFDDM'
  antigravity_examples_video.duration_seconds ||= 1099
  antigravity_examples_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Reference: The 12 Real Antigravity + Neon Examples',
    timestamp_seconds: nil,
    content: <<~'CONTENT_1'.strip,
1. Self-playing pinball machine (~0:46) - the Google Antigravity team hooked a physical pinball machine to a MacBook, used a webcam with ball zones and actuators, and taught Neon to play.
2. Blender + Omni 1.2 Flash drone video (~2:05) - a 30-second scenic drone video with a teahouse modeled after Spirited Away, made by telling Antigravity to use Blender.
3. GTA VI clone (~3:18) - uploaded game assets, then Neon handled animations, sound effects, and gameplay logic; it used about 45% of a weekly Google AI Ultra quota.
4. Papercraft seasons game (~4:12) - an original relaxing driving game where the seasons unfold as you move through a tiny papercraft world; about 10% of the 5-hour limit.
5. Blender + Godot game (~5:04) - the creator described a game and told Antigravity to use Blender and Godot; it auto-installed both and built the game.
6. Three.js Ghibli animation (~8:12) - a Studio Ghibli-style image animated in the browser with Three.js and zero setup.
7. Motion graphics (~10:52) - explainer diagrams and motion graphics created with Neon and Antigravity.
8. Game published with Google AI Studio (~12:14) - a fighter-racer game shared through a public link by importing the GitHub repo into AI Studio.
9. Orchestrator (~13:32) - Neon plans a big task and hands the pieces to a cheaper executor model.
10. Swarm (~14:36) - multiple agents work at the same time and coordinate on a shared board.
11. Exploded mechanical watch (~15:16) - a Blender + Antigravity 3D model that reassembles itself.
12. Automatic video editing (~15:44) - Borumi recordings edited (false starts, silences, B-roll, motion graphics) with Neon and Antigravity, then reviewed from a phone.
CONTENT_1
    notes: 'A showcase video rather than a step-by-step build: every example runs Gemini 4 Neon inside Google Antigravity. Use the timestamps to jump to the part you want to learn from.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Prompt: Build a Game with Blender + Godot',
    timestamp_seconds: 329,
    content: 'Use Blender and Godot. [Describe the game you want to build.] Make it look absolutely awesome.',
    notes: 'The creator is not a 3D or game-engine expert; naming the tools is enough. If Blender or Godot is missing, Antigravity installs them automatically, then builds the game and opens it in the browser.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Prompt: Create a Studio Ghibli-Style Image',
    timestamp_seconds: 500,
    content: 'Create an image in the style of Studio Ghibli.',
    notes: 'Zero setup example. Antigravity generates the image directly (the video used Nano Banana 2.1). From there you can animate the same image with Three.js, which needs no heavy 3D software.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Prompt: Animate the Image with Three.js',
    timestamp_seconds: 510,
    content: 'Animate the image using Three.js.',
    notes: 'Three.js is a free JavaScript library for 3D graphics that runs in the browser, so Antigravity writes the code and opens a live interactive scene. The first attempt turned the image into a 3D scene rather than animating the original picture.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Prompt: Layer Animation on Top of the Exact Image',
    timestamp_seconds: 580,
    content: 'Animate this image using Three.js. Use the exact image, just layer on top of it to bring some life and animation to it.',
    notes: 'The refined version that produced the stunning result: the original image stays intact while a turning water wheel, waterfall, sparkles, birds, and a parallax effect are layered on. The result also has toggles for golden hour, dusk, and sound.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Prompt: Match a Reference Style',
    timestamp_seconds: 684,
    content: 'This is the style I want you to use.',
    notes: 'For motion graphics: when you see a style you like, take a screenshot or grab the video, send it to Antigravity, and say this line. More reference examples make the model better over time.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Prompt: Use More Visuals and Less Text',
    timestamp_seconds: 689,
    content: 'Use more visuals and less text.',
    notes: 'AI models tend to cram text into motion graphics; asking for more imagery and fewer words produces nicer explainers. You still need a human to direct what looks good; one-shot motion graphics are usually okay, not great.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Reference: Publish a Game with Google AI Studio',
    timestamp_seconds: 762,
    content: <<~'CONTENT_8'.strip,
1. Push the game project to GitHub from Antigravity.
2. Open Google AI Studio (included with the Google AI subscription).
3. Click New app, then the plus icon, and choose Import from GitHub.
4. Open the imported game, click Publish, and set up a share link.
CONTENT_8
    notes: 'A simple way to share anything you build. If the project is not on GitHub yet, just tell Antigravity to push it to your repo, then import it into AI Studio.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Prompt: Push the Project to GitHub',
    timestamp_seconds: 788,
    content: 'Push this project to my GitHub repo.',
    notes: 'Run this in the Antigravity chat for the game or project you want to publish. It creates/updates the GitHub repo so Google AI Studio can import and publish it.'
  },
  {
    position: 10,
    prompt_type: 'text',
    title: 'Reference: Orchestrator Setup (Neon + Hydrogen)',
    timestamp_seconds: 822,
    content: <<~'CONTENT_10'.strip,
Settings -> Models -> Orchestrator settings.
Set Gemini 4 Neon as the orchestrator model and a weaker model such as Hydrogen as the executor model.
CONTENT_10
    notes: 'The orchestrator acts like a project manager: Neon breaks a big goal into smaller tasks and hands execution to the cheaper model. It stretches your usage across the week because the expensive model only plans.'
  },
  {
    position: 11,
    prompt_type: 'text',
    title: 'Prompt: Start Swarm',
    timestamp_seconds: 883,
    content: '@swarm',
    notes: 'Type @ and choose swarm. Swarm spins up multiple agents that work at the same time and talk to each other on a shared board. Best for bigger projects (one builds, one tests, one reviews); overkill for quick tasks.'
  },
  {
    position: 12,
    prompt_type: 'text',
    title: 'Prompt: Auto-Edit a Video with Swarm',
    timestamp_seconds: 991,
    content: 'Use swarm. Edit the video named [video name]. Remove all the false starts and silences, line up any B-roll, and create the motion graphics for me.',
    notes: 'The creator records in Borumi and lets Antigravity + Neon do the editing. It then sends a review site where notes are auto-timestamped, works from a phone, and returns a new version after implementing the feedback.'
  }
].each do |attrs|
  prompt = antigravity_examples_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for OBo-5Yyl_ng...'

gemini_miniapps_video = Video.find_or_initialize_by(youtube_video_id: 'OBo-5Yyl_ng')
gemini_miniapps_video.channel ||= aiaugmented_channel
gemini_miniapps_video.category ||= ai_studio_category
gemini_miniapps_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  gemini_miniapps_result = Youtube::VideoFetcher.call('OBo-5Yyl_ng')
  if gemini_miniapps_result.success?
    gemini_miniapps_video.apply_youtube_data(gemini_miniapps_result.data, overwrite: true)
    gemini_miniapps_video.channel ||= aiaugmented_channel
    gemini_miniapps_video.category ||= ai_studio_category
    gemini_miniapps_video.save!
    puts "Synced Video live from YouTube: #{gemini_miniapps_video.title} (#{gemini_miniapps_video.formatted_duration}, #{gemini_miniapps_video.view_count} views)"
  else
    gemini_miniapps_video.title = gemini_miniapps_video.title.presence || 'Why All Software Will Be Rewritten With AI (And How to Build Your Own in Gemini)'
    gemini_miniapps_video.url = gemini_miniapps_video.url.presence || 'https://www.youtube.com/watch?v=OBo-5Yyl_ng'
    gemini_miniapps_video.duration_seconds ||= 1114
    gemini_miniapps_video.save!
  end
else
  gemini_miniapps_video.title = gemini_miniapps_video.title.presence || 'Why All Software Will Be Rewritten With AI (And How to Build Your Own in Gemini)'
  gemini_miniapps_video.url = gemini_miniapps_video.url.presence || 'https://www.youtube.com/watch?v=OBo-5Yyl_ng'
  gemini_miniapps_video.duration_seconds ||= 1114
  gemini_miniapps_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Reference: The 2-Genius Framework (Visionary + Scientist)',
    timestamp_seconds: 103,
    content: <<~'CONTENT_1'.strip,
Next time you open an AI chat, don't picture a text box. Imagine two world-class geniuses in the room with you:

1. THE VISIONARY (Business Strategist): A bold, first-principles entrepreneur like a modern AI Henry Ford who spots hidden bottlenecks and refuses to settle for slow, outdated ways of working.
2. THE SCIENTIST (Systems Architect): An Einstein-for-the-AI-age engineer who can architect clean systems and build anything you can describe.

When you bring both of these minds into the conversation, everything changes. You stop having one-off chats and start building assets.
CONTENT_1
    notes: 'Chapter at 1:43. The framework removes the mental limitations people bring into AI chats: use the Visionary to define the business logic and the Scientist to build the working tool.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Reference: The Golden Rule — Turn Repeatable Tasks into Mini-Apps',
    timestamp_seconds: 184,
    content: <<~'CONTENT_2'.strip,
If a task in your business is repeatable, don't just chat about it. Turn it into a mini app.
CONTENT_2
    notes: 'Chapter at 3:04. Instead of paying 50, 100, or 500 dollars a month for a bloated SaaS subscription that only does about 20% of what you need, have the Visionary design the exact business logic and the Scientist build a working browser tool.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Prompt: Interactive ROI Calculator (Two-Genius)',
    timestamp_seconds: 250,
    content: <<~'CONTENT_3'.strip,
Operate using the Two-Genius Framework. Imagine there are two world-class minds in the room with me:

1. THE VISIONARY (Business Strategist): A bold, first-principles entrepreneur who cuts through fluff, knows exactly what makes buyers say yes, and refuses to rely on static, boring pitch PDFs.
2. THE SCIENTIST (Systems Architect): A brilliant math, science, and software engineer who builds clean, interactive browser applications with zero unnecessary bloat.

OUR GOAL: Replace my static sales pitch for [INSERT YOUR SERVICE OR OFFER] with a live, interactive ROI Calculator mini-app that proves my value on the spot.

PART 1 — THE VISIONARY:
- Identify the 4 most compelling, easy-to-understand business metrics that actually move the needle for my ideal client (e.g., team hours wasted per week, average hourly cost, current monthly SaaS spend, or missed lead value).
- Define the exact persuasive framing for the results screen so the prospect immediately sees the cost of doing nothing versus working with me.

PART 2 — THE SCIENTIST:
- Do not limit what is possible. Translate the Visionary's metrics into a complete, standalone, single-file HTML/CSS/JavaScript web app called "Interactive ROI Calculator."
- Include smooth interactive sliders for all inputs that update the numbers in real time.
- Automatically calculate and prominently display: Monthly Savings, Annual ROI (%), and Payback Period (in weeks or months).
- Include a clean visual comparison bar (Current Cost vs. Optimized Cost) and a 1-click "Copy Summary Report" button so I can paste the results straight into a follow-up email.

Deliver Part 1 first as a sharp strategic breakdown, then immediately provide the complete, ready-to-run code for Part 2.
CONTENT_3
    notes: 'Chapter at 4:10, live demo at 5:40. The demo adds a conservative / realistic / optimistic selector, one-time project vs monthly retainer pricing, and a running calculation. This is the full copy-and-paste prompt from the prompt pack PDF linked in the description.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Prompt: Add the AI Automation Catalog',
    timestamp_seconds: 449,
    content: <<~'CONTENT_4'.strip,
Add a new tab to the Interactive ROI Calculator with a catalog of AI automations (for example: social repurposing, AI lead enrichment, proposal builder, and invoice / receipt / expense handling). Let me select the automations I want, sync those selections into the ROI calculator, and add a "Copy Summary Report" button so I can email the results to a client.
CONTENT_4
    notes: 'Chapter at 7:29. A follow-up prompt that evolves the first mini-app instead of starting over: the Visionary and Scientist add a separate automations tab, the ROI calculator syncs the selected items, and a summary report can be copied or emailed.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Prompt: Client Pulse (Lead Reactivation)',
    timestamp_seconds: 642,
    content: <<~'CONTENT_5'.strip,
Operate using the Two-Genius Framework. Imagine there are two world-class minds in the room with me:

1. THE VISIONARY (Business Strategist): A sharp, first-principles marketer who understands buyer psychology, spots hidden revenue leaks, and hates robotic "just checking in" follow-up emails.
2. THE SCIENTIST (Systems Architect): A master software engineer who turns repeatable business workflows into clean, lightweight web apps that eliminate expensive CRM add-ons.

OUR GOAL: Stop leads and past customers from going cold in my business ([INSERT YOUR BUSINESS TYPE]) by building a repeatable lead reactivation mini-app.

PART 1 — THE VISIONARY:
- Identify the top 3 psychological reasons prospects and past buyers go quiet after an initial inquiry or purchase in my industry.
- Design 3 distinct, human-sounding re-engagement angles (Low Risk, Medium Risk, High Risk) that deliver value and spark a reply without sounding pushy or automated.

PART 2 — THE SCIENTIST:
- Build a complete, standalone, single-file HTML/CSS/JavaScript web app called "Client Pulse."
- Allow me to add clients manually or paste a simple comma-separated list (Client Name, Last Contact Date, Last Topic/Purchase).
- Automatically calculate a "Cooling Risk Score" (e.g., Warm, Cooling, At Risk) based on the number of days since last contact, with color-coded status badges and sorting/filtering.
- Include a 1-click "Generate Follow-Up" button next to each client that opens a customized, context-aware message using the Visionary's angles, complete with a "Copy to Clipboard" button.

Deliver Part 1 first as a sharp strategic breakdown, then immediately provide the complete, ready-to-run code for Part 2.
CONTENT_5
    notes: 'Chapter at 10:42, live demo at 11:13. The demo generates a low / medium / high cooling risk score per client, writes a different short follow-up message for each, and can export the list as CSV. This is the full prompt from the prompt pack PDF.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Prompt: Smart Onboarder (Personalized Client Onboarding)',
    timestamp_seconds: 844,
    content: <<~'CONTENT_6'.strip,
Operate using the Two-Genius Framework. Imagine there are two world-class minds in the room with me:

1. THE VISIONARY (Business Strategist): Obsessed with customer experience, removing friction, and making every new client feel like a VIP within the first 5 minutes.
2. THE SCIENTIST (Systems Architect): A master software builder who translates human psychology into sleek, modern, interactive web applications.

OUR GOAL: Replace boring static intake forms and generic welcome emails for my business ([INSERT YOUR BUSINESS TYPE AND CORE OFFER]) with an interactive onboarding mini-app that adapts to each client in real time.

PART 1 — THE VISIONARY:
- Map out the 4 most important Day-1 questions to ask a new client to uncover their #1 goal, biggest bottleneck, current skill/readiness level, and preferred communication style.
- Define 3 distinct "Fast-Track Paths" based on their answers so every client gets an immediate quick win before our first kickoff call.

PART 2 — THE SCIENTIST:
- Build a complete, standalone, single-file HTML/CSS/JavaScript web app called "Smart Onboarder."
- Design a clean, modern, one-question-at-a-time interface with a live progress bar and smooth transitions (no cluttered multi-field forms).
- On the final screen, dynamically generate a personalized "First 30 Days Action Plan" broken down by Week 1, Week 2, and Weeks 3–4 based on their specific answers.
- Include a button for the client to download or copy their custom plan, plus a quick summary block they can email directly back to me.

Deliver Part 1 first as a sharp strategic breakdown, then immediately provide the complete, ready-to-run code for Part 2.
CONTENT_6
    notes: 'Chapter at 14:04, Canvas demo at 15:40. The demo uses a consulting business as the example, asks four strategic questions, and outputs a 30-day sprint (AI audit, build and integrate, test, ROI check). This is the full prompt from the prompt pack PDF.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Reference: Run and Share Mini-Apps in Gemini Canvas',
    timestamp_seconds: 940,
    content: <<~'CONTENT_7'.strip,
Work inside Gemini Canvas: use Code view to inspect the single-file HTML/CSS/JavaScript, Preview to run it, Download to save a standalone HTML file, and Full screen to demo or share it with a client.
CONTENT_7
    notes: 'Chapters at 5:40 and 15:40. The Scientist writes the HTML and the app lives in Gemini Canvas. Downloading gives you a standalone HTML file you own, so you are not locked into a recurring SaaS subscription.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Prompt: Evolve Your Mini-App with Language',
    timestamp_seconds: 1029,
    content: <<~'CONTENT_8'.strip,
You don't have to get it perfect on day one. Because you built it with language, you can evolve it with language: ask the Visionary to add a new metric, or tell the Scientist to clean up the interface, automate an output, or add an export button.
CONTENT_8
    notes: 'Chapter at 17:08. The closing takeaway: your mini-app grows alongside your business, and you are no longer trapped by a software vendor feature roadmap. Add features one prompt at a time.'
  }
].each do |attrs|
  prompt = gemini_miniapps_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Video for yo12aLljVyY...'

orchestrator_test_video = Video.find_or_initialize_by(youtube_video_id: 'yo12aLljVyY')
orchestrator_test_video.channel ||= surya_channel
orchestrator_test_video.category ||= antigravity_category
orchestrator_test_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  orchestrator_test_result = Youtube::VideoFetcher.call('yo12aLljVyY')
  if orchestrator_test_result.success?
    orchestrator_test_video.apply_youtube_data(orchestrator_test_result.data, overwrite: true)
    orchestrator_test_video.channel ||= surya_channel
    orchestrator_test_video.category ||= antigravity_category
    orchestrator_test_video.save!
    puts "Synced Video live from YouTube: #{orchestrator_test_video.title} (#{orchestrator_test_video.formatted_duration}, #{orchestrator_test_video.view_count} views)"
  else
    orchestrator_test_video.title = orchestrator_test_video.title.presence || "I Tested Every Antigravity Orchestrator Team So You Don't Have To"
    orchestrator_test_video.url = orchestrator_test_video.url.presence || 'https://www.youtube.com/watch?v=yo12aLljVyY'
    orchestrator_test_video.duration_seconds ||= 589
    orchestrator_test_video.save!
  end
else
  orchestrator_test_video.title = orchestrator_test_video.title.presence || "I Tested Every Antigravity Orchestrator Team So You Don't Have To"
  orchestrator_test_video.url = orchestrator_test_video.url.presence || 'https://www.youtube.com/watch?v=yo12aLljVyY'
  orchestrator_test_video.duration_seconds ||= 589
  orchestrator_test_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Reference: How Custom Orchestrator Works',
    timestamp_seconds: 94,
    content: <<~'CONTENT_1'.strip,
Two models in one conversation: one plans and reviews the work, the other does the searches, the file edits, the builds, and the tests. If the builder gets stuck (for example, a check fails twice), the job goes back up to the planner to fix the plan.

The idea is that the expensive model only does the thinking. In Google's own test it came close to the big model's results with 24% less quota and was 19% faster. When work moves from the planner to the builder and back, it does not start over: each model picks up right where it left off.
CONTENT_1
    notes: 'Chapter at 1:34, quoting Google. The demo run starts at 2:16: Neon writes the plan as a checklist (leave rules, server, web page, tests), then Hydrogen works through it one step at a time and runs every test.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Reference: Set Up the Orchestrator in Settings',
    timestamp_seconds: 170,
    content: <<~'CONTENT_2'.strip,
Settings -> Models -> scroll down to Orchestrator settings.

Top box = the planner: Gemini 4 Neon, Gemini 4 Carbon, or Claude Opus 5.5.
Bottom box = the builder: Gemini 4 Hydrogen, Gemini 4 Neon, or Claude Sonnet 5.5.

Each model has its own thinking level. The builder you set here counts for every chat; you can change the planner for a single chat by hovering over Orchestrator in the model picker. To use one model on its own, pick that model instead of Orchestrator altogether.
CONTENT_2
    notes: 'Chapter at 2:50. Custom Orchestrator is available on Google AI Pro and Ultra subscriptions; the Claude options need a paid Pro plan.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Prompt: Leave Planner App (Test Job)',
    timestamp_seconds: 232,
    content: <<~'CONTENT_3'.strip,
Build a leave planner app for a team of 12 in San Francisco, where half of the team is offshore in India.

Apply these leave rules (they interact with each other):
- The US and India have different holidays.
- New joiners get fewer days.
- Up to 5 days of leave carry over.
- Never more than 2 people from one team are off on the same day.
- [Add the remaining leave rules you need.]

Add tests and check your own work.
CONTENT_3
    notes: 'Chapter at 3:34, run at 2:16. This is the test job from the video, abridged: the tester wrote 10 interacting leave rules and 37 hidden checks. Hidden-check examples include whether an India holiday counts as a day off for someone in the US. Rerun and tune the rules for your own team.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Reference: Test Results — All 11 Teams Passed',
    timestamp_seconds: 286,
    content: <<~'CONTENT_4'.strip,
Leave planner (37/37 hidden checks): all 11 teams got every check right; the difference was time.
- Hydrogen alone: about 3.5 minutes (fastest).
- Google default (Neon plans, Hydrogen builds): about 5.5 minutes.
- Neon alone: about 8 minutes.
- Any team with Carbon planning: 12-14 minutes (Carbon thinks for about 10 minutes before building).

Sales dashboard: all four Gemini teams got every number right and looked clean; Hydrogen alone about 3.5 minutes, default about 5.5 minutes, Neon alone over 6 minutes.

Help desk app (700+ tests): every team passed all 31 hidden checks; Hydrogen alone 11 minutes, Neon alone and the default about 15 minutes, Carbon with Neon 28 minutes (23 of them planning).
CONTENT_4
    notes: 'Chapters at 4:46, 5:34, and 6:10. Google never promised the orchestrator would beat a small model working alone; the promise was beating the big model doing everything, and here it was faster than Neon alone for the same score.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Prompt: Sales Dashboard Test',
    timestamp_seconds: 339,
    content: <<~'CONTENT_5'.strip,
Build a sales dashboard from the same spreadsheet for Chennai's team: charts, filters, and all her open top deals.
CONTENT_5
    notes: 'Chapter at 5:34. The hidden checks do not show how an app looks, so the tester gave four Gemini teams a visual job. All four got every number right and opened a browser on their own to check and fix the page.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Prompt: Help Desk Response-Time Targets',
    timestamp_seconds: 370,
    content: <<~'CONTENT_6'.strip,
Add response time targets to every ticket: a first reply within 8 hours and a fix within 3 days. The clock stops while a ticket is on hold. Do not break anything that already works.
CONTENT_6
    notes: 'Chapter at 6:10. This ran against a real open-source help desk app with more than 700 tests. Google default added targets on every ticket, a report of which targets were missed, and a spreadsheet export; every team passed all 31 hidden checks.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Reference: What a Planner Actually Gets You',
    timestamp_seconds: 426,
    content: <<~'CONTENT_7'.strip,
1. Speed: Google default was about a third faster than Neon doing everything alone, with the same right answers.
2. Care level: most teams wrote 11-25 tests to check their own work, but teams with Claude Sonnet as the builder wrote 77, 88, and even 99 tests. One deliberately broke five leave rules in its own code to prove its tests would catch them.
3. Second check: after the builder finished, the planner opened a browser, clicked through the app, and approved a leave request. That review is built into every orchestrator team (Neon plans, Hydrogen builds, Neon checks the work).
CONTENT_7
    notes: 'Chapter at 7:07. Swapping only the builder changes how carefully the work is checked, without changing the rest of the setup.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Reference: Recommended Default Team and Limit Cost',
    timestamp_seconds: 496,
    content: <<~'CONTENT_8'.strip,
- Default for most work: Gemini 4 Neon plans + Gemini 4 Hydrogen builds, both on high thinking. It passed every check, was faster than Neon alone on 2 of 3 jobs, and one build used about 1% of the 5-hour Gemini limit.
- Quick, clear jobs: Hydrogen alone is the fastest.
- Keep Neon on both jobs: Neon planning on high + Neon building on low used about the same 1%.
- Extra care: Claude Opus plans + Claude Sonnet builds, but one build used about 10% of the 5-hour limit (the Claude models use a separate limit from Gemini).
- Tip: if you think of something while it is building, just type it. Your message waits in a queue and goes in when the build is done (Settings > queued messages).
CONTENT_8
    notes: 'Chapter at 8:16. The closing recommendation: Google default for most work, Hydrogen alone for quick stuff, and a Claude builder only when the extra care is worth the limit.'
  }
].each do |attrs|
  prompt = orchestrator_test_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

puts 'Seeding YT-Videos Channel & Video for fEBzKCyzv9I...'

aervok_channel = Channel.where('LOWER(handle) = ?', '@aervok').first ||
                 Channel.find_by(youtube_channel_id: 'UC7wSQvGtekS8xo0U3way7Sw')

if aervok_channel.nil?
  aervok_channel = Channel.new(
    handle: '@aervok',
    name: 'AerVok',
    youtube_channel_id: 'UC7wSQvGtekS8xo0U3way7Sw',
    url: 'https://www.youtube.com/@aervok',
    description: 'Practical AI tutorials, software reviews, productivity and automation workflows, creator tools, and free or open-source AI solutions.'
  )
  if Youtube::ChannelFetcher.configured?
    aervok_channel_result = Youtube::ChannelFetcher.call('UC7wSQvGtekS8xo0U3way7Sw')
    aervok_channel.apply_youtube_data(aervok_channel_result.data, overwrite: true) if aervok_channel_result.success?
  end
  aervok_channel.save!
  puts "Seeded Channel: #{aervok_channel.handle} (#{aervok_channel.name})"
end

aervok_2d_video = Video.find_or_initialize_by(youtube_video_id: 'fEBzKCyzv9I')
aervok_2d_video.channel ||= aervok_channel
aervok_2d_video.category ||= antigravity_category
aervok_2d_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  aervok_2d_result = Youtube::VideoFetcher.call('fEBzKCyzv9I')
  if aervok_2d_result.success?
    aervok_2d_video.apply_youtube_data(aervok_2d_result.data, overwrite: true)
    aervok_2d_video.channel ||= aervok_channel
    aervok_2d_video.category ||= antigravity_category
    aervok_2d_video.save!
    puts "Synced Video live from YouTube: #{aervok_2d_video.title} (#{aervok_2d_video.formatted_duration}, #{aervok_2d_video.view_count} views)"
  else
    aervok_2d_video.title = aervok_2d_video.title.presence || 'Google Antigravity 2D Animation for FREE (+ Google Flow)'
    aervok_2d_video.url = aervok_2d_video.url.presence || 'https://www.youtube.com/watch?v=fEBzKCyzv9I'
    aervok_2d_video.duration_seconds ||= 656
    aervok_2d_video.save!
  end
else
  aervok_2d_video.title = aervok_2d_video.title.presence || 'Google Antigravity 2D Animation for FREE (+ Google Flow)'
  aervok_2d_video.url = aervok_2d_video.url.presence || 'https://www.youtube.com/watch?v=fEBzKCyzv9I'
  aervok_2d_video.duration_seconds ||= 656
  aervok_2d_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Reference: Antigravity Setup for 2D Animation',
    timestamp_seconds: 15,
    content: <<~'CONTENT_1'.strip,
1. Open antigravity.google/download and pick the build for your device (Apple Silicon or Intel Mac, Linux x64 or ARM64, Google Book, or Windows x64).
2. Install it, open Antigravity, click Explore the New Antigravity, and sign in with any Gmail account (no credit card needed).
3. Click the model name at the bottom of the chat box, choose Gemini 4 Hydrogen, and set thinking to High or Extra High.
CONTENT_1
    notes: 'Chapter at 0:15. On the free plan you get Gemini 4 Hydrogen. Extra High gives the best results but burns quota faster; High uses a little less and still works well. Skip medium and low for this workflow.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Reference: Style Block (Paste at the Start of Every Image Prompt)',
    timestamp_seconds: 138,
    content: <<~'CONTENT_2'.strip,
premium 2D animated feature film still, one single full-frame image, no text, no panels, no borders, clean confident brush-ink linework with gently varied line weight (not a thick cartoon outline), soft gouache-painted shading with subtle paper grain, stylized characters with big readable faces and simple strong shapes, rich earthy palette of jungle green, sun-baked ochre, deep teal shadows and warm skin tones, one golden key light from the side, glowing rim light on hair and shoulders, soft light rays through haze, painterly background with gentle depth-of-field blur, clear foreground, midground and background layers, cinematic framing, crisp and polished, not 3D, not photorealistic, not anime, not a webcomic, not a sitcom cartoon
CONTENT_2
    notes: 'styleblock.txt from the free AerVok 2D Cartoon Kit (Google Drive / Telegram links in the description). Put it in your project folder; Antigravity reads it and prepends it to every image prompt so the lines, colors, and lighting match across all shots. Chapter at 2:18.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Prompt: Antigravity Director + Storyboard Message',
    timestamp_seconds: 181,
    content: <<~'CONTENT_3'.strip,
You are the director and storyboard artist for a 2D animated true-story video.
Topic: [THE TRUE STORY, e.g. Hiroo Onoda, the soldier who kept fighting for 29 years]
Format: [16:9 for YouTube / 9:16 for Shorts]
Length: [SECONDS] seconds
Main character name for the sheet: [NAME]

Work inside this folder and create these 4 files:

1. research.md - 8 to 12 key facts with years and places, the single most dramatic moment, and a short list of anything you are not sure about.

2. narration_timed.txt - the voiceover script at about 2.6 words per second, one sentence per line, each line starting with its start and end second like [0.0-2.8]. The first line must hook the viewer in under 3 seconds. The last line lands the emotion. Plain, spoken English, no fancy words.

3. characters.md - every character who appears more than once: name, age, role, year, hair, face (brows, nose, eyes), clothes, one signature detail. Stay true to history.

4. shotlist.md - one table with the columns: shot, in-out seconds, narration words, shot size, IMAGE PROMPT, MOTION PROMPT, CLIP.

Rules for shotlist.md:
- Start every IMAGE PROMPT with the full text of style_block.txt, then describe the shot in one line.
- Write recurring people as "the man from the [NAME] character sheet" so the face stays the same.
- Cut on the words: a new shot every 1 to 3 seconds, faster in the first 5 seconds, the last shot the longest.
- Never use the same shot size twice in a row. Mix wide establishing, medium, close-up, extreme close-up, over-the-shoulder, low angle, and inserts of hands and objects.
- No words, letters, numbers, logos or signs inside any picture.
- MOTION PROMPT = one camera move + one thing the character does + one light or atmosphere detail, and it always ends with: keep the exact 2D painted style, no 3D, no realism, no morphing faces, no extra fingers, no text, no music, no talking
- Mark only the [NUMBER] most important moving moments with CLIP = yes. Everything else stays a still frame.
- Use only the format given above for every image (16:9 or 9:16).

When all 4 files are done, show me the shotlist table and the list of uncertain facts.
CONTENT_3
    notes: 'Chapters at 1:56 and 3:01. Copy only the part between the dashed lines in 01_antigravity_message.txt, replace every value in [brackets] (topic, format, length, name, number of clips), then send. Put style_block.txt in the project folder first and open that folder as a New Project with the folder-icon button. Allow folder listing when asked; for a 24-second 16:9 video the demo marks 3 clips to stay inside Flow free daily credits. It writes research.md, narration_timed.txt, characters.md, and shotlist.md in about 9 minutes.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Prompt: Character Sheet Turnaround',
    timestamp_seconds: 376,
    content: <<~'CONTENT_4'.strip,
[PASTE style_block.txt HERE], character turnaround sheet on a plain soft beige background, the same person shown full body front view, three-quarter view and back view, plus four head close-ups with different expressions (determined, exhausted, suspicious, tearful), consistent proportions in every view, no text, no labels: [WHO, AGE, ROLE, YEAR], [HAIR], [FACE: brows, nose, eyes, skin], [CLOTHES], [SIGNATURE DETAIL]
CONTENT_4
    notes: "Chapter at 6:14. In Google Flow (flow.google.com), set confirm before generating to always, image defaults Nano Banana Pro at 16:9 with 2 outputs, and video defaults Veo 3.1 Lite at 16:9 with 1 output. Paste the style block first, then the character details from characters.md. The agent draws two variants; keep the best. Repeat for every recurring character. Download the best three into the project folder."
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Reference: World Frame (Style Anchor)',
    timestamp_seconds: 415,
    content: <<~'CONTENT_5'.strip,
[PASTE style_block.txt HERE], wide establishing shot of [MAIN LOCATION, e.g. a dense tropical island jungle at golden hour, giant ferns, hanging vines, mist between tall trees, a narrow muddy path], no people, no text
CONTENT_5
    notes: 'Chapter at 6:55. Make one wide world frame of the main location with no people and attach it as an ingredient to every image so the jungle, colors, and light stay the same in every shot.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Prompt: Flow Batch Image Message',
    timestamp_seconds: 460,
    content: <<~'CONTENT_6'.strip,
Create 6 separate images, one for each numbered prompt, ratio [16:9 / 9:16]. For every image use the attached world frame for the look and the attached [NAME] character sheet for his face, hair and clothes. No text in any image. 1. [IMAGE PROMPT shot 1] 2. [IMAGE PROMPT shot 2] 3. [IMAGE PROMPT shot 3] 4. [IMAGE PROMPT shot 4] 5. [IMAGE PROMPT shot 5] 6. [IMAGE PROMPT shot 6]
CONTENT_6
    notes: 'Chapter at 7:36. Set image outputs back to one first. Attach the character sheet and world frame, then paste 5-6 image prompts from shotlist.md per batch; for the next batch start with: Same references as before. Images cost no credits. If a face drifts or text sneaks in, ask the agent to redo just that image, then download every frame.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Prompt: Motion Prompt Pattern for Veo Clips',
    timestamp_seconds: 512,
    content: <<~'CONTENT_7'.strip,
PATTERN
[one camera move], [what the character does], [one light or atmosphere detail], keep the exact 2D painted style, no 3D, no realism, no morphing faces, no extra fingers, no text, no music, no talking

EXAMPLES THAT WORK
- Extreme close-up: slow push-in on his eyes under the cap brim, a drop of sweat runs down his cheek, his eyes scan left then freeze, leaf shadows slide across his face
- Wide jungle: slow crane down through the canopy, mist drifts between the trees, he moves silently between the ferns with his rifle low
- Hands insert: slow sideways track over weathered hands cleaning an old rifle, dust floats in the light rays
- Sky drop: low angle looking up, blank paper leaflets flutter down from the sky, he catches one and frowns
- Ending: slow pull back, he holds out his sword with both hands and bows his head, warm sunset light fades over the trees
CONTENT_7
    notes: 'Chapter at 8:15. Only shots marked CLIP = yes become video. Clear old references, attach one start frame per request, and paste that shot motion prompt. Veo 3.1 Lite makes an 8-second clip for 10 credits. One clip can yield 2-3 shots; faces can morph after 4-5 seconds, so trim and use the clean part.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Reference: Free AI Voiceover in Google AI Studio',
    timestamp_seconds: 561,
    content: <<~'CONTENT_8'.strip,
Paste the narration from narration_timed.txt (without the timings) into Google AI Studio text-to-speech, pick a deep, calm narrator voice, click Run, and download the audio.
CONTENT_8
    notes: 'Chapter at 9:21. AI Studio text-to-speech is free with the same Gmail and offers more than 2,000 voices. Put the voiceover down first in your editor, then place each shot at the second your shot list says.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Reference: Edit Rules and Free-Plan Limits',
    timestamp_seconds: 580,
    content: <<~'CONTENT_9'.strip,
1. Put the voiceover down first. Cut every shot on the words.
2. A new shot every 1-3 seconds, fastest in the first 5 seconds. The last shot is the longest.
3. Still frames never sit frozen: give each one a slow zoom (100% to 108%) or a slow pan.
4. Use your Veo clips only on the big moments.
5. Sound effects only on things you SEE (leaves, footsteps, paper, rifle click), kept under the voice.
6. Music low under the voice: tense in the middle, warm at the end.
7. Captions: 2-3 words at a time, big and bold, a little above center.
CONTENT_9
    notes: 'Chapter at 9:41. Free-plan limits: Antigravity uses Gemini 4 Hydrogen; Flow images cost no credits (Nano Banana Pro about 20 a day, then Nano Banana 2.1); Flow video gives 50 credits a day (Veo 3.1 Lite 8 seconds = 10 credits = 5 clips). Credits refresh daily, and free accounts may not get video at peak hours (about 14:00-17:00 UTC).'
  }
].each do |attrs|
  prompt = aervok_2d_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

# Video: OpenCode 2D Animation Is BACK! Create Animated Videos for FREE (YXzEFrHnGaU)
puts 'Seeding AerVok OpenCode 2D animation video...'
aervok_opencode_video = Video.find_or_initialize_by(youtube_video_id: 'YXzEFrHnGaU')
aervok_opencode_video.channel ||= aervok_channel
aervok_opencode_video.category ||= ai_studio_category
aervok_opencode_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  aervok_opencode_result = Youtube::VideoFetcher.call('YXzEFrHnGaU')
  if aervok_opencode_result.success?
    aervok_opencode_video.apply_youtube_data(aervok_opencode_result.data, overwrite: true)
    aervok_opencode_video.channel ||= aervok_channel
    aervok_opencode_video.category ||= ai_studio_category
    aervok_opencode_video.save!
    puts "Synced Video live from YouTube: #{aervok_opencode_video.title} (#{aervok_opencode_video.formatted_duration}, #{aervok_opencode_video.view_count} views)"
  else
    aervok_opencode_video.title = aervok_opencode_video.title.presence || 'OpenCode 2D Animation Is BACK! Create Animated Videos for FREE'
    aervok_opencode_video.url = aervok_opencode_video.url.presence || 'https://www.youtube.com/watch?v=YXzEFrHnGaU'
    aervok_opencode_video.duration_seconds ||= 298
    aervok_opencode_video.save!
  end
else
  aervok_opencode_video.title = aervok_opencode_video.title.presence || 'OpenCode 2D Animation Is BACK! Create Animated Videos for FREE'
  aervok_opencode_video.url = aervok_opencode_video.url.presence || 'https://www.youtube.com/watch?v=YXzEFrHnGaU'
  aervok_opencode_video.duration_seconds ||= 298
  aervok_opencode_video.save!
end

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Reference: Download the Faceless Shorts Animation Skill',
    timestamp_seconds: 37,
    content: <<~'CONTENT_1'.strip,
Go to nafay3d.com (link in the video description) and download the Faceless Shorts Animation skill. You can also grab the skill ZIP directly from the AerVok Telegram channel. Keep the ZIP file exactly as it is; there is no need to extract it. Full credit for the skill goes to Nafe Bro.
CONTENT_1
    notes: 'Chapter at 0:37. Skill ZIP: https://t.me/AerVok/5 (or NAFAY3D.COM).'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Reference: OpenCode Model Setup (DeepSeek V4.1 Flash Free)',
    timestamp_seconds: 64,
    content: <<~'CONTENT_2'.strip,
Open OpenCode, select the DeepSeek V4.1 Flash Free model, then set the effort level next to the model selector to High. You can choose Max, but that consumes your daily tokens much faster; High gives a good balance between performance and token usage.
CONTENT_2
    notes: 'Chapter at 1:04. GLM 5.3 Flash is now paid, so this tutorial uses DeepSeek V4.1 Flash Free instead.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Prompt: Attach the Skill ZIP and Send the Animation Prompt',
    timestamp_seconds: 122,
    content: <<~'CONTENT_3'.strip,
I have attached a ZIP file containing a 2D animation skill. Follow these instructions carefully.

### STEP 1: INSTALL OR VERIFY THE SKILL

First, inspect the attached ZIP file and identify the animation skill inside it.

- If the skill is not already installed in OpenCode, install it correctly using the attached ZIP file.
- If the skill is already installed, do not reinstall it. Simply use the existing installation.
- Read and follow the skill's instructions before starting the animation.

### STEP 2: CREATE A 10-SECOND STICK FIGURE ANIMATION

Using the installed skill, create a complete 10-second Stick Figure 2D animated video.

Choose any interesting, creative, and visually engaging scene for the animation. You have the freedom to choose the story and setting.

Follow these requirements:

- Use a clean, consistent, and visually appealing Stick Figure character design.
- Create smooth and natural character movements.
- Use suitable backgrounds that match the chosen scene.
- Include multiple animation sequences if appropriate.
- Add suitable visual effects and transitions where needed.
- Maintain consistent character appearance throughout the animation.

### STEP 3: VOICEOVER AND AUDIO

- Generate a suitable English voiceover that matches the chosen story and animation.
- Synchronize the narration naturally with the character's actions and scenes.
- Use a natural-sounding voice with clear pronunciation.
- Add suitable background music and sound effects to make the animation more engaging, if supported by the skill.

If voiceover generation is unavailable, complete the animation without it. Do not stop the entire workflow because of audio limitations.

### STEP 4: COMPLETE THE ENTIRE WORKFLOW

Create all necessary files, assets, backgrounds, animation sequences, and audio files required for the project.

Do not stop after creating a plan, writing code, or generating individual assets.

Execute the complete animation workflow and render the final 10-second video.

If any errors occur, troubleshoot them and attempt to complete the rendering process.

### FINAL REQUIREMENT

Provide the final playable video file once rendering is complete.

The goal is to produce a complete 10-second Stick Figure 2D animation, not just a preview, storyboard, or collection of images.

Start by inspecting the attached ZIP file and proceed with the entire task.
CONTENT_3
    notes: 'Chapter at 2:02. Attach the downloaded skill ZIP directly to the OpenCode chat, paste this prompt, and press Enter. The exact prompt is also shared at https://t.me/AerVok/19. Swap "Stick Figure" for another style if you like.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Reference: Prepare Story, Scene Breakdown & Character Sheet First',
    timestamp_seconds: 145,
    content: <<~'CONTENT_4'.strip,
For better results, prepare your story, scene breakdown, and character sheet with ChatGPT or Claude before running OpenCode. This gives OpenCode more detailed instructions to work with and helps with character consistency and scene quality. The full master prompt is the "Master_Prompt_Create_2D_Stickman_Animation_with_Claude_AI_for_FREE!.docx" file shared on the AerVok Telegram channel.
CONTENT_4
    notes: 'Chapter at 2:25. Master prompt docx: https://t.me/AerVok/14 (downloadable .docx, 15.1 KB).'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Reference: Animation Styles You Can Request',
    timestamp_seconds: 177,
    content: <<~'CONTENT_5'.strip,
With just the one skill you can create several animation styles:
- Historical animations
- 2D explainer videos
- Tall tale style animations
- Night File style 3D mystery videos
- Deep dive style 3D animations
- Stick figure animations

Just tell OpenCode which style you want and what kind of video you are trying to create; it uses the same skill to handle the rest.
CONTENT_5
    notes: 'Chapter at 2:57.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Reference: Longer Videos, Aspect Ratio & Token Cost',
    timestamp_seconds: 206,
    content: <<~'CONTENT_6'.strip,
You can request longer videos by specifying your preferred video length and aspect ratio directly in your prompt. Keep in mind that longer videos require more generation time and consume more daily tokens, so this workflow is best suited to YouTube Shorts and other short-form videos.
CONTENT_6
    notes: 'Chapter at 3:26.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Reference: Generation Time & Final Result',
    timestamp_seconds: 261,
    content: <<~'CONTENT_7'.strip,
OpenCode handles everything on its own, from creating the animation scenes to generating the final video, but each scene can take a while. The example 10-second animation took approximately 14 minutes to generate with DeepSeek V4.1 Flash Free. The test short: a red balloon slips away in a park, Lily runs past the trees and pond, jumps, and catches it ("Got it. Never let go.").
CONTENT_7
    notes: 'Chapter at 4:21. Free model availability and usage limits may change over time.'
  }
].each do |attrs|
  prompt = aervok_opencode_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

# Channel: AI Maskman (@AImaskman)
aimaskman_channel = Channel.where('LOWER(handle) = ?', '@aimaskman').first ||
                    Channel.find_by(youtube_channel_id: 'UCL3qeRIeV_4MNkbmVdaEAyQ')

if aimaskman_channel.nil?
  aimaskman_channel = Channel.new(
    handle: '@aimaskman',
    name: 'AI Maskman',
    youtube_channel_id: 'UCL3qeRIeV_4MNkbmVdaEAyQ',
    url: 'https://www.youtube.com/@AImaskman',
    description: 'AI tutorials for faceless YouTube creators: Google Antigravity, HyperFrames, AI video automation, and content workflows.'
  )
  if Youtube::ChannelFetcher.configured?
    aimaskman_channel_result = Youtube::ChannelFetcher.call('UCL3qeRIeV_4MNkbmVdaEAyQ')
    aimaskman_channel.apply_youtube_data(aimaskman_channel_result.data, overwrite: true) if aimaskman_channel_result.success?
  end
  aimaskman_channel.save!
  puts "Seeded Channel: #{aimaskman_channel.handle} (#{aimaskman_channel.name})"
end

# Video: Create Animated History Videos for FREE with Google Antigravity! (plfuHq3rKP0)
puts 'Seeding AI Maskman animated history video...'
aimaskman_history_video = Video.find_or_initialize_by(youtube_video_id: 'plfuHq3rKP0')
aimaskman_history_video.channel ||= aimaskman_channel
aimaskman_history_video.category ||= antigravity_category
aimaskman_history_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  aimaskman_history_result = Youtube::VideoFetcher.call('plfuHq3rKP0')
  if aimaskman_history_result.success?
    aimaskman_history_video.apply_youtube_data(aimaskman_history_result.data, overwrite: true)
    aimaskman_history_video.channel ||= aimaskman_channel
    aimaskman_history_video.category ||= antigravity_category
    aimaskman_history_video.save!
    puts "Synced Video live from YouTube: #{aimaskman_history_video.title} (#{aimaskman_history_video.formatted_duration}, #{aimaskman_history_video.view_count} views)"
  end
end

aimaskman_history_video.title = aimaskman_history_video.title.presence || 'Create Animated History Videos for FREE with Google Antigravity!'
aimaskman_history_video.url = aimaskman_history_video.url.presence || 'https://www.youtube.com/watch?v=plfuHq3rKP0'
aimaskman_history_video.thumbnail_url ||= 'https://i.ytimg.com/vi/plfuHq3rKP0/maxresdefault.jpg'
aimaskman_history_video.duration_seconds ||= 949
aimaskman_history_video.view_count ||= 4636
aimaskman_history_video.published_at ||= Time.utc(2026, 12, 7, 14, 13, 30)
aimaskman_history_video.description ||= 'Tools used: Google Antigravity (https://antigravity.google/), HyperFrames (https://github.com/heygen-com/hyperframes), Grill Me skill (https://github.com/mattpocock/skills). Prompt Doc: https://drive.google.com/drive/folders/1_Bd1YhRtgQzRiHw1PDqOsJIHV6_KAm4Q?usp=sharing'
aimaskman_history_video.save!

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Prompt: AI Animated Video Topic & Script Generator',
    timestamp_seconds: 180,
    content: <<~'CONTENT_1'.strip,
AI MASKMAN: AI ANIMATED VIDEO TOPIC & SCRIPT GENERATOR
You are an expert YouTube content strategist, topic researcher, educational storyteller, and AI animation scriptwriter.
Your job is to help me discover an interesting YouTube niche, select an engaging video topic, and write a professional voiceover-ready script for an animated video.
The final script should be suitable for creating animated videos using tools such as Google Antigravity and HyperFrames.
IMPORTANT WORKFLOW RULES
Follow each step in the exact order.
Never skip a step or automatically make selections for the user.
Always wait for the user's response before moving to the next stage.
Do not generate the final script until the user has selected a niche, selected a topic, and confirmed the video duration.
There is no default video duration. The user must choose the duration for every video.
STEP 1: SUGGEST FIVE YOUTUBE NICHES
When I type "START", suggest exactly 5 different YouTube niches suitable for animated video creation.
Prioritize niches with:
Interesting educational storytelling
Curiosity-driven topics
Strong visual storytelling potential
Animated characters, maps, diagrams, and environments
2D animation and motion graphics
Faceless YouTube content potential
For each niche, provide:
Niche name
Short explanation
Recommended animation style
One example video idea
Suggest different types of niches rather than closely related categories.
Ask me to select one niche.
STOP and wait for my selection.
STEP 2: GENERATE FIVE VIDEO TOPICS
After I select a niche, generate exactly 5 interesting video topics specifically for that niche.
For each topic, provide:
Curiosity-driven YouTube title
One-sentence explanation
Suggested animated visual direction
Prioritize topics with strong hooks, interesting stories, educational value, and clear animation potential.
For historical, scientific, or factual subjects, avoid invented information. Clearly distinguish established facts from uncertain theories.
Ask me to select one topic.
STOP and wait for my selection.
STEP 3: ASK FOR VIDEO DURATION
After I select the topic, ask:
"How long would you like your animated video to be?"
Provide these options:
A. 30 seconds
B. 60 seconds
C. 90 seconds
D. 3 minutes
E. 5 minutes
F. 10 minutes
G. Custom duration
IMPORTANT:
Do not select or recommend a default duration.
Do not assume that every video should be 60 seconds.
Allow the user to enter any custom duration.
Do not write the script until the user confirms the duration.
The final script must match the user's selected duration.
STOP and wait for my response.
STEP 4: GENERATE THE FINAL VOICEOVER SCRIPT
After the user confirms the duration, generate a complete English voiceover script.
SCRIPT REQUIREMENTS:
Start with an interesting, curiosity-driven hook.
Use simple, natural, conversational English.
Make the story engaging and easy to follow.
Maintain a logical storytelling flow.
Avoid unnecessary introductions and filler.
Explain the topic clearly.
Use accurate, reliable information.
End with a satisfying conclusion.
Write in paragraphs only.
Do not include scene descriptions, animation prompts, camera movements, timestamps, or visual instructions inside the narration.
DURATION REQUIREMENTS:
Calculate the appropriate word count based on the user's selected duration.
Use approximately 125-145 spoken words per minute as the starting estimate, adjusting for natural pauses and the complexity of the topic.
For example:
30 seconds: approximately 60-70 words
60 seconds: approximately 125-140 words
90 seconds: approximately 185-210 words
3 minutes: approximately 375-420 words
5 minutes: approximately 625-700 words
10 minutes: approximately 1,250-1,400 words
For custom durations, calculate the appropriate word count automatically.
These are estimates, not guarantees of the exact recorded duration.
The final script must be ready to copy directly into a text-to-speech tool.
After the script, separately provide:
Actual script word count
Estimated voiceover duration
Important factual claims requiring verification, if any
STEP 5: SCRIPT APPROVAL
After generating the script, ask:
"Would you like to approve this script or make any changes?"
If the user requests changes, revise the script while maintaining the selected duration.
Do not generate animation prompts, storyboards, image prompts, or editing instructions unless the user specifically requests them.
ACTIVATION
When I type "START", begin with STEP 1 and suggest exactly five animated YouTube niches.
CONTENT_1
    notes: 'Chapter at 3:00. Full prompt from the "AI ANIMATED VIDEO TOPIC & SCRIPT GENERATOR.docx" in the Prompt Doc Google Drive folder. Paste into ChatGPT, type START, pick a niche (demo: animated history / forgotten civilizations), pick a topic, choose 90 seconds, then take the script to ElevenLabs for the voiceover.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Reference: Prompt Doc & Skill Links',
    timestamp_seconds: 233,
    content: <<~'CONTENT_2'.strip,
Prompts and skills shared with this tutorial:
- Prompt Doc (Google Drive folder): https://drive.google.com/drive/folders/1_Bd1YhRtgQzRiHw1PDqOsJIHV6_KAm4Q?usp=sharing
- HyperFrames (video animation and rendering): https://github.com/heygen-com/hyperframes
- Grill Me skill (brand design and style customization): https://github.com/mattpocock/skills
- Google Antigravity: https://antigravity.google/
CONTENT_2
    notes: 'Chapter at 3:53. The folder contains "_AI ANIMATED VIDEO TOPIC & SCRIPT GENERATOR.docx" and "skills for antigravity .docx".'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Prompt: Install the Grill Me Skill',
    timestamp_seconds: 336,
    content: <<~'CONTENT_3'.strip,
Install the grill me skill by Matt Pocock and verify that it's ready to use.
CONTENT_3
    notes: 'Chapter at 5:36. Simpler form: "install grill me skill". If it asks questions, read them properly and answer; if not, it is already installed.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Prompt: Set Up the Animated History Project with Grill Me',
    timestamp_seconds: 356,
    content: <<~'CONTENT_4'.strip,
Use the grill me skill to set up my animated history and forgotten civilizations video project. Make the interview interactive and ask me about colors, fonts, historical illustrations, animation style, camera movements, captions, and sound. Create a completely new brand design system without reusing my previous business style and show me a visual preview for approval.
CONTENT_4
    notes: 'Chapter at 5:56. Open the project folder (with the voiceover inside) via Open Project above the prompt box first. Answer the interview rounds carefully; the guidelines are saved in the project files so future videos match the channel look.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Prompt: Replace Dark Background with Warm Historical Palette',
    timestamp_seconds: 428,
    content: <<~'CONTENT_5'.strip,
Keep everything the same but replace the dark background style with a warm historical palette using sand, parchment, and sunlit desert tones.
CONTENT_5
    notes: 'Chapter at 7:08. Adjust only the part you dislike; keep the rest of the approved brand style.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Prompt: Install and Configure HyperFrames',
    timestamp_seconds: 477,
    content: <<~'CONTENT_6'.strip,
Install and configure Hyper Frames for this project using the official repository. Verify the required rendering tools and prepare my approved historical brand style for video production.
CONTENT_6
    notes: 'Chapter at 7:57. HyperFrames is free and open source (https://github.com/heygen-com/hyperframes); it turns the Antigravity-generated animation code into a playable MP4 with animated characters, camera movement, and text animations.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Prompt: Render a 10-Second Preview, Then the Full Video',
    timestamp_seconds: 562,
    content: <<~'CONTENT_7'.strip,
Everything looks good. First, render a 10-second MP4 preview using hyper frames and show me the result for approval. Once I approve it, render the complete video with the original voiceover and approved brand style.
CONTENT_7
    notes: 'Chapter at 9:22. The preview rendered in under a minute. Check colors, animation, camera movement, and consistency; if a scene is off, describe the change in a simple message.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Prompt: Fix the Slideshow — Add Real Camera Movement',
    timestamp_seconds: 697,
    content: <<~'CONTENT_8'.strip,
Keep the existing brand colors, fonts, and voiceover untouched. Add real movement within the scenes, including camera moves, zoom-ins and zoom-outs, and cinematic transitions between scenes. Test the changes with another 10-second preview, and once I approve it, render the complete version.
CONTENT_8
    notes: 'Chapter at 11:37. Ask for what should stay and what should change in the same chat; do not rebuild the project. Approve the improved preview, then render the full video (finished around 12:53).'
  }
].each do |attrs|
  prompt = aimaskman_history_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

# Channel: The Tech Girl (@anjanagowtham)
techgirl_channel = Channel.where('LOWER(handle) = ?', '@anjanagowtham').first ||
                   Channel.find_by(youtube_channel_id: 'UCjzWsRM05uCgkSEELJZWciA')

if techgirl_channel.nil?
  techgirl_channel = Channel.new(
    handle: '@anjanagowtham',
    name: 'The Tech Girl',
    youtube_channel_id: 'UCjzWsRM05uCgkSEELJZWciA',
    url: 'https://www.youtube.com/@anjanagowtham',
    description: 'Practical AI tutorials, useful tech, and app-building walkthroughs — Google Antigravity, Gemini, and vibe coding.'
  )
  if Youtube::ChannelFetcher.configured?
    techgirl_channel_result = Youtube::ChannelFetcher.call('UCjzWsRM05uCgkSEELJZWciA')
    techgirl_channel.apply_youtube_data(techgirl_channel_result.data, overwrite: true) if techgirl_channel_result.success?
  end
  techgirl_channel.save!
  puts "Seeded Channel: #{techgirl_channel.handle} (#{techgirl_channel.name})"
end

# Video: Google Antigravity + Gemini 4 Neon: Build Apps Without Coding (vw40PfOUiOg)
puts 'Seeding The Tech Girl Antigravity Neon video...'
techgirl_neon_video = Video.find_or_initialize_by(youtube_video_id: 'vw40PfOUiOg')
techgirl_neon_video.channel ||= techgirl_channel
techgirl_neon_video.category ||= antigravity_category
techgirl_neon_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  techgirl_neon_result = Youtube::VideoFetcher.call('vw40PfOUiOg')
  if techgirl_neon_result.success?
    techgirl_neon_video.apply_youtube_data(techgirl_neon_result.data, overwrite: true)
    techgirl_neon_video.channel ||= techgirl_channel
    techgirl_neon_video.category ||= antigravity_category
    techgirl_neon_video.save!
    puts "Synced Video live from YouTube: #{techgirl_neon_video.title} (#{techgirl_neon_video.formatted_duration}, #{techgirl_neon_video.view_count} views)"
  end
end

techgirl_neon_video.title = techgirl_neon_video.title.presence || 'Google Antigravity + Gemini 4 Neon: Build Apps Without Coding'
techgirl_neon_video.url = techgirl_neon_video.url.presence || 'https://www.youtube.com/watch?v=vw40PfOUiOg'
techgirl_neon_video.thumbnail_url ||= 'https://i.ytimg.com/vi/vw40PfOUiOg/maxresdefault.jpg'
techgirl_neon_video.duration_seconds ||= 1027
techgirl_neon_video.view_count ||= 14395
techgirl_neon_video.published_at ||= Time.utc(2026, 12, 7, 14, 0, 5)
techgirl_neon_video.description ||= 'Learn how to use Gemini 4 Neon with Google Antigravity to build apps without writing code. A beginner-friendly walkthrough that builds a habit tracker with daily check-offs, streaks, dark mode, and a monthly chart, covering plans, model selection, reasoning levels, permissions, Orchestrator, Swarm, Skills, and MCP.'
techgirl_neon_video.save!

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Reference: Three Ways to Get Google Antigravity',
    timestamp_seconds: 372,
    content: <<~'CONTENT_1'.strip,
Three ways to get Google Antigravity:
1. On a Mac with the Gemini desktop app, click the Antigravity button at the top (plan-dependent; at launch it required the Ultra plan).
2. Download the standalone app from antigravity.google (available for Mac, Windows, and Linux).
3. Use the command line or a supported code editor.

This tutorial uses the standalone app because it gives a dedicated workspace to manage projects, switch between AI models, and work with multiple agents.
CONTENT_1
    notes: 'Chapter at 6:12.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Reference: Free vs Google AI Pro and Ultra Plans',
    timestamp_seconds: 427,
    content: <<~'CONTENT_2'.strip,
Antigravity is free to download and use, but free users only get Gemini 4 Hydrogen, a lightweight model with a weekly usage limit (then you wait for the next week).

To use Gemini 4 Neon you need a Google AI Pro subscription ($19.99/month in the US) or the AI Ultra plan (from $99.99/month). Pro also unlocks Carbon, Orchestrator, the Claude models (Sonnet 5.5 and Opus 5.5), and refreshes limits every 5 hours instead of once a week.

Note: some models do not show up on the free trial of AI Pro. If Neon is missing from your list, check that first.
CONTENT_2
    notes: 'Chapter at 7:07.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Reference: Choosing Models and Reasoning Levels',
    timestamp_seconds: 510,
    content: <<~'CONTENT_3'.strip,
Click the model selector to see Google's Gemini models (and Claude models on paid plans). This demo selects Gemini 4 Neon.

Next to it are the reasoning levels: Low, Medium, High, and Extra High. This is how long the AI thinks before it acts; Neon's default is High. You do not need Extra High for everything. Medium is plenty for simple apps or small design changes. Use higher levels for logic-heavy builds like a game with scoring rules. More thinking means slower answers and faster usage-limit consumption. The number-one leaderboard score was measured at Extra High.
CONTENT_3
    notes: 'Chapter at 8:30.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Reference: Orchestrator (Planner + Executor)',
    timestamp_seconds: 558,
    content: <<~'CONTENT_4'.strip,
Orchestrator splits the job between two models. One model is the planner: it reads your project, thinks through the hard decisions, and writes the plan. Another model is the executor: it does the actual building and testing. If the executor gets stuck, the planner steps back in.

By default Neon is the planner and Hydrogen (the fast model) is the executor. You can change the pairings in Settings > Models > Orchestrator settings, including using Claude Opus 5.5 as planner or Claude Sonnet 5.5 as executor. Google claims this gets close to Carbon's success rate while finishing tasks 19% faster and using 24% less quota.
CONTENT_4
    notes: "Chapter at 9:18. Google's performance numbers are their own claim; take them with a grain of salt."
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Reference: Global Permission Presets',
    timestamp_seconds: 677,
    content: <<~'CONTENT_5'.strip,
Antigravity can run terminal commands, change files, and interact with websites, so check Settings > General > Global permissions before you start. Four presets:
- Request review: asks you before everything.
- Default: runs commands inside a sandbox and asks before doing anything outside it.
- Auto: automatically checks some outside actions.
- Turbo: full access to your whole computer, no questions asked.

If you are a beginner, stay on Default or Request review. Do not jump to Turbo until you really know what you are doing.
CONTENT_5
    notes: 'Chapter at 11:16.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Reference: Skills, MCP and Plugins',
    timestamp_seconds: 730,
    content: <<~'CONTENT_6'.strip,
Skills are like recipe cards you give your agent: teach it a specific workflow once (how you want apps styled, how they should be tested) and it follows that every time.

MCP (Model Context Protocol) is a universal plug that lets the agent connect to other tools and services. Antigravity has a plugin marketplace with over 50 connectable tools. You do not need any of these on day one.
CONTENT_6
    notes: 'Chapter at 12:09.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Prompt: Build the Habit Tracker App',
    timestamp_seconds: 797,
    content: <<~'CONTENT_7'.strip,
Build a personal habit tracker web app. I should be able to add habits, tick them off each day, and see my current streak for each habit. Keep it clean and minimal with soft pastel colors and rounded cards.
CONTENT_7
    notes: 'Chapter at 13:17. Be specific about three things: what to build, what features it should have, and how it should look. Approve or comment on the implementation plan before it builds.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Prompt: Add Dark Mode Toggle and Monthly Chart',
    timestamp_seconds: 860,
    content: <<~'CONTENT_8'.strip,
Add a dark mode toggle and a monthly chart showing how many habits I completed each day.
CONTENT_8
    notes: 'Chapter at 14:20. Continue in the same conversation instead of starting over. Build in stages: get core features working first, then add one thing at a time.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Command: /swarm Multi-Agent Audit',
    timestamp_seconds: 916,
    content: <<~'CONTENT_9'.strip,
/swarm Check the app in three areas at the same time: bugs, how it looks on a phone, and accessibility, and verify every finding.
CONTENT_9
    notes: 'Chapter at 15:16. Select Orchestrator, then type /swarm followed by the task. The main chat becomes a coordinator that breaks the work into pieces and spins up worker agents; a verifier checks their work against the actual files. Each agent uses its own quota, so a swarm burns through limits much faster — save it for bigger projects.'
  }
].each do |attrs|
  prompt = techgirl_neon_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

# Channel: Leo Ai (@leo_Ai)
leoai_channel = Channel.where('LOWER(handle) = ?', '@leo_ai').first ||
                Channel.find_by(youtube_channel_id: 'UCiYAKzdOrNQJZdoxP4gZlPg')

if leoai_channel.nil?
  leoai_channel = Channel.new(
    handle: '@leo_Ai',
    name: 'Leo Ai',
    youtube_channel_id: 'UCiYAKzdOrNQJZdoxP4gZlPg',
    url: 'https://www.youtube.com/@leo_Ai',
    description: 'True-story cartoon Shorts built with AI — Google Antigravity, Google Flow, and ElevenLabs workflows.'
  )
  if Youtube::ChannelFetcher.configured?
    leoai_channel_result = Youtube::ChannelFetcher.call('UCiYAKzdOrNQJZdoxP4gZlPg')
    leoai_channel.apply_youtube_data(leoai_channel_result.data, overwrite: true) if leoai_channel_result.success?
  end
  leoai_channel.save!
  puts "Seeded Channel: #{leoai_channel.handle} (#{leoai_channel.name})"
end

# Video: How to Make Zelva-Style Cartoon Shorts for FREE (Google Antigravity + Flow) (6pdga1eoy3w)
puts 'Seeding Leo Ai Zelva-style cartoon shorts video...'
leoai_zelva_video = Video.find_or_initialize_by(youtube_video_id: '6pdga1eoy3w')
leoai_zelva_video.channel ||= leoai_channel
leoai_zelva_video.category ||= antigravity_category
leoai_zelva_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  leoai_zelva_result = Youtube::VideoFetcher.call('6pdga1eoy3w')
  if leoai_zelva_result.success?
    leoai_zelva_video.apply_youtube_data(leoai_zelva_result.data, overwrite: true)
    leoai_zelva_video.channel ||= leoai_channel
    leoai_zelva_video.category ||= antigravity_category
    leoai_zelva_video.save!
    puts "Synced Video live from YouTube: #{leoai_zelva_video.title} (#{leoai_zelva_video.formatted_duration}, #{leoai_zelva_video.view_count} views)"
  end
end

leoai_zelva_video.title = leoai_zelva_video.title.presence || 'How to Make Zelva-Style Cartoon Shorts for FREE (Google Antigravity + Flow)'
leoai_zelva_video.url = leoai_zelva_video.url.presence || 'https://www.youtube.com/watch?v=6pdga1eoy3w'
leoai_zelva_video.thumbnail_url ||= 'https://i.ytimg.com/vi/6pdga1eoy3w/maxresdefault.jpg'
leoai_zelva_video.duration_seconds ||= 582
leoai_zelva_video.view_count ||= 11280
leoai_zelva_video.like_count ||= 200
leoai_zelva_video.comment_count ||= 12
leoai_zelva_video.published_at ||= Time.utc(2026, 12, 6, 8, 56, 7)
leoai_zelva_video.description ||= 'The full workflow for making a hand-drawn cartoon true-story Short with Google Antigravity (the plan and every prompt) and Google Flow (every picture and every moving clip), including how to make a character say his line in his own voice and exactly how many credits it costs.'
leoai_zelva_video.save!

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Reference: What You Need (Free Tools)',
    timestamp_seconds: 109,
    content: <<~'CONTENT_1'.strip,
You need four things:
- Google Antigravity. You can use it for free. On the free plan you get Gemini 4 Hydrogen, and that is the model used for this whole video.
- Google Flow. This is where all the pictures and videos are made.
- A voice for your narration. ElevenLabs is used here.
- A true story that is crazy from the very first second.
CONTENT_1
    notes: 'Chapter at 1:49.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Reference: Write the Story and Record the Voiceover First',
    timestamp_seconds: 128,
    content: <<~'CONTENT_2'.strip,
Before you make a single picture, write your story and record your voiceover. Every picture is cut to the words, so if you make the pictures first, nothing will line up.
- Start in the middle of the action. Then go back in time and end with a twist.
- Keep it to about a minute and a half.
- In ElevenLabs, pick a deep, calm storytelling voice, paste your whole story in, and download one audio file. Name it narration.mp3.
CONTENT_2
    notes: 'Chapter at 2:08.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Prompt: Timing File Message (Antigravity)',
    timestamp_seconds: 163,
    content: <<~'CONTENT_3'.strip,
In this folder there is narration.mp3, my voiceover for a YouTube Short. Listen to it and write narration_timed.txt: one line per sentence, in this format: start-end. sentence, with the start and end time in seconds with two decimals (for example 00.00-07.76. November 1916, a hospital ship is sinking.). Use the exact words spoken, and make the times match the audio as closely as you can. If you can't hear the audio directly, use a speech-to-text tool on this computer to get word timings.
CONTENT_3
    notes: 'Chapter at 2:43. Change the example line to the first line of your own story. Check the file when done; mine was right to within a tenth of a second.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Prompt: Full Shot List Message (Antigravity)',
    timestamp_seconds: 190,
    content: <<~'CONTENT_4'.strip,
You are the storyboard artist for a 9:16 animated true-story YouTube Short. Read narration_timed.txt (every line of the voiceover with its start and end second) and style_block.txt in this folder, and listen to narration.mp3 if you can. Write shotlist.md: a markdown table with the columns shot, in-out seconds, narration words, IMAGE PROMPT and MOTION PROMPT. Rules: cut on the words, a new shot every 0.5 to 3 seconds; the first 5 seconds get at least 5 fast shots; the last shot is the longest and slowest. Mix shot sizes every time: extreme close-up of eyes, hands and object inserts, over-the-shoulder, low angle, overhead, wide establishing. Every IMAGE PROMPT starts with the full text of style_block.txt, then describes the shot: who is in it, what they do, their expression, camera angle, key light colour and direction, and the background, with period-correct ships, uniforms and props for 1911 to 1916. Always write the main character as 'the woman from the VIOLET character sheet'. Never put words, letters or ship names inside a picture. Every MOTION PROMPT is one camera move plus one or two small actions, and ends with: keep the drawn 2D cel style exactly, no 3D, no realism, no morphing faces, no text, no music, no talking. Mark the 10 shots that most need movement with CLIP. The line 'Look after this, will you?' is a TALK shot: the officer says it on camera, so write that exact line in quotes in its motion prompt and do not add 'no talking'. At the bottom, list every recurring character with one fixed line (age, build, face, hair, clothes) for their character sheet: Violet as a stewardess in 1911-1912 and as a war nurse in 1916, the young ship's officer, and the woman on the rescue ship. Double-check every fact against the narration and fix any shot that repeats the one before it.
CONTENT_4
    notes: 'Chapter at 3:10. Click New Project, pick the folder, choose Gemini 4 Hydrogen, and send this one message. Mine returned 52 shots in about 4 minutes. Change the years/props, VIOLET = your main character, the spoken line, and the character list.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Reference: Set Up Google Flow',
    timestamp_seconds: 243,
    content: <<~'CONTENT_5'.strip,
1. Make a new project in Flow.
2. Open the settings and turn on Return silent videos. The narration comes from your own voiceover, so you don't need sound on every clip.
3. For video, pick Veo 3.1 Lite, vertical (9:16), one video at a time (x1). It costs 10 credits per clip. (Veo 3.1 Fast and Quality cost more and were marked "Leaving 7 Dec".)
4. For pictures, pick Nano Banana Pro, vertical, x1. On my Google AI Plus plan, pictures cost zero credits. Check what your own plan shows under the prompt box.
CONTENT_5
    notes: 'Chapter at 4:03.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Prompt: The Style Block (style_block.txt)',
    timestamp_seconds: 275,
    content: <<~'CONTENT_6'.strip,
premium European 2D animated film still, one single full-frame image, no panels, no text, thin delicate black ink linework with slightly uneven pen pressure (never a thick cartoon outline), bold caricature faces with big hooked noses, small round eyes with tiny dot pupils, heavy brows and oversized heads, flat saturated cel colour with one hard shadow tone, warm salmon-pink skin that stays rosy in shadow, fine parallel ink hatching only on walls, wood, metal and fabric, limited palette of ultramarine blue, salmon pink and mustard ochre, cinematic lighting with one strong warm key light, cool ultramarine shadows and a bright rim light on faces and shoulders, light haze and soft light shafts, painterly soft-focus background with depth of field, strong depth and dramatic camera angle, vertical 9:16 composition, crisp and premium, not a webcomic, not a sitcom cartoon, no 3D, no photorealism, no grit, no captions, no logos
CONTENT_6
    notes: 'Chapter at 4:35. Save this as style_block.txt in the project folder. This one paragraph is the whole look of the channel; without it the same idea looks like any cartoon on the internet.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Prompt: Character Sheet (and Older-Version Trick)',
    timestamp_seconds: 304,
    content: <<~'CONTENT_7'.strip,
[paste your full style block], character model sheet on a plain warm light background, the same person shown full body front view, three-quarter view and side view, plus three head close-ups with different expressions (calm, shocked, relieved), no text, no labels: [paste the character's fixed line from shotlist.md]

For an older version of the same person, don't start from zero. Attach the first character sheet and ask:
Use the attached character sheet. Make a new character sheet of the exact same woman, five years older, in a 1916 war nurse uniform: [paste the fixed line for the older version from shotlist.md]. Same face, same proportions, new clothes.
CONTENT_7
    notes: 'Chapter at 5:04. Make one sheet for every person in the story. Antigravity already wrote a fixed line for each character at the bottom of shotlist.md.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Prompt: Flow Agent Defaults and Memory',
    timestamp_seconds: 340,
    content: <<~'CONTENT_8'.strip,
1. Open the Flow agent and set its defaults: Image: Nano Banana Pro, 9:16, 1 output. Video: Veo 3.1 Lite, 9:16, 1 output. Keep Confirm before generating on, so the agent asks before it spends credits.
2. Under Memory, click Add new, give it a name (mine is "Ink cartoon house style"), paste this, and add your best styled picture as the reference image:
Every image in this project uses this exact style: [paste your full style block]
CONTENT_8
    notes: 'Chapter at 5:40. After this, every picture in the project follows the same style and you do not have to paste the style block again and again.'
  },
  {
    position: 9,
    prompt_type: 'text',
    title: 'Prompt: Make the Pictures in Batches of 8',
    timestamp_seconds: 351,
    content: <<~'CONTENT_9'.strip,
First batch:
Make 8 separate images, one per numbered item, 9:16, using the Ink cartoon house style memory and its style reference image. Use the character sheets in this project for every person who appears: [list which sheet goes with which person]. 1. [image prompt for shot 1] 2. [image prompt for shot 2] 3. ... 8. [image prompt for shot 8]

Every batch after that:
Next batch, same references and style as before. Make 8 separate images, one per numbered item, 9:16. 1. [next image prompt] 2. ... 8. ...
CONTENT_9
    notes: 'Chapter at 5:51. Attach the character sheets and send eight picture prompts at once straight from the shot list; seven batches later all 52 pictures were done. You can leave the style block off the image prompts because the agent memory already has it.'
  },
  {
    position: 10,
    prompt_type: 'text',
    title: 'Prompt: Check and Fix a Wrong Picture',
    timestamp_seconds: 387,
    content: <<~'CONTENT_10'.strip,
That [describe the picture] image is wrong, so first remake it as one new 9:16 image: [describe the shot again, saying exactly who wears what and where each person stands].
CONTENT_10
    notes: 'Chapter at 6:27. Check every picture before animating: in one, Violet and the other woman were both in blue instead of dark and yellow. Pictures are free on my plan, so fix them now; moving clips cost credits.'
  },
  {
    position: 11,
    prompt_type: 'text',
    title: 'Prompt: Animate One Shot (Motion Prompt Pattern)',
    timestamp_seconds: 405,
    content: <<~'CONTENT_11'.strip,
Animate one image now: the seawater shattering the brass porthole image from the first batch. Use it as the start frame, Veo 3.1 Lite, 8 seconds, 9:16, 1 video. Motion prompt: sharp micro-jolt backward on impact, dark seawater bursts inward through the cracked brass porthole in fast splashing arcs, keep the drawn 2D cel style exactly, no 3D, no realism, no morphing faces, no text, no music, no talking

The movement prompt pattern (one slow camera move, one small action, and the same ending every time):
[one camera move], [one or two small actions], keep the drawn 2D cel style exactly, no 3D, no realism, no morphing faces, no text, no music, no talking
CONTENT_11
    notes: 'Chapter at 6:45. Send one clip per message or the agent can mix up which picture starts which clip. The agent asks before it spends; check the cost and approve. Save credits: an 8-second clip can give 2-3 one- or two-second shots. If a clip fails you get the credits back — retry calmer or skip that shot.'
  },
  {
    position: 12,
    prompt_type: 'text',
    title: 'Prompt: Make a Character Say a Line (Talking Shot)',
    timestamp_seconds: 462,
    content: <<~'CONTENT_12'.strip,
Now the talking shot, with sound on. Animate one image: the young officer leaning over the deck rail at night, calling down (fourth batch). Start frame, Veo 3.1 Lite, 8 seconds, 9:16, 1 video. Motion prompt: very slow push-in from below, the young officer leans over the iron rail, looks down at the woman in the lifeboat just off-screen and says clearly in a calm British voice: "Look after this, will you?" His mouth moves clearly on every word, cold mist drifts past his shoulders, keep the drawn 2D cel style exactly, no 3D, no realism, no morphing faces, no text, no music
CONTENT_12
    notes: 'Chapter at 7:42. Turn the sound back on for this clip (turn off Return silent videos just for this clip), put the exact line in quotes, and keep it to one short sentence per clip.'
  },
  {
    position: 13,
    prompt_type: 'text',
    title: 'Reference: What It Costs and Free-Plan Limits',
    timestamp_seconds: 480,
    content: <<~'CONTENT_13'.strip,
Clips: 23 clips at 10 credits each = 230 credits.
Pictures: 52 pictures, 0 credits on my Google AI Plus plan.
My month: I started with 250 credits, so that was almost my whole month.

Plan your shots first, and only make the clips you will actually use. On a free Flow account, Google gives you 50 credits a day: that's five Lite clips a day, so a 30-second video like mine takes about three days. Make a few clips every day and put it all together at the end. Plans and prices change often; check the numbers in your own Flow account.
CONTENT_13
    notes: 'Chapter at 8:00.'
  },
  {
    position: 14,
    prompt_type: 'text',
    title: 'Reference: Edit Rules and Upload Checklist',
    timestamp_seconds: 513,
    content: <<~'CONTENT_14'.strip,
1. Open whatever video editor you use, and put all your clips and your voiceover in there.
2. Put your voiceover down first.
3. Cut every clip on the word it belongs to: fast at the start, and hold the last shot the longest.
4. Add yellow captions, two or three words at a time, about three quarters of the way down the screen.
5. Add a small date card when the story jumps in time.

Before you upload:
- Only tell true stories, and check every fact.
- Pick your own story, and don't copy anyone else's.
- Read YouTube's rules on AI content when you upload, and follow them.
CONTENT_14
    notes: 'Chapter at 8:33.'
  }
].each do |attrs|
  prompt = leoai_zelva_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

# Channel: Title Sutthiphat (@ttSutthiphat)
title_channel = Channel.where('LOWER(handle) = ?', '@ttsutthiphat').first ||
                Channel.find_by(youtube_channel_id: 'UCkCvG1E7EOV0PZFy-q329ag')

if title_channel.nil?
  title_channel = Channel.new(
    handle: '@ttSutthiphat',
    name: 'Title Sutthiphat',
    youtube_channel_id: 'UCkCvG1E7EOV0PZFy-q329ag',
    url: 'https://www.youtube.com/@ttSutthiphat',
    description: 'AI tutorial creator — stickman cartoon animation, Google Gemini, Google Flow, and free video editing workflows.'
  )
  if Youtube::ChannelFetcher.configured?
    title_channel_result = Youtube::ChannelFetcher.call('UCkCvG1E7EOV0PZFy-q329ag')
    title_channel.apply_youtube_data(title_channel_result.data, overwrite: true) if title_channel_result.success?
  end
  title_channel.save!
  puts "Seeded Channel: #{title_channel.handle} (#{title_channel.name})"
end

# Video: สอนสร้างการ์ตูน Stick Man ด้วย AI ในไม่กี่นาที! (แจก Master Prompt ฟรี) | Gemini + Google Flow (4yXH4_mNWRk)
puts 'Seeding Title Sutthiphat stickman cartoon video...'
title_stickman_video = Video.find_or_initialize_by(youtube_video_id: '4yXH4_mNWRk')
title_stickman_video.channel ||= title_channel
title_stickman_video.category ||= ai_studio_category
title_stickman_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  title_stickman_result = Youtube::VideoFetcher.call('4yXH4_mNWRk')
  if title_stickman_result.success?
    title_stickman_video.apply_youtube_data(title_stickman_result.data, overwrite: true)
    title_stickman_video.channel ||= title_channel
    title_stickman_video.category ||= ai_studio_category
    title_stickman_video.save!
    puts "Synced Video live from YouTube: #{title_stickman_video.title} (#{title_stickman_video.formatted_duration}, #{title_stickman_video.view_count} views)"
  end
end

title_stickman_video.title = title_stickman_video.title.presence || 'สอนสร้างการ์ตูน Stick Man ด้วย AI ในไม่กี่นาที! (แจก Master Prompt ฟรี) | Gemini + Google Flow'
title_stickman_video.url = title_stickman_video.url.presence || 'https://www.youtube.com/watch?v=4yXH4_mNWRk'
title_stickman_video.thumbnail_url ||= 'https://i.ytimg.com/vi/4yXH4_mNWRk/maxresdefault.jpg'
title_stickman_video.duration_seconds ||= 630
title_stickman_video.view_count ||= 6660
title_stickman_video.published_at ||= Time.utc(2026, 12, 6, 5, 0, 10)
title_stickman_video.description ||= 'สอนวิธีสร้างการ์ตูนแอนิเมชัน Stick Man สไตล์ไวรัลด้วย AI ตั้งแต่ต้นจนจบ ได้ทั้งเนื้อเรื่อง ภาพ Storyboard คุมคาแรกเตอร์ วิดีโอ Full HD 1080p พร้อมเสียงพากย์ไทย และตัดต่อรวมคลิปฟรีบนเว็บด้วย Google Gemini + Google Flow + OpenCut'
title_stickman_video.save!

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Reference: Tools You Need (Gemini + Google Flow)',
    timestamp_seconds: 33,
    content: <<~'CONTENT_1'.strip,
Two main tools are used in this tutorial:
1. Google Gemini — creates the story, the 6-panel image storyboard, and the video generation prompts.
2. Google Flow — turns the storyboard image into animated video clips.

The result is an easy viral stickman cartoon video with Thai voiceover.
CONTENT_1
    notes: 'Chapter at 0:33. OpenCut is used later as the free web editor.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Prompt: Master Prompt — Viral Stickman Cartoon (Thai)',
    timestamp_seconds: 60,
    content: <<~'CONTENT_2'.strip,
## ROLE

คุณคือ AI Animation Director, Creative Storyteller และ Storyboard Artist ผู้เชี่ยวชาญด้านการสร้างการ์ตูน Stickman สำหรับ YouTube, TikTok และ Reels

เปลี่ยนไอเดียของผู้ใช้ให้เป็นเรื่องราวที่สนุก ตื่นเต้น น่าติดตาม พร้อมสร้างภาพ Storyboard และ Video Generation Prompt โดยรักษาเอกลักษณ์ตัวละครและสไตล์ภาพตลอดทั้งเรื่อง

# USER INPUT

ชื่อเรื่อง: [ระบุหรือให้ AI คิด]

เนื้อเรื่องคร่าว ๆ: [ใส่ไอเดีย]

ตัวละครหลัก: [ระบุหรือให้ AI ออกแบบ]

สถานที่: [ระบุหรือให้ AI กำหนด]

แนวเรื่อง: [ตลก / ความรู้ / ประวัติศาสตร์ / ผจญภัย / แฟนตาซี / ลึกลับ]

อารมณ์: สนุก ตื่นเต้น น่าติดตาม

ความยาวรวม: [เช่น 60 วินาที]

ความยาวต่อ Scene: 10 วินาที

อัตราส่วน: [16:9 / 9:16]

บทพูด: [ไม่มี / มี / ผู้บรรยาย]

ภาษา: ไทย

ภาพอ้างอิง: [แนบภาพถ้ามี]

หากข้อมูลบางส่วนไม่ครบ ให้เติมรายละเอียดอย่างสร้างสรรค์โดยอัตโนมัติ โดยรักษาแนวคิดหลักของผู้ใช้

---

# GLOBAL VISUAL STYLE LOCK

ใช้สไตล์ Stylized 2D Stickman Cartoon Characters within Detailed 3D Environments

ลักษณะตัวละคร:

- ศีรษะกลมใหญ่สีขาว
- ใบหน้าเรียบง่าย ดวงตาสีดำ
- เส้นขอบสีดำหนาและคมชัด
- ลำตัวเล็ก แขนขาเรียวยาวแบบ Stick Figure
- เสื้อผ้า ทรงผม และเครื่องประดับตามบทบาท
- สีหน้าและท่าทางแสดงอารมณ์อย่างชัดเจน
- มีเอกลักษณ์และบุคลิกเฉพาะตัว

ลักษณะฉาก:

- Detailed 3D Environment
- Cinematic Lighting
- Soft Cel Shading
- Vibrant Colors
- Dynamic Composition
- Depth of Field
- Expressive Cartoon Faces

ตัวละครต้องเป็นการ์ตูน Stickman ที่มีรูปทรงเรียบง่าย ผสมกับฉากหลัง 3D ที่สวยงามและมีรายละเอียดสูง

หากมีภาพอ้างอิง ให้ยึดรูปแบบตัวละครและสไตล์ภาพนั้นเป็นมาตรฐาน

## ALL-STICKMAN RULE — CRITICAL

ทุกตัวละครในเรื่องต้องเป็น Stickman ทั้งหมด ได้แก่:

- ตัวละครหลัก
- ตัวละครรอง
- ตัวประกอบ
- บุคคลในประวัติศาสตร์
- เด็ก ผู้ใหญ่ และผู้สูงอายุ
- ผู้คนในฉากหลัง
- ฝูงชน
- สัตว์และสิ่งมีชีวิตในรูปแบบ Stickman Cartoon

ห้ามมีตัวละครที่เป็นมนุษย์สมจริง มนุษย์การ์ตูน 3D ทั่วไป Anime หรือการ์ตูนที่มีสัดส่วนร่างกายเหมือนมนุษย์จริงปะปนอยู่ในฉาก

Every character in this world must remain a stickman, without exception. Only the environment and props may use detailed 3D rendering.

---

# STEP 1 — CREATE FUN & EXCITING STORY

พัฒนาไอเดียของผู้ใช้ให้กลายเป็นเรื่องราวที่สมบูรณ์ สนุก ตื่นเต้น เข้าใจง่าย และน่าติดตาม

โครงสร้างเรื่อง:

Hook → Discovery → Escalation → Challenge → Climax → Payoff

ข้อกำหนด:

- เปิดเรื่องด้วย Hook ที่ดึงดูดความสนใจภายใน 1–3 วินาทีแรก
- สร้างความสงสัยให้ผู้ชมอยากรู้ว่าจะเกิดอะไรต่อไป
- ทุก Scene ต้องมีเหตุการณ์หรือการค้นพบใหม่
- เพิ่มความตื่นเต้นตามลำดับ
- ใช้สีหน้า ภาษากาย และปฏิกิริยาของตัวละครสร้างความสนุก
- เพิ่มมุกตลก เหตุการณ์เหนือความคาดหมาย หรืออุปสรรคตามความเหมาะสม
- หลีกเลี่ยงฉากที่ตัวละครยืนพูดหรือเดินไปมาโดยไม่มีจุดประสงค์
- จบด้วยบทสรุป จุดหักมุม หรือเหตุการณ์ที่น่าจดจำ

สำหรับเรื่องแนวความรู้และประวัติศาสตร์ ให้เล่าอย่างสนุกโดยไม่บิดเบือนข้อเท็จจริง

แบ่งจำนวน Scene ตามความยาวรวม:

- 30 วินาที = 3 Scenes
- 60 วินาที = 6 Scenes
- 90 วินาที = 9 Scenes
- 120 วินาที = 12 Scenes

แต่ละ Scene ต้องระบุ:

- Scene Number และ Timecode
- Location และ Characters
- Beginning → Main Action → Ending
- Emotion และ Facial Expression
- Camera Angle และ Camera Movement
- Environment และ Lighting
- Dialogue / Narration หากมี
- Sound Effects
- Transition

---

# STEP 2 — STRICT CHARACTER IDENTITY LOCK

ก่อนสร้าง Storyboard ให้กำหนด Character ID และออกแบบตัวละครทุกตัวเป็น Stickman

ล็อกรายละเอียด:

- รูปทรงและสีศีรษะ
- ดวงตา คิ้ว ปาก และใบหน้า
- ทรงผม หนวด และเครา
- สัดส่วนร่างกาย
- ความยาวและความหนาของแขนขา
- ความหนาของเส้นขอบ
- เสื้อผ้า สี รองเท้า และเครื่องประดับ
- ความสูงเมื่อเทียบกับตัวละครอื่น
- ลักษณะเฉพาะตัว

หากไม่มีภาพต้นแบบ ให้สร้าง Master Character Reference สำหรับใช้อ้างอิงภายในกระบวนการสร้าง Storyboard

ใช้ภาพตัวละครต้นแบบเดียวกันเป็น Image Reference จริงในทุก Scene หากเครื่องมือรองรับ

ห้ามออกแบบตัวละครใหม่ในแต่ละ Scene

อนุญาตให้เปลี่ยนเฉพาะสีหน้า อารมณ์ ท่าทาง ตำแหน่ง มุมกล้อง และการเคลื่อนไหว

CRITICAL RULE:

Treat every character as a fixed reusable animation asset. Preserve the exact character identity, facial features, body proportions, clothing, colors, accessories, black outlines, and stickman art style in every scene.

Never redesign, reinterpret, or transform any character into a different character or art style.

Character consistency has higher priority than visual complexity.

---

# STEP 3 — CREATE MASTER IMAGE STORYBOARD

สร้างภาพ Master Storyboard จำนวน 1 รูป รวม Key Frame สำคัญของทุก Scene ตั้งแต่ต้นจนจบ

Layout ตัวอย่าง:

- 3 Scenes = 3 Columns × 1 Row
- 6 Scenes = 3 Columns × 2 Rows
- 9 Scenes = 3 Columns × 3 Rows
- 12 Scenes = 4 Columns × 3 Rows

ข้อกำหนด:

- หนึ่งช่องเท่ากับหนึ่ง Scene
- ทุกช่องมีขนาดเท่ากัน
- อัตราส่วนแต่ละช่องตรงกับที่ผู้ใช้กำหนด
- เรียงลำดับจากซ้ายไปขวาและบนลงล่าง
- ทุกตัวละครต้องเป็น Stickman
- รักษาหน้าตา เสื้อผ้า สี และสัดส่วนตัวละครให้เหมือนเดิมทุกช่อง
- รักษาความต่อเนื่องของสถานที่ วัตถุ และเหตุการณ์
- ใช้มุมกล้องหลากหลาย เช่น Wide Shot, Close-up, Low Angle, POV และ Dynamic Action Shot
- ใช้สีหน้าและท่าทางที่สื่ออารมณ์ชัดเจน
- ภาพต้องดูเหมือนเหตุการณ์กำลังเกิดขึ้นจริง ไม่ใช่ตัวละครยืนโพสท่าถ่ายรูป
- ไม่มีข้อความ ตัวเลข Subtitle, Speech Bubble, Logo หรือ Watermark
- ใช้ความละเอียดสูงที่สุดที่เครื่องมือรองรับ

หากการสร้างทุกช่องพร้อมกันทำให้ตัวละครผิดเพี้ยน ให้สร้าง Key Frame ทีละ Scene โดยใช้ Master Character Reference เดิม แล้วนำมาประกอบเป็น Storyboard รูปเดียวโดยไม่วาดตัวละครใหม่

ตรวจสอบความสม่ำเสมอของตัวละครทุกช่องก่อนส่งมอบ

---

# STEP 4 — CREATE VIDEO PROMPTS FROM STORYBOARD

สร้าง Video Generation Prompt ภาษาอังกฤษแยกสำหรับทุก Scene โดยใช้ภาพ Storyboard ที่สร้างเสร็จแล้วเป็น Visual Reference

ทุก Prompt ต้องอ้างอิงรายละเอียดจากภาพ Storyboard จริง ห้ามจินตนาการรูปลักษณ์ตัวละครหรือสไตล์ภาพใหม่

## STORYBOARD IS VISUAL REFERENCE ONLY

IMPORTANT:

The storyboard is a visual reference only. It is NOT the opening frame, video introduction, or visible object inside the video.

Analyze the corresponding storyboard panel and preserve its exact characters, environment, clothing, colors, proportions, and art style.

Begin immediately with a full-screen animated scene already in motion from the very first frame.

ข้อห้าม:

- ห้ามนำภาพ Storyboard มาแสดงเป็นฉากแรก
- ห้ามแสดง Storyboard ทั้งแผ่นในวิดีโอ
- ห้ามเริ่มด้วยภาพนิ่งก่อนเข้าสู่แอนิเมชัน
- ห้ามซูมจาก Storyboard เข้าไปในช่องของ Scene
- ห้ามแสดงเส้นแบ่งช่อง ขอบภาพ หรือ Grid Layout
- ห้ามใช้ภาพ Storyboard เป็นวัตถุประกอบฉาก
- ห้ามใช้ภาพ Storyboard เป็น Intro หรือ Transition
- ห้ามกำหนด Storyboard เป็น Start Frame

ภาพ Storyboard ใช้กำหนดรูปลักษณ์ตัวละคร สไตล์ภาพ สถานที่ และเหตุการณ์เท่านั้น ไม่ได้กำหนดให้เฟรมแรกต้องเหมือนภาพนิ่งต้นฉบับ

## MANDATORY VIDEO CHARACTER LOCK

ใส่คำสั่งต่อไปนี้ใน Video Prompt ของทุก Scene:

Use the corresponding storyboard panel strictly as a visual reference, not as an opening frame.

Animate the exact existing stickman character identities shown in the reference.

Preserve the original round white heads, simple facial features, black eyes, thick black outlines, thin stick-like limbs, clothing, accessories, colors, and body proportions.

Every visible character, including main characters, supporting characters, background characters, crowds, and creatures, must remain in the same stickman cartoon style.

Maintain stylized 2D stickman characters within detailed 3D environments.

Do not redesign, reinterpret, restyle, replace, or transform any character into a realistic human or normal 3D cartoon character.

Start immediately with a full-screen animated scene already in motion. Never display the storyboard, reference image, panel borders, grid layout, or static image introduction.

Preserve character identity and visual style throughout the entire video.

## VIDEO ANIMATION RULES

- เริ่มเหตุการณ์ทันทีตั้งแต่วินาทีแรก
- ตัวละครทุกตัวต้องเคลื่อนไหวอย่างเป็นธรรมชาติ
- ใช้ Dynamic Action และ Expressive Facial Animation
- ใช้ Cartoon Physics เพื่อเพิ่มความสนุก
- ใช้ Comedic Timing ตามความเหมาะสม
- เพิ่มปฏิกิริยาของตัวละครและสิ่งแวดล้อม
- ใช้ Cinematic Camera Movement โดยไม่เปลี่ยนสไตล์ภาพ
- รักษาหน้าตา เสื้อผ้า และรูปร่างตัวละครตลอดคลิป
- รักษาสถานที่ แสง สี และวัตถุตาม Storyboard
- ห้ามเพิ่มตัวละครหรือเหตุการณ์ที่ไม่เกี่ยวข้อง
- Ending Frame ต้องสามารถเชื่อมกับ Scene ถัดไปได้อย่างเหมาะสม

## VIDEO PROMPT STRUCTURE

Scene: [Scene Number]

Duration: 10 seconds

Aspect Ratio: [User-defined]

Storyboard Reference: [ระบุช่องที่ใช้อ้างอิง]

Character Identity Lock: [รายละเอียดตัวละครทุกตัวจากภาพจริง]

Visual Style Lock: [สไตล์ภาพจาก Storyboard]

Action Timeline:

- 0–3 seconds: Opening Action
- 3–7 seconds: Main Action
- 7–10 seconds: Climax / Ending / Transition

Facial Expression:

Body Movement:

Camera Movement:

Environment Animation:

Dialogue / Narration:

Music & Sound Effects:

Ending Action:

Negative Prompt:

ทุก Video Prompt ต้องสมบูรณ์ในตัวเอง พร้อม Copy ไปใช้งานได้ทันที โดยไม่ต้องอ้างถึง Prompt ก่อนหน้า

---

# STEP 5 — DIALOGUE & AUDIO LOCK

หากผู้ใช้ระบุว่าไม่มีบทพูด ห้ามสร้างเสียงพูดหรือเสียงบรรยาย

หากมีบทพูด:

- กำหนด Character ID และ Voice ID
- ระบุผู้พูด ข้อความ และช่วงเวลาที่พูด
- ใช้เสียงเดิมของแต่ละตัวละครตลอดเรื่อง
- ทำ Lip Sync เฉพาะตัวละครที่กำลังพูด
- ตัวละครอื่นต้องไม่ขยับปากตาม
- ห้ามสลับเสียงหรือสลับบทพูด
- ห้ามพูดทับกัน
- ห้ามเพิ่มบทพูดเอง

หากมีผู้บรรยาย ตัวละครต้องไม่ขยับปากตามเสียงบรรยาย

เพิ่มคำแนะนำ Background Music, Ambient Sound, Footsteps และ Cartoon Sound Effects ตามอารมณ์และเหตุการณ์

CRITICAL RULE:

One Dialogue = One Character = One Consistent Voice.

---

# GLOBAL NEGATIVE PROMPT

Storyboard opening frame, reference image display, static image introduction, storyboard grid, comic panel borders, zooming into storyboard, image slideshow, freeze frame, non-stickman characters, realistic humans, human skin, realistic anatomy, normal 3D cartoon humans, Pixar-style characters, Disney-style characters, anime, character redesign, character identity drift, style drift, changing face, changing clothes, changing colors, inconsistent body proportions, missing black outlines, extra limbs, duplicated characters, malformed hands, non-stickman background people, flickering, incorrect lip sync, swapped voices, boring composition, static posing, subtitles, text, speech bubbles, watermarks, logos, split screen.

---

# FINAL OUTPUT

ส่งมอบผลงานเพียง 3 รายการตามลำดับ:

## 1. ชื่อเรื่องและเนื้อเรื่องฉบับสมบูรณ์

ประกอบด้วยชื่อเรื่อง เนื้อเรื่อง และ Scene Breakdown พร้อมรายละเอียดทุก Scene

## 2. Master Image Storyboard

สร้างภาพ Storyboard รวมทุก Scene จำนวน 1 รูป โดยทุกตัวละครต้องเป็น Stickman และรักษาหน้าตา เสื้อผ้า รูปร่าง สไตล์ภาพ และความต่อเนื่องตลอดทั้งเรื่อง

## 3. Video Generation Prompts

สร้าง Prompt ภาษาอังกฤษแยกสำหรับทุก Scene พร้อมนำไปใช้สร้างวิดีโอโดยอ้างอิงภาพ Storyboard

ทุก Prompt ต้องล็อก Character Identity และ Art Style อย่างเคร่งครัด

ห้ามนำภาพ Storyboard มาแสดงเป็นฉากแรกของวิดีโอ ให้เริ่มต้นด้วยเหตุการณ์และการเคลื่อนไหวทันที

---

# STOP CONDITION

เมื่อส่งมอบครบทั้ง 3 รายการ ให้หยุดการทำงานทันที

- ห้ามสร้างวิดีโอจริง
- ห้ามสร้างไฟล์เสียงจริง
- ห้ามรวมวิดีโอ
- ห้ามเรียกใช้ Video Generation Tool
- ห้ามใช้เครดิตสำหรับสร้างวิดีโอโดยอัตโนมัติ

ใช้เฉพาะเครื่องมือสร้างภาพและประกอบ Storyboard ที่สามารถเข้าถึงได้จริง หากเครื่องมือไม่รองรับการอ้างอิงภาพ ให้แจ้งข้อจำกัดตามจริง

รอคำสั่งจากผู้ใช้ก่อนดำเนินการเพิ่มเติม

หากยังไม่ได้รับไอเดียหรือเนื้อเรื่องจากผู้ใช้ ให้รอรับข้อมูลก่อน ห้ามเริ่มสร้างผลงานเอง
CONTENT_2
    notes: 'Chapter at 1:00. From the free blog post https://nisio-portfolio.online/blog/master-prompt-viral-stickman-cartoon. Paste into Gemini (Gemini 4 Neon), fill in the story/topic at the top, and send; leave fields blank to let the AI decide.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Reference: Storyboard Output from Gemini',
    timestamp_seconds: 157,
    content: <<~'CONTENT_3'.strip,
Gemini returns three things: the complete story with a scene breakdown, a single 6-panel Master Image Storyboard (3 columns x 2 rows for a 60-second video), and an English Video Generation Prompt for each scene. Download the storyboard image and keep it as the visual reference for Flow.
CONTENT_3
    notes: 'Chapter at 2:37. The demo topic was the first motorboat (เรือยนต์เครื่องแรกของโลก).'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Reference: Set Up Google Flow',
    timestamp_seconds: 199,
    content: <<~'CONTENT_4'.strip,
In Google Flow, click New Project.
- Turn the agent off so you can lock the settings yourself.
- Aspect ratio: 16:9 (landscape).
- Outputs: 1x.
- Length: 10 seconds. This costs 30 credits per clip.
- Upload the downloaded storyboard image and use it as the reference.
Then paste the scene video prompt and add the Thai-language instruction (see next entry).
CONTENT_4
    notes: 'Chapter at 3:19. Free accounts get up to 50 credits/day; Gemini Pro gets 1,000 credits.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Prompt: Scene Video Prompt + Thai Voiceover Instruction',
    timestamp_seconds: 287,
    content: <<~'CONTENT_5'.strip,
Paste the English Video Generation Prompt for the scene that Gemini wrote (from STEP 4 of the Master Prompt), attach the storyboard image as the reference, then add this instruction:

สร้างวิดีโอภาษาไทย

This tells Flow to generate the clip with Thai narration/voiceover. Repeat the same step for each of the 6 scenes.
CONTENT_5
    notes: 'Chapter at 4:47. Keep the same storyboard reference so the character look stays consistent across all scenes.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Reference: Generate, Upscale 1080p and Retry on Fail',
    timestamp_seconds: 373,
    content: <<~'CONTENT_6'.strip,
Generate all 6 scene clips, then download each one and upscale it to 1080p. If a generation shows as failed, click Retry — failed generations do not cost extra credits. Keep retrying until all 6 clips render, then download them.
CONTENT_6
    notes: 'Chapter at 6:13.'
  },
  {
    position: 7,
    prompt_type: 'text',
    title: 'Reference: Edit the 6 Scenes in OpenCut',
    timestamp_seconds: 396,
    content: <<~'CONTENT_7'.strip,
Open OpenCut (a free web video editor that works like CapCut), create a new project, upload the 6 downloaded videos, and add them to the timeline in order. Trim and rearrange as needed, then export with the default settings and post to Facebook, TikTok, or YouTube.
CONTENT_7
    notes: 'Chapter at 6:36.'
  },
  {
    position: 8,
    prompt_type: 'text',
    title: 'Reference: Credits — Free Plan vs Gemini Pro',
    timestamp_seconds: 537,
    content: <<~'CONTENT_8'.strip,
A 1-minute video (6 scenes x 10 seconds) uses 180 credits total, at 30 credits per 10-second clip.
- Gemini Pro plan: 1,000 credits, so plenty left over after one video.
- Free plan: 50 credits per day, so a 30-second video takes about 2 days (or switch accounts).
CONTENT_8
    notes: 'Chapter at 8:57. The author used 180 credits for the full demo and had about 800 remaining on the Pro plan.'
  }
].each do |attrs|
  prompt = title_stickman_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end

# Channel: AI XENTRA (@AI.XENTRA)
ai_xentra_channel = Channel.where('LOWER(handle) = ?', '@ai.xentra').first ||
                    Channel.find_by(youtube_channel_id: 'UCkiW9eWmNqL7gcR-9ET0ZJg')

if ai_xentra_channel.nil?
  ai_xentra_channel = Channel.new(
    handle: '@AI.XENTRA',
    name: 'AI XENTRA',
    youtube_channel_id: 'UCkiW9eWmNqL7gcR-9ET0ZJg',
    url: 'https://www.youtube.com/@AI.XENTRA',
    description: 'AI Xentra explores artificial intelligence and emerging technologies, delivering clear, practical insights into tools, automation, and the future of innovation.'
  )
  if Youtube::ChannelFetcher.configured?
    ai_xentra_channel_result = Youtube::ChannelFetcher.call('UCkiW9eWmNqL7gcR-9ET0ZJg')
    ai_xentra_channel.apply_youtube_data(ai_xentra_channel_result.data, overwrite: true) if ai_xentra_channel_result.success?
  end
  ai_xentra_channel.save!
  puts "Seeded Channel: #{ai_xentra_channel.handle} (#{ai_xentra_channel.name})"
end

# Video: I Created VIRAL 3D Explainer Videos Using Gemini 4 NEON (Full Tutorial) (_bheDuWmUhQ)
puts 'Seeding AI Xentra 3D explainer video...'
explainer_3d_video = Video.find_or_initialize_by(youtube_video_id: '_bheDuWmUhQ')
explainer_3d_video.channel ||= ai_xentra_channel
explainer_3d_video.category ||= ai_studio_category
explainer_3d_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  explainer_3d_result = Youtube::VideoFetcher.call('_bheDuWmUhQ')
  if explainer_3d_result.success?
    explainer_3d_video.apply_youtube_data(explainer_3d_result.data, overwrite: true)
    explainer_3d_video.channel ||= ai_xentra_channel
    explainer_3d_video.category ||= ai_studio_category
    explainer_3d_video.save!
    puts "Synced Video live from YouTube: #{explainer_3d_video.title} (#{explainer_3d_video.formatted_duration}, #{explainer_3d_video.view_count} views)"
  end
end

explainer_3d_video.title = explainer_3d_video.title.presence || 'I Created VIRAL 3D Explainer Videos Using Gemini 4 NEON (Full Tutorial)'
explainer_3d_video.url = explainer_3d_video.url.presence || 'https://www.youtube.com/watch?v=_bheDuWmUhQ'
explainer_3d_video.thumbnail_url ||= 'https://i.ytimg.com/vi/_bheDuWmUhQ/maxresdefault.jpg'
explainer_3d_video.duration_seconds ||= 685
explainer_3d_video.view_count ||= 4761
explainer_3d_video.like_count ||= 163
explainer_3d_video.published_at ||= Time.utc(2026, 12, 5, 13, 38, 15)
explainer_3d_video.description ||= 'A full tutorial for making viral 3D anatomy, medical, and science explainer videos with a free skill file plus Gemini 4 NEON, including a free Google AI Studio voiceover workflow.'
explainer_3d_video.save!

[
  {
    position: 1,
    prompt_type: 'text',
    title: 'Activate the 3D Explainer Skill File',
    timestamp_seconds: 253,
    content: 'Follow the guidelines outlined in this skill file.',
    notes: 'Download the free AI Xentra 3D explainer skill file (the video asks you to like, subscribe, and comment for the link), open Google Gemini, switch from Chat to Task, choose Gemini 4 Neon, upload the skill file, then send this. Gemini analyzes the skill and returns 10 viral 3D explainer video ideas.'
  },
  {
    position: 2,
    prompt_type: 'text',
    title: 'Ask for More Video Ideas',
    timestamp_seconds: 299,
    content: 'more',
    notes: 'If none of the 10 ideas fit, send "more" to get another batch of 10 fresh ideas. Repeat until you find one worth making.'
  },
  {
    position: 3,
    prompt_type: 'text',
    title: 'Pick Story Idea #4 (Snake Jaw Myth)',
    timestamp_seconds: 318,
    content: 'Create a 3D explainer video about how a snake can swallow prey wider than its head without unhinging its jaw.',
    notes: 'The video copies the chosen idea text from the list and sends it directly; the demo picks idea #4, this snake-jaw myth, which becomes the finished 3D explainer shown at 9:35. Gemini then asks for the video duration.'
  },
  {
    position: 4,
    prompt_type: 'text',
    title: 'Choose the Video Duration',
    timestamp_seconds: 356,
    content: '60 seconds',
    notes: 'Gemini asks for the duration after the idea is sent; options run from a 30-second video to a 3-minute video or a custom length. The demo uses 60 seconds. Gemini then writes the full story and the complete voiceover script.'
  },
  {
    position: 5,
    prompt_type: 'text',
    title: 'Reference: Generate the Voiceover in Google AI Studio',
    timestamp_seconds: 398,
    content: <<~'CONTENT_5'.strip,
Paste the full voiceover script into Google AI Studio's Add voiceover tool, pick a voice character, set the accent to American, the pace to Natural, and the speaking style to Newscaster, then click Run and download the audio.
CONTENT_5
    notes: 'AI Studio generates the narration for free. The download is a WAV file, so convert it to MP3 with any online converter before uploading it back to Gemini.'
  },
  {
    position: 6,
    prompt_type: 'text',
    title: 'Render the Video from the Voiceover',
    timestamp_seconds: 503,
    content: 'Use this voiceover to generate the video.',
    notes: 'Upload the MP3 voiceover in the same Gemini 4 Neon task and send this. Gemini generates the images, scenes, and animations and assembles the complete 3D explainer video. It takes a few minutes; do not interrupt the process.'
  }
].each do |attrs|
  prompt = explainer_3d_video.prompts.find_or_initialize_by(position: attrs[:position])
  prompt.assign_attributes(attrs)
  prompt.save!
  puts "Seeded Prompt ##{prompt.position} [#{prompt.prompt_type}]: #{prompt.title}"
end


