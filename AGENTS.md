# YT-Videos — Project Context & Handoff Guide

## 1. Purpose & Stack
- **Goal**: Personal YouTube research & video library manager (track YouTube channels, topic categories, videos, and extracted text/image prompts).
- **Stack**: Ruby on Rails `6.1.7` + SQLite, running on Windows Ruby `2.6.6` (`C:\Ruby26-x64`).
- **UI**: Server-rendered ERB views with a clean Dashboard App Shell and custom CSS via Rails Asset Pipeline (`app/assets/stylesheets/application.css`). Intentionally avoids Webpacker/Node bundling and uses standard HTML `button_to` forms for mutations.
- **Default Port**: `4444` (configured in `config/puma.rb` and `ENV['PORT'] ||= '4444'` in `config/boot.rb` because port `3000` is used by another app).
- **Boot Fix**: `config/boot.rb` explicitly calls `require 'logger'` before `bootsnap/setup` (prevents `ActiveSupport::LoggerThreadSafeLevel::Logger` NameError with `concurrent-ruby 1.3.5+`) and loads `.env` outside `RAILS_ENV=test`.
- **Auth & Secrets**: Single-user local app (no login). `YOUTUBE_DEVELOPER_KEY` (or `YOUTUBE_API_KEY`) is stored in gitignored `.env` (see `.env.example`). Never commit `.env`, `config/master.key`, or `db/*.sqlite3`.

## 2. Agreed Schema & Design Decisions

### `channels` (Master Data)
- Columns: `handle` (unique case-insensitively, normalized with `@`), `name`, `url` (auto-built from handle), `youtube_channel_id` (unique), `description`, `status` (`active` | `paused` | `archived`), `priority` (`high` | `medium` | `low`), `subscriber_count`, `video_count`, `last_synced_at`.
- Intentionally **no `category` column** (categories live in the `categories` table) and **no `notes` column** (removed per user decision).
- `Sync from YouTube` refreshes YouTube metadata while preserving `status` and `priority`.

### `categories` (Master Data)
- Columns: `name` (required, unique case-insensitively) and `description` (validated to **50 words or fewer**, with live word counter in the form).
- Created to classify topics such as `Google AI Studio` and `Antigravity` into distinct groups.

### `videos` (Library)
- Associations: `belongs_to :channel`, `belongs_to :category, optional: true`, `has_many :prompts, dependent: :destroy`.
- Columns: `youtube_video_id` (unique 11-char ID, auto-extracted from watch/`youtu.be`/Shorts URLs), `title`, `url`, `thumbnail_url`, `description`, `published_at`, `duration_seconds`, `view_count`, `like_count`, `comment_count`, `watch_status` (`to_watch` | `watching` | `completed`), `last_synced_at`.

### `prompts` (Library — Unified Table)
- Single unified table with `prompt_type` (`text` | `image`) rather than separate text/image tables.
- Associations: `belongs_to :video`.
- Columns: `position`, `prompt_type`, `title`, `content`, `image_url`, `timestamp_seconds` (accepts `mm:ss` via `timestamp_input` and links directly to `youtube.com/watch?v=...&t=...s`), `notes`.
- Image entries support both `image_url` and local file uploads saved to `public/uploads/prompts/` (no ActiveStorage dependency).

### Sidebar Navigation
- Flat active navigation list (`Channels`, `Categories`, `Videos`, `Prompts`) without `Master Data` / `Library` section label rows to save space.
- **Watchlist** and **Study Notes** placeholders were intentionally removed until needed.

## 3. YouTube Data API v3 Services
- `app/services/youtube/channel_fetcher.rb`: `Youtube::ChannelFetcher` fetches channel snippet + statistics by `@handle`, URL, or `UC...` ID.
- `app/services/youtube/video_fetcher.rb`: `Youtube::VideoFetcher` fetches video snippet + ISO 8601 duration + statistics by watch URL or 11-char ID, and matches existing `Channel` records on lookup.
- Both gracefully fall back to manual entry when no API key is configured.

## 4. Seeded Baseline Data (`db/seeds.rb`)
- **Channels**: `@Simpletivity` (`UCAp3b6zIvS8ct4yci-GwxIg`), `@Ratana-Nova` (`UCdZs44_6Xh_SMoliCaMj9og`), `@Marshallai` (`UCRAMOlL5lGXi_PRFvMzOa8g`), `@thelizaai` (`UCIknpu_RrTALstlqbq7zYvg`), `@AI2Play` (`UCULYTrFvN-HXakYXMHclCzQ`).
- **Categories**: `Google AI Studio`, `Antigravity`.
- **Videos & Prompts**:
  1. `tk4Ljz9p-UI` (*Add THIS Before Every AI Prompt!*) under `@Simpletivity` — 4 prompts: Prompt 1 (`text`, `0:29`), Image 1 (`image`, `1:02`), Prompt 2 (`text`, `2:07` + `/a` clarifying questions + 5 answers at `5:04`), Image 2 (`image`, `5:05`).
  2. `5eqn1MnffLg` (*Stop installing AI skills by hand (Claude Code + Antigravity) | EP2*) under `@Ratana-Nova`, category `Antigravity` — 4 text prompts (`2:18`, `3:28`, `3:44`, `5:09`).
  3. `q-byvKZSEn0` (*Create Viral Historical Animated Shorts With FREE AI Skill (Full Tutorial).*) under `@Marshallai` — 4 text prompts (`1:13`, `1:32`, `1:35`, `2:41`).
  4. `l2LzqRTeGc0` (*I Made VIRAL Paper Animation Videos Using Gemini 4 Neon (FREE Skill File)*) under `@thelizaai` — 6 text prompts (`3:06`, `3:45`, `3:50`, `3:58`, `4:21`, `4:38`).
  5. `Q4jdvtrZzpI` (*How to use Gemini Tasks - Tutorial for Beginners*) under `@Simpletivity` — 2 text prompts (`3:04`, `6:27`).
  6. `Gb2338YH_d8` (*Gemini Skills: Full Tutorial for Beginners + Free Skills*) under `@AI2Play` — 10 text prompts (`2:22`, `4:01`, `4:36`, `4:52`, `6:41`, `6:56`, `7:14`, `8:55`, `10:25`, `10:36`).
  7. `-jWRjgzTXpI` (*Invent Creatures That Don't Exist: 4 Free Gemini Skills*) under `@AI2Play` — 9 text prompts (`2:16`, `3:11`, `3:41`, `4:06`, `4:27`, `5:52`, `6:10`, `6:45`, `7:08`).

## 5. Common Commands
- Start server on port `4444`: `bundle exec rails server`
- Run full Minitest suite (40 tests, single-worker SQLite): `bundle exec rails test`
- Migrate & seed: `bundle exec rails db:migrate db:seed`
