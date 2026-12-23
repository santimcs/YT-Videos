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
- Columns: `youtube_video_id` (unique 11-char ID, auto-extracted from watch/`youtu.be`/Shorts URLs), `title`, `url`, `thumbnail_url`, `description`, `published_at`, `duration_seconds`, `view_count`, `like_count`, `comment_count`, `watch_status` (`to_watch` | `watching` | `completed`), `watch_completed_at` (auto-synced with `watch_status`), `stars` (`1..5`, nullable), `last_synced_at`.

### `prompts` (Library — Unified Table)
- Single unified table with `prompt_type` (`text` | `image`) rather than separate text/image tables.
- Associations: `belongs_to :video`.
- Columns: `position`, `prompt_type`, `title`, `content`, `image_url`, `timestamp_seconds` (accepts `mm:ss` via `timestamp_input` and links directly to `youtube.com/watch?v=...&t=...s`), `notes`.
- Image entries support both `image_url` and local file uploads saved to `public/uploads/prompts/` (no ActiveStorage dependency).

### `generated_videos` (Library — Flat AWS S3 MP4 Catalog)
- Associations: `belongs_to :video` (`Video` has `has_many :generated_videos, dependent: :destroy`).
- Columns: `video_id`, `mp4_filename` (unique case-insensitively, defaults to `MP4 - <youtube_video_id>.mp4`), `skill_filename` (defaults to `SKILL - <youtube_video_id>.md`), `prompts_filename` (optional, defaults to `PROMPTS - <youtube_video_id>.html`), `title` (optional override for YouTube title), `notes`.
- Exports: CSV catalog (`mp4_catalog.csv` via `Exports::GeneratedVideosCsvBuilder`), per-video self-contained HTML+CSS+JS prompt editor (`PROMPTS - <video_id>.html` via `Exports::VideoPromptsHtmlBuilder`), and standalone Photo-Viewer-style gallery (`public/mp4-viewer/index.html`) designed for a single flat AWS S3 folder.

### Sidebar Navigation
- Flat active navigation list (`Channels`, `Videos`, `Prompts`, `Categories`, `MP4 Library`) without `Master Data` / `Library` section label rows to save space.
- **Watchlist** and **Study Notes** placeholders were intentionally removed until needed.

## 3. YouTube Data API v3 Services
- `app/services/youtube/channel_fetcher.rb`: `Youtube::ChannelFetcher` fetches channel snippet + statistics by `@handle`, URL, or `UC...` ID.
- `app/services/youtube/video_fetcher.rb`: `Youtube::VideoFetcher` fetches video snippet + ISO 8601 duration + statistics by watch URL or 11-char ID, and matches existing `Channel` records on lookup.
- Both gracefully fall back to manual entry when no API key is configured.

## 4. Database Source of Truth & `db/seeds.rb`
- **Live source of truth**: `db/development.sqlite3` (backed up and restored between machines) holds the user's real library, including deletions, stars, and watch status.
- **Never run `bundle exec rails db:seed` (or `FORCE_SEED=1`) on an existing/restored database.** `db/seeds.rb` is only for bootstrapping an empty database and has a safety lock that skips execution whenever `Channel.exists? || Video.exists?`.
- **Adding new records**: When adding new channels, videos, or prompts, insert them directly into SQLite (via `bundle exec rails runner` or a targeted script) instead of re-running `db/seeds.rb`.
- Keep individual channel/video/prompt inventories out of `AGENTS.md` to keep prompt context small and save tokens; query SQLite via `rails runner` when needed.
- On a fresh empty DB, `db/seeds.rb` skips live YouTube Data API v3 calls by default to preserve API quota (use `SYNC_YOUTUBE=1 bundle exec rails db:seed` only when intentionally fetching live metadata on a fresh seed).

## 5. Common Commands
- Start server on port `4444`: `bundle exec rails server`
- Run full Minitest suite (60 tests, single-worker SQLite): `bundle exec rails test`
- Run migrations: `bundle exec rails db:migrate`
- Bootstrap an empty database only: `bundle exec rails db:seed` (automatically skipped if the DB already has channels/videos; do not bypass with `FORCE_SEED=1` on a live/restored DB)
