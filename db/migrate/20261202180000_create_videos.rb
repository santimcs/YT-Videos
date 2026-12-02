class CreateVideos < ActiveRecord::Migration[6.1]
  def change
    create_table :videos do |t|
      t.references :channel, null: false, foreign_key: true
      t.references :category, null: true, foreign_key: true
      t.string   :youtube_video_id, null: false
      t.string   :title, null: false
      t.string   :url, null: false
      t.string   :thumbnail_url
      t.text     :description
      t.datetime :published_at
      t.integer  :duration_seconds
      t.integer  :view_count
      t.integer  :like_count
      t.integer  :comment_count
      t.string   :watch_status, null: false, default: 'to_watch'
      t.datetime :last_synced_at

      t.timestamps
    end

    add_index :videos, :youtube_video_id, unique: true
    add_index :videos, :watch_status
    add_index :videos, :published_at
  end
end
