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
historical_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  hist_result = Youtube::VideoFetcher.call('q-byvKZSEn0')
  if hist_result.success?
    historical_video.apply_youtube_data(hist_result.data, overwrite: true)
    historical_video.channel ||= marshallai_channel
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
paper_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  paper_result = Youtube::VideoFetcher.call('l2LzqRTeGc0')
  if paper_result.success?
    paper_video.apply_youtube_data(paper_result.data, overwrite: true)
    paper_video.channel ||= lizaai_channel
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
tasks_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  tasks_result = Youtube::VideoFetcher.call('Q4jdvtrZzpI')
  if tasks_result.success?
    tasks_video.apply_youtube_data(tasks_result.data, overwrite: true)
    tasks_video.channel ||= simpletivity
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
