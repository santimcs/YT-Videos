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
- **Channels**: `@Simpletivity` (`UCAp3b6zIvS8ct4yci-GwxIg`), `@Ratana-Nova` (`UCdZs44_6Xh_SMoliCaMj9og`), `@Marshallai` (`UCRAMOlL5lGXi_PRFvMzOa8g`), `@thelizaai` (`UCIknpu_RrTALstlqbq7zYvg`), `@AI2Play` (`UCULYTrFvN-HXakYXMHclCzQ`), `@oopcoders9377` (`UCqtKLBlLNC2Qn-ZfRPaFRZQ`), `@boombignose` (`UCgohRnUh6hCVP6aKnygi-dg`), `@pauljlipsky` (`UCmeU2DYiVy80wMBGZzEWnbw`), `@peteryangyt` (`UCnpBg7yqNauHtlNSpOl5-cg`), `@iamaimaster` (`UC0yHbz4OxdQFwmVX2BBQqLg`), `@thedastoncorporation` (`UCHAK7aZbWd24P5pdvCNa4Og`), `@designlifewithai` (`UCtYAXV1N6ZTbGfbKWt2nN9g`), `@ericwtech` (`UCOXRjenlq9PmlTqd_JhAbMQ`), `@jamesnocode` (`UCDOUnLypYZFVGjB70QkR8ZQ`), `@futurepedia_io` (`UC_RovKmk0OCbuZjA8f08opw`), `@teacherstech` (`UCO66zvpQorlNfs_7hFCfmaw`), `@suryakunju` (`UCz80JEs56coMRDd5OzYe_lw`), `@caroline` (`UClv1BqvwFQRBClGwvaFcKLQ`), `@jonmacai` (`UCVLKdNuEVq3dxNCU2EMxqOg`), `@JonMac` (`UC21BTzNwbWbQF4d22iq950w`), `@juliangoldieseo` (`UCGpsgNbzdF7BECCVbB1COHw`), `@kevinstratvert` (`UCfJT_eYDTmDE-ovKaxVE1ig`), `@nerdupcommunity` (`UCNAp3ihoUg5jlbr_vCEZ3MA`), `@imangadzhi` (`UCQ4FNww3XoNgqIlkBqEAVCg`), `@evanburgeraisystems` (`UCP5kzvp_AUuNLdCFWoQjLFw`), `@googleantigravity` (`UC_eVxIPHFZm7oF_gET0x-8Q`), `@ranasvfx` (`UCWtG2h1I4hyUudSsIBw1cwA`), `@alexfinnofficial` (`UCfQNB91qRP_5ILeu_S_bSkg`), `@tool_drop_1` (`UCReBnbhIyvummwBRMbRKLtQ`), `@tasiacustode` (`UCNQbF87QPV685oFnHxb0zPg`), `@promptblueprint` (`UCTBXYgMUEN-EPl9f5TzOwVA`), `@yurisouza-26` (`UCozD7Ixle3TlbxWemsU_Gsw`), `@dan-buica` (`UCUfWianbIoAb9ji-XrMtTcw`), `@ailockup` (`UC2Jl-LpV_J8l-az2GNG3VUQ`), `@bigwizmedia` (`UCim8nS9qSKA1r7NMWrSL-JQ`), `@desireshoping` (`UCaKuQ2rqX9SufWU2G-FrWzQ`), `@theaitoolboxchannel` (`UCmxifChwsfWA4E9FhQgQ78Q`), `@incomestreamsurfers` (`UCctL30i8tVgSS9A37Q532eg`), `@ericsogood_` (`UCIF0N1bRt-GuhvvhOXkKXsA`), `@octokloof` (`UCdqOdd7ikkf1dJSZjq-syoQ`), `@aiaugmented` (`UCv0KS_Ux9Xp7V45TcqCVM4w`), `@aiquestofficial` (`UCDuTghxm8Ac_UFj7sw-Va3A`), `@mervinpraison` (`UCWTyktbw5JYoSBduu8LsBgQ`), `@siddhcut` (`UCMNV7ktfnNBVuRPxq67ZT-g`), `@mohsindecodestech` (`UCt1r_0y20tEcLxIQMiFHaKA`), `@WebTechKnowledge` (`UCeNYDojo4nU2sbHz1sMsBXw`), `@ai_without_the_noise` (`UC6SCjxCBeqwGgWtdw32BNgg`), `@iampauljames` (`UCj2zirDn1hkPKSARbARfeQw`), `@wrightmode` (`UCa8MNaxyYOo7Z--L6STLWLw`), `@vaibhavsisinty` (`UClXAalunTPaX1YV185DWUeg`), `@successwithsam` (`UCLI_f0zfE2Q9EWoJe_cAwRw`), `@getfreeaistack` (`UCJnjVPKOUaICpbbqi2dFDMw`), `@thecodingkat` (`UCzb1f5ELUQqGgsAxLBgLBLQ`), `@james-layne` (`UCVh85S_5qlYCUCkRM-vf8Tg`), `@tengencyai` (`UCic8nWiIted8DlNl9srbcSg`), `@miromotions` (`UCcu92lwn4VLVByZhpvWDEnQ`), `@nextstepyt` (`UCesguRPi-VQ4tJEHVOfMumg`), `@infobuzztechh` (`UCeXefExX5nEW6o84vO4_DTw`), `@claydesk` (`UCqtyfC2dK5gmoQZuuIbGjgA`).
- **Categories**: `Google AI Studio`, `Antigravity`.
- **Videos & Prompts**:
  1. `tk4Ljz9p-UI` (*Add THIS Before Every AI Prompt!*) under `@Simpletivity` — 4 prompts: Prompt 1 (`text`, `0:29`), Image 1 (`image`, `1:02`), Prompt 2 (`text`, `2:07` + `/a` clarifying questions + 5 answers at `5:04`), Image 2 (`image`, `5:05`).
  2. `5eqn1MnffLg` (*Stop installing AI skills by hand (Claude Code + Antigravity) | EP2*) under `@Ratana-Nova`, category `Antigravity` — 4 text prompts (`2:18`, `3:28`, `3:44`, `5:09`).
  3. `q-byvKZSEn0` (*Create Viral Historical Animated Shorts With FREE AI Skill (Full Tutorial).*) under `@Marshallai` — 4 text prompts (`1:13`, `1:32`, `1:35`, `2:41`).
  4. `l2LzqRTeGc0` (*I Made VIRAL Paper Animation Videos Using Gemini 4 Neon (FREE Skill File)*) under `@thelizaai` — 6 text prompts (`3:06`, `3:45`, `3:50`, `3:58`, `4:21`, `4:38`).
  5. `Q4jdvtrZzpI` (*How to use Gemini Tasks - Tutorial for Beginners*) under `@Simpletivity` — 2 text prompts (`3:04`, `6:27`).
  6. `Gb2338YH_d8` (*Gemini Skills: Full Tutorial for Beginners + Free Skills*) under `@AI2Play` — 10 text prompts (`2:22`, `4:01`, `4:36`, `4:52`, `6:41`, `6:56`, `7:14`, `8:55`, `10:25`, `10:36`).
  7. `-jWRjgzTXpI` (*Invent Creatures That Don't Exist: 4 Free Gemini Skills*) under `@AI2Play` — 9 text prompts (`2:16`, `3:11`, `3:41`, `4:06`, `4:27`, `5:52`, `6:10`, `6:45`, `7:08`).
  8. `gV9s4FMi7_Q` (*I Made 3D Animated Shorts Using ONLY OpenCode, 100% FREE (FREE Skill File)*) under `@thelizaai` — 5 text prompts (`3:07`, `3:33`, `4:08`, `4:18`, `4:37`).
  9. `nP8n-iOhauQ` (*Gemini Skills Explained: Find, Use, and Create Custom Skills*) under `@oopcoders9377` — 7 text prompts (`2:20`, `3:51`, `4:50`, `5:24`, `6:31`, `8:16`, `11:03`).
  10. `irq-elQEHuY` (*Google Antigravity 2.0 Slash Commands Explained (Beginner's Guide)*) under `@oopcoders9377`, category `Antigravity` — 8 text prompts (`3:12`, `5:19`, `7:58`, `10:41`, `12:31`, `14:03`, `15:46`, `16:22`).
  11. `2rp-YftpafY` (*I Made "What If You Were Born" Videos With Gemini 4 Neon (Free Skill)*) under `@Marshallai` — 3 text prompts (`3:53`, `5:22`, `6:34`).
  12. `Tx_UzNuy1_I` (*ปูพื้นฐาน Local AI ใช้กับ Google Antigravity จบในคลิปเดียว*) under `@boombignose`, category `Antigravity` — 4 text prompts (`13:09`, `18:02`, `33:36`, `35:52`).
  13. `8usZww0acZk` (*Google Antigravity โหมด Swarm! ให้ AI หลายตัวช่วยสร้างแอปขายของ*) under `@boombignose`, category `Antigravity` — 4 text prompts (`5:32`, `11:46`, `12:51`, `15:27`).
  14. `dSFTpEvyNzo` (*ทำวิดีโอ ASCII ด้วย Google Antigravity อัตโนมัติ*) under `@boombignose`, category `Antigravity` — 4 text prompts (`6:59`, `10:14`, `13:39`, `15:59`).
  15. `xHX1Bs7lTPM` (*สอนทำ LINE MINI App ด้วย Google Antigravity IDE*) under `@boombignose`, category `Antigravity` — 2 text prompts (`3:41`, `4:29`).
  16. `oeNGgRFsbxY` (*Google Just Released The Ultimate Skill For Neon*) under `@pauljlipsky`, category `Antigravity` — 6 text prompts (`0:38`, `2:10`, `3:01`, `3:42`, `8:27`, `9:04`).
  17. `UXJWm_SRauY` (*How To Use The New Google Gemini (in 2026)*) under `@pauljlipsky` — 6 text prompts (`0:44`, `2:38`, `5:28`, `7:08`, `7:29`, `8:04`).
  18. `QDLAhBVF_6g` (*Google AI Studio is Way Underrated (Free Course)*) under `@pauljlipsky`, category `Google AI Studio` — 6 text prompts (`8:20`, `13:33`, `14:44`, `17:37`, `22:35`, `24:02`).
  19. `7I8B7CQky0Y` (*Learn 95% of Google Antigravity in 17 Minutes (with Gemini 4 Neon)*) under `@peteryangyt`, category `Antigravity` — 14 text prompts (`3:42`, `5:02`, `6:22`, `7:02`, `7:44`, `8:12`, `8:27`, `9:26`, `10:03`, `10:29`, `12:18`, `12:55`, `13:08`, `14:59`).
  20. `iYIWuI5WfUo` (*I Tested Gemini 4 Neon vs Claude Opus 5.5 (Full Breakdown)*) under `@peteryangyt` — 6 text prompts (`2:34`, `3:57`, `6:06`, `8:17`, `12:45`, `13:52`).
  21. `P-XDIa4hHLw` (*FULL Gemini Course for Beginners in 2026! (Become a PRO!)*) under `@iamaimaster` — 20 text prompts (`25:15`, `28:28`, `30:01`, `32:07`, `37:25`, `38:12`, `40:09`, `43:27`, `49:30`, `52:46`, `54:47`, `1:05:11`, `1:09:29`, `1:09:54`, `1:15:14`, `1:25:37`, `1:28:48`, `1:30:55`, `1:35:24`, `1:37:03`).
  22. `SU_Wva8gn-U` (*How to Automatically Organize Google Drive with Gemini AI (Full Tutorial)*) under `@thedastoncorporation` — 2 text prompts (`2:58`, `3:00`).
  23. `2VnzZ0vh6o8` (*Google Antigravity Is FREE: Automate Your Entire Workflow!*) under `@designlifewithai`, category `Antigravity` — 4 text prompts (`2:24`, `4:29`, `5:57`, `7:04`).
  24. `-fO4nnOyIpM` (*Google Antigravity 2.0 Is a Game Changer (3 BIG Features)*) under `@ericwtech`, category `Antigravity` — 4 text prompts (`5:27`, `6:11`, `8:43`, `10:20`).
  25. `KUtFranDRaw` (*Learn 90% of the NEW Google Antigravity in 20 Minutes (2026 Update)*) under `@jamesnocode`, category `Antigravity` — 5 text prompts (`14:39`, `15:43`, `16:08`, `17:22`, `17:44`).
  26. `sLeTVLS5jmc` (*33 Google AI Features You Won't Believe are Free*) under `@futurepedia_io` — 14 text prompts (`0:49`, `1:49`, `2:44`, `9:22`, `10:16`, `12:53`, `13:02`, `14:15`, `14:38`, `15:14`, `20:21`, `23:51`, `24:17`, `24:48`).
  27. `stp5ht7GHac` (*How to Use Google Antigravity Step by Step (It Builds More Than Apps)*) under `@teacherstech`, category `Antigravity` — 11 text prompts (`5:16`, `8:59`, `9:34`, `9:44`, `9:58`, `10:53`, `11:24`, `12:02`, `12:23`, `13:44`, `15:00`).
  28. `Ypgy7hqucQ0` (*10 Google Antigravity Features Most People Never Turn On*) under `@suryakunju`, category `Antigravity` — 12 text prompts (`2:03`, `2:21`, `4:17`, `5:22`, `6:03`, `6:56`, `7:11`, `7:45`, `8:12`, `8:56`, `9:40`, `10:17`).
  29. `yryAjUqNP1s` (*Google AI Studio or Antigravity? Comparison & Rogue AI Risks*) under `@caroline` — 3 text prompts (`3:44`, `4:41`, `6:43`).
  30. `TlZK_qF2qCI` (*I Tested Gemini 4 Neon on 5 Real Jobs. It's Scary Good (and Cheap)*) under `@jonmacai` — 5 text prompts (`6:42`, `8:59`, `10:53`, `13:04`, `15:19`).
  31. `HH3A8PgYpwU` (*Master Antigravity + Gemini Neon in 15 min (Full Tutorial)*) under `@jonmacai`, category `Antigravity` — 11 text prompts (`3:59`, `5:20`, `6:25`, `7:39`, `8:30`, `10:16`, `10:43`, `10:51`, `12:45`, `12:56`, `14:11`).
  32. `Pm8-KmjH52E` (*Antigravity’s NEW Swarm Mode Is INSANE!*) under `@juliangoldieseo`, category `Antigravity` — 4 text prompts (`2:13`, `4:15`, `5:30`, `7:57`).
  33. `PDMcpthR88U` (*How to Use Google Gemini Al (Full Tutorial)*) under `@kevinstratvert` — 11 text prompts (`0:46`, `2:09`, `2:35`, `3:19`, `4:01`, `4:47`, `5:28`, `5:58`, `6:47`, `7:03`, `9:00`).
  34. `mV50FBGh4jY` (*Google Antigravity on Your Phone Changes Everything*) under `@nerdupcommunity`, category `Antigravity` — 5 text prompts (`10:25`, `14:35`, `17:10`, `20:45`, `24:06`).
  35. `XVoaUWjGDyo` (*How to Use Google Antigravity Better Than 99% of People (Full Tutorial)*) under `@nerdupcommunity`, category `Antigravity` — 5 text prompts (`9:25`, `13:00`, `18:11`, `20:05`, `24:50`).
  36. `_FGrUBi7Zno` (*You're Not Late (Yet): Learn 98% of Gemini in Under 26 Minutes*) under `@imangadzhi` — 7 text prompts (`2:51`, `14:08`, `14:41`, `16:04`, `17:25`, `19:24`, `21:16`).
  37. `Sb5IzEUFqso` (*Google Antigravity Just Dropped 10 MASSIVE Features (Master in 9 mins)*) under `@evanburgeraisystems`, category `Antigravity` — 6 text prompts (`0:34`, `2:05`, `2:31`, `3:47`, `4:45`, `8:09`).
  38. `4rwvcOu1JxE` (*How to Build an Android App on Antigravity*) under `@googleantigravity`, category `Antigravity` — 5 text prompts (`0:44`, `1:33`, `2:35`, `3:05`, `4:08`).
  39. `nIouQrYW6RA` (*I Make Viral Documentary Videos for FREE with Google Antigravity (FREE PLUGIN)*) under `@ranasvfx`, category `Antigravity` — 9 text prompts (`2:45`, `4:22`, `4:50`, `5:02`, `5:51`, `6:27`, `6:27`, `7:22`, `7:43`).
  40. `KwJ4LEbfRgg` (*Google Antigravity is the most important AI tool to learn right now*) under `@alexfinnofficial`, category `Antigravity` — 5 text prompts (`4:37`, `5:50`, `7:55`, `9:50`, `12:11`).
  41. `Phhp1fosMuY` (*Gemini Skills: I Rebuilt Any Motion Graphic in My Own Style (FREE)*) under `@tool_drop_1` — 8 text prompts (`0:50`, `1:15`, `3:07`, `4:34`, `5:36`, `5:57`, `7:03`, `7:28`).
  42. `2NMlmd1uG1U` (*Google Antigravity Tutorial | Your Complete Beginner's Guide to Antigravity*) under `@tasiacustode`, category `Antigravity` — 4 text prompts (`3:16`, `4:21`, `9:17`, `12:07`).
  43. `onpyDXUFFyU` (*Antigravity + Google Vids = Stickman Animations on Autopilot (FREE)*) under `@promptblueprint`, category `Antigravity` — 4 text prompts (`2:57`, `4:26`, `6:47`, `7:02`).
  44. `6p85lF7SjQk` (*You’re Not Late Yet: Learn 98% of Gemini in Under 13 MINUTES*) under `@yurisouza-26` — 13 text prompts (`2:38`, `5:38`, `5:54`, `6:26`, `7:03`, `8:12`, `9:05`, `10:26`, `11:14`, `11:47`, `12:28`, `13:41`, `15:51`).
  45. `3pX3fTUD5_E` (*Gemini Skills: How to make Gemini do your work*) under `@dan-buica` — 9 text prompts (`1:43`, `3:00`, `5:16`, `7:27`, `8:41`, `10:11`, `12:42`, `14:14`, `14:30`).
  46. `QbekE6ibUWU` (*NEW Google AI Agent Creates Entire Animated Films for FREE*) under `@ailockup`, category `Antigravity` — 4 text prompts (`2:43`, `3:34`, `3:43`, `4:22`).
  47. `7gfkupeO_Zo` (*I Made VIRAL Netflix Style Documentary Using Gemini 4 NEON - FULL TUTORIAL*) under `@ailockup`, category `Antigravity` — 4 text prompts (`2:21`, `2:21`, `3:08`, `5:05`).
  48. `RtMnc5ayM_M` (*I Made Viral Voggle-Style Shorts with Google Antigravity (FREE Skill)*) under `@bigwizmedia`, category `Antigravity` — 4 text prompts (`2:43`, `2:43`, `3:37`, `4:36`).
  49. `RKx9B8KFFSU` (*How to Make AI Micro Dramas with Google Antigravity (+ FREE Gemini Neon Skill)*) under `@bigwizmedia`, category `Antigravity` — 6 text prompts (`2:48`, `2:48`, `3:47`, `7:07`, `8:05`, `9:22`).
  50. `DDD26gtj0_g` (*How I Edit Videos for FREE with Google Antigravity (Zero Limits)*) under `@ranasvfx`, category `Antigravity` — 5 text prompts (`1:59`, `2:09`, `4:03`, `4:57`, `5:38`).
  51. `zDv7WRTN8JM` (*Forget Claude Code! Make Stickman Animations for FREE with Google Antigravity*) under `@desireshoping`, category `Antigravity` — 4 text prompts (`1:53`, `1:53`, `3:12`, `4:36`).
  52. `s75BwKEG4uY` (*Google Antigravity Agents: Rules, Skills and Staying in Control*) under `@theaitoolboxchannel`, category `Antigravity` — 4 text prompts (`0:57`, `3:05`, `4:19`, `8:51`).
  53. `m4CA-MRyjUs` (*Google Antigravity + Gemini 4 Neon JUST BEAT Anthropic (PROOF)*) under `@incomestreamsurfers`, category `Antigravity` — 1 text prompt (`4:53`).
  54. `F3-Lm737esc` (*How I Make VIRAL Videos with Antigravity for Free (Like Zack D. Films, Rick's Clips)*) under `@ericsogood_`, category `Antigravity` — 6 text prompts (`1:08`, `2:31`, `3:44`, `5:25`, `5:55`, `6:45`).
  55. `R0sxeZ9f8q8` (*One Skill Turns Gemini into a History Documentary Studio*) under `@promptblueprint`, category `Antigravity` — 2 text prompts (`0:38`, `1:48`).
  56. `TTJAvNUdJkA` (*สกิลฟรี สอนใช้ Google Antigravity ทำคลิปยาว พากย์ไทย*) under `@octokloof`, category `Antigravity` — 2 text prompts (`2:08`, `3:20`).
  57. `rurpAjVEo8c` (*Google AI Studio vs. Antigravity When to use which?*) under `@aiaugmented` — 4 text prompts (`1:48`, `4:23`, `7:52`, `12:58`).
  58. `1ZXjvj6vgJI` (*Viral Animated Map Shorts for Free in Google Antigravity (Skill Included)*) under `@aiquestofficial`, category `Antigravity` — 4 text prompts (`1:35`, `2:08`, `2:30`, `3:16`).
  59. `K5s5IoJxm40` (*Google Antigravity Guide: Stop Using 4x Quota*) under `@mervinpraison`, category `Antigravity` — 4 text prompts (`0:45`, `3:28`, `4:09`, `4:47`).
  60. `kCt7WNeUy_Y` (*Google Antigravity Just Changed Everything (10 Features)*) under `@siddhcut`, category `Antigravity` — 6 text prompts (`0:30`, `1:58`, `2:23`, `3:35`, `4:35`, `7:25`).
  61. `OiV-Ap1ZmxY` (*Google Antigravity 2.0 Review: Is It Actually Worth It?*) under `@mohsindecodestech`, category `Antigravity` — 5 text prompts (`0:56`, `1:21`, `2:02`, `2:11`, `5:02`).
  62. `Xj8qsdO79SU` (*Google Antigravity Rate Limit? 5 Fixes That Saved Me 4X*) under `@suryakunju`, category `Antigravity` — 11 text prompts (`4:53`, `5:02`, `5:13`, `5:40`, `6:14`, `6:31`, `6:45`, `7:02`, `7:28`, `8:13`, `9:28`).
  63. `Ln9qra__GYs` (*I Fully Automated Video Editing with Antigravity (Full Setup)*) under `@dan-buica`, category `Antigravity` — 17 text prompts (`0:00`, `1:00`, `3:37`, `4:01`, `5:13`, `6:27`, `7:05`, `7:49`, `8:17`, `9:10`, `10:53`, `11:45`, `13:01`, `13:35`, `15:08`, `16:54`, `17:16`).
  64. `04IqH38SlOI` (*Which Antigravity surface should I use? 2.0 vs CLI vs IDE vs SDK*) under `@googleantigravity`, category `Antigravity` — 15 text prompts (`1:01`, `3:34`, `4:49`, `5:46`, `6:29`, `8:05`, `9:15`, `10:00`, `11:06`, `12:27`, `13:16`, `13:35`, `14:44`, `15:13`, `16:41`).
  65. `D_MjQdXBuHM` (*I Make Viral Nvidia Stickman Videos for FREE with Google Antigravity (FREE PLUGIN)*) under `@ranasvfx`, category `Antigravity` — 11 text prompts (`2:48`, `4:04`, `4:27`, `4:51`, `5:04`, `5:22`, `6:43`, `7:50`, `8:06`, `9:04`, `9:21`).
  66. `itbm6P33s2Y` (*Google Antigravity Complete Beginner Guide.*) under `@WebTechKnowledge`, category `Antigravity` - 3 text prompts (`5:16`, `6:48`, `7:48`).
  67. `kcMdgHQNDkM` (*Google Antigravity IDE vs Desktop App | How to Download & Which One Is Better?*) under `@WebTechKnowledge`, category `Antigravity` - 1 text prompt (`6:00`).
  68. `likqpGRmTuI` (*Antigravity Quota Limits Decoded: Check /usage (4x Rate Reversed)*) under `@ai_without_the_noise`, category `Antigravity` - 3 text prompts/commands (`0:04` `/usage`, `0:50` `agy -p "/usage"`, `8:20` `/credits`).
  69. `um3o_cEj_xA` (*Antigravity Swarm and Orchestrator: What They Do, Who Gets Them*) under `@ai_without_the_noise`, category `Antigravity` - 1 text prompt (`1:25`).
  70. `qNe8Hgr6Hf0` (*Google Antigravity Just Got a MASSIVE Upgrade (One Prompt, an Entire AI Team!)*) under `@iampauljames`, category `Antigravity` - 1 text prompt (`7:45`).
  71. `zod7LLRX3oc` (*Gemini Neon is WILD (New Claude Code Killer?)*) under `@wrightmode`, category `Antigravity` - 3 text prompts (`8:15`, `10:23`, `13:46`).
  72. `lOIiZD4iuto` (*Google Antigravity Just Became a Whole New App (20 New Features You Need to See)*) under `@vaibhavsisinty`, category `Antigravity` - 7 text prompts (`3:57`, `6:20`, `11:22`, `18:38`, `19:32`, `20:50`, `23:51`).
  73. `onXU4Y6Co5E` (*NotebookLM + Claude Skill Can BUILD ANYTHING! (Update)*) under `@successwithsam` (no category) - 2 text prompts (`12:41`, `13:55`).
  74. `FxD__xJFBZo` (*Google Antigravity Free Plan (2026): Limits + 5 Catches*) under `@getfreeaistack`, category `Antigravity` - 2 text prompts (`3:09`, `3:12`).
  75. `nLAWYf2k3UE` (*EP.1 สอนใช้ Antigravity IDE เบื้องต้น: Rules, Workflow และให้ AI สร้าง Next.js App จนจบ*) under `@thecodingkat`, category `Antigravity` - 3 text prompts (`9:33`, `15:19`, `19:17`).
  76. `7nkq4fNuWUI` (*Gemini 4 Neon Is REALLY Good (Antigravity & Gemini App Full Guide)*) under `@james-layne`, category `Antigravity` - 3 text prompts (`24:10`, `25:19`, `29:15`).
  77. `cpLNFW38DGo` (*I Tried Gemini 4 Neon: 6 Ways to Use It & Which One to Pay For*) under `@tengencyai`, category `Antigravity` - 1 text prompt (`3:10`).
  78. `bwqPhd_SCE8` (*Gemini 4 Neon vs Claude Opus: Same Viral Cartoon Test*) under `@miromotions`, category `Antigravity` - 2 text prompts (`1:01`, `6:20`).
  79. `Iyg_0vJxnSc` (*How to Make Ricks Clips Style Stickman Animated Shorts with Gemini 4 Neon*) under `@nextstepyt` (no category) - 5 text prompts (`4:21`, `4:44`, `5:30`, `6:07`, `8:36`).
  80. `w4KktYanGhg` (*I Made a Viral Stickman Video with AI for FREE (Google Antigravity)*) under `@WebTechKnowledge`, category `Antigravity` - 3 text prompts (`1:23`, `2:42`, `3:39`).
  81. `DZBTjFTSO_I` (*Google Antigravity 2.0: Setup + 3 Features Devs Are Switching For*) under `@infobuzztechh`, category `Antigravity` - 4 text prompts/commands (`5:39` `/btw`, `6:15` `/swarm`, `8:12` `/run workflow`, `9:10` `/superboard run`).
  82. `_ph4DWmSEDI` (*How To Run Agent Teams With Antigravity (Gemini Neon)*) under `@jonmacai`, category `Antigravity` - 7 text prompts (`4:25` browser/domains, `6:15` receipts, `7:33` sheets, `9:06` Free Loom, `10:56` Focus Mode extension, `11:51` tab organizer, `12:45` `/swarm` outreach).
  83. `CO81ymgLpCI` (*I Replaced Claude Opus With Gemini Neon (INSANE results)*) under `@JonMac` (no category) - 5 text prompts (`2:01` LEGO cottage, `2:23` F1 car, `2:32` voxel pagoda, `11:09` `/usage`, `11:52` `/gmail`).
  84. `OH8k069FERs` (*Google Antigravity Full Course 2026 | Antigravity 2.0 App, CLI, SDK & AI Agents*) under `@claydesk`, category `Antigravity` - 25 text prompts/commands (`32:03` welcome.py, `33:36` promo line, `40:32` read-only recon, `45:41` `/compact`, `51:34` Kestrel four-part prompt, `56:43` layered verification, `1:56:15` browser screenshot, `2:17:52` `/agy-customizations` hook, `2:28:28` `/mcp-app development`, `2:38:01` debug skill, `2:41:47` status_message, `2:42:42` `/write-intake-summary`, `2:43:19` rule vs skill, `2:55:03` `/run-workflow`, `3:00:06` `/schedule` timer, `3:00:12` `/schedule` CI poll, `3:11:13` `/swarm` lab, `3:19:59` fetch page text, `3:20:11` run script, `3:48:03` headless diagnose, `3:50:00` fix bug, `4:40:30` import setup, `4:55:37` `/plan` capstone, `4:58:27` correct + build, `5:01:06` README follow-up).
  85. `92Fcxr1XEFw` (*Learn 90% of Google Antigravity's Advanced Features in Under 25 Minutes (2026)*) under `@jamesnocode`, category `Antigravity` - 9 text prompts (`5:42` museum skeleton, `7:20` sub-agent fan-out, `9:27` copy-editor sub-agent, `10:11` run copy editor, `12:50` label-voice skill, `14:03` desk objects, `16:05` deletion hook, `16:29` hook dry run, `20:32` object-of-the-day automation).
  86. `7YHTQ7hwj40` (*Learn 90% of Google Antigravity 2 in Under 25 Minutes (2026 Update)*) under `@jamesnocode`, category `Antigravity` - 8 text prompts/commands (`6:33` `/plan` Daily 5 brief, `9:20` approve & build, `12:10` explain scoring, `15:07` `/goal` daily game, `19:16` share + 390px, `22:08` `/schedule` test/build run, `23:26` `/schedule` monthly word-list check, `23:46` `/learn` project rules).
  87. `EB4-udhgVaY` (*Google Antigravity 2.0 Tutorial for Beginners: Learn 90% Of Antigravity in Under 25 Minutes*) under `@jamesnocode`, category `Antigravity` - 10 text prompts (`13:11` stack recommendation, `14:21` run setup commands, `14:55` plan Local Favorites build, `15:46` app shell, `16:25` fix console error, `16:50` places + add place pages, `17:13` continue, `18:30` detail + collections, `19:52` Leaflet map, `20:47` debug map error).
  88. `0IPMke6hi1Y` (*Learn 90% of Google Antigravity in Under 20 Minutes (2026 Update)*) under `@jamesnocode`, category `Antigravity` - 8 text prompts/commands (`9:04` generative UI chart, `11:24` plan subscription tracker, `12:43` app shell + data foundation, `13:29` subscriptions pages, `14:11` chart seeded spend, `14:16` overview page, `15:30` `/boost` money math, `16:54` start app).

## 5. Common Commands
- Start server on port `4444`: `bundle exec rails server`
- Run full Minitest suite (40 tests, single-worker SQLite): `bundle exec rails test`
- Migrate & seed: `bundle exec rails db:migrate db:seed`
