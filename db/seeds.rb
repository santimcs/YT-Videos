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

puts 'Seeding YT-Videos Video & Prompts for Gb2338YH_d8...'

skills_video = Video.find_or_initialize_by(youtube_video_id: 'Gb2338YH_d8')
skills_video.channel ||= ai2play_channel
skills_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  skills_result = Youtube::VideoFetcher.call('Gb2338YH_d8')
  if skills_result.success?
    skills_video.apply_youtube_data(skills_result.data, overwrite: true)
    skills_video.channel ||= ai2play_channel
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
creatures_video.watch_status ||= 'to_watch'

if Youtube::ChannelFetcher.configured?
  creatures_result = Youtube::VideoFetcher.call('-jWRjgzTXpI')
  if creatures_result.success?
    creatures_video.apply_youtube_data(creatures_result.data, overwrite: true)
    creatures_video.channel ||= ai2play_channel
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
