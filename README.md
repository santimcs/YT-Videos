# YT-Videos

Personal YouTube research & video library manager built with **Ruby on Rails 6.1** and **SQLite**.

## Features Implemented

- **Dashboard App Shell**: Clean sidebar layout with **Master Data** (**Channels**, **Categories**) and **Library** (**Videos**, **Prompts**).
- **Channel Master CRUD**: Create, view, edit, search, filter by status, sort (priority, subscribers, videos, name, recent), Archive/Restore, and permanent Delete, with live YouTube Data API v3 lookup (`POST /channels/lookup`) and Sync (`POST /channels/:id/sync`).
- **Category Master CRUD**: Organize topics (`Google AI Studio`, `Antigravity`, etc.) with unique names and concise descriptions (validated to 50 words or fewer, with live word counter).
- **Videos Library CRUD**: Track YouTube videos linked to Channels and Categories, with live YouTube Data API v3 video lookup (`POST /videos/lookup`), Sync (`POST /videos/:id/sync`), duration/views/likes tracking, and watch status.
- **Unified Prompts & Images CRUD**: Single `prompts` table with `prompt_type` (`text` | `image`), sequential ordering, clickable YouTube timestamp jumps (`mm:ss`), and local image upload or image URL previews.
- **Seeded Baseline (`db/seeds.rb`)**:
  - Channels: `@Simpletivity`, `@Ratana-Nova`
  - Categories: `Google AI Studio`, `Antigravity`
  - Videos & Prompts: `tk4Ljz9p-UI` (2 text prompts + 2 image entries) and `5eqn1MnffLg` (4 text prompts)

## Setup on Another PC

1. Clone the repository:
   ```powershell
   git clone https://github.com/santimcs/YT-Videos.git
   cd YT-Videos
   ```

2. Configure your YouTube Data API v3 key in `.env` (copy from `.env.example`):
   ```env
   YOUTUBE_DEVELOPER_KEY=your_key_here
   ```
   *(Both `YOUTUBE_DEVELOPER_KEY` and `YOUTUBE_API_KEY` are supported. `.env` is gitignored and never pushed to GitHub.)*

3. Install gems, migrate SQLite, and seed data:
   ```powershell
   bundle install
   bundle exec rails db:migrate db:seed
   ```

4. Start the server (configured to port `4444` by default):
   ```powershell
   bundle exec rails server
   ```
   Then open http://localhost:4444.

5. Run the test suite:
   ```powershell
   bundle exec rails test
   ```
