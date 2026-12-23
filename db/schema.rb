# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 2026_12_23_000500) do

  create_table "categories", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index "LOWER(name)", name: "index_categories_on_lower_name", unique: true
  end

  create_table "channels", force: :cascade do |t|
    t.string "handle", null: false
    t.string "name", null: false
    t.string "url", null: false
    t.string "youtube_channel_id"
    t.text "description"
    t.string "status", default: "active", null: false
    t.string "priority", default: "medium", null: false
    t.integer "subscriber_count"
    t.integer "video_count"
    t.datetime "last_synced_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index "LOWER(handle)", name: "index_channels_on_lower_handle", unique: true
    t.index ["priority"], name: "index_channels_on_priority"
    t.index ["status"], name: "index_channels_on_status"
    t.index ["youtube_channel_id"], name: "index_channels_on_youtube_channel_id", unique: true
  end

  create_table "generated_videos", force: :cascade do |t|
    t.integer "video_id", null: false
    t.string "mp4_filename", null: false
    t.string "skill_filename", null: false
    t.string "prompts_filename"
    t.string "title"
    t.text "notes"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index "LOWER(mp4_filename)", name: "index_generated_videos_on_lower_mp4_filename", unique: true
    t.index "LOWER(prompts_filename)", name: "index_generated_videos_on_lower_prompts_filename"
    t.index "LOWER(skill_filename)", name: "index_generated_videos_on_lower_skill_filename"
    t.index ["video_id"], name: "index_generated_videos_on_video_id"
  end

  create_table "prompts", force: :cascade do |t|
    t.integer "video_id", null: false
    t.integer "position", default: 1, null: false
    t.string "prompt_type", default: "text", null: false
    t.string "title", null: false
    t.text "content"
    t.string "image_url"
    t.integer "timestamp_seconds"
    t.text "notes"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["prompt_type"], name: "index_prompts_on_prompt_type"
    t.index ["video_id", "position"], name: "index_prompts_on_video_id_and_position"
    t.index ["video_id"], name: "index_prompts_on_video_id"
  end

  create_table "videos", force: :cascade do |t|
    t.integer "channel_id", null: false
    t.integer "category_id"
    t.string "youtube_video_id", null: false
    t.string "title", null: false
    t.string "url", null: false
    t.string "thumbnail_url"
    t.text "description"
    t.datetime "published_at"
    t.integer "duration_seconds"
    t.integer "view_count"
    t.integer "like_count"
    t.integer "comment_count"
    t.string "watch_status", default: "to_watch", null: false
    t.datetime "last_synced_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.integer "stars"
    t.datetime "watch_completed_at"
    t.index ["category_id"], name: "index_videos_on_category_id"
    t.index ["channel_id"], name: "index_videos_on_channel_id"
    t.index ["published_at"], name: "index_videos_on_published_at"
    t.index ["stars"], name: "index_videos_on_stars"
    t.index ["watch_completed_at"], name: "index_videos_on_watch_completed_at"
    t.index ["watch_status"], name: "index_videos_on_watch_status"
    t.index ["youtube_video_id"], name: "index_videos_on_youtube_video_id", unique: true
  end

  add_foreign_key "generated_videos", "videos"
  add_foreign_key "prompts", "videos"
  add_foreign_key "videos", "categories"
  add_foreign_key "videos", "channels"
end
