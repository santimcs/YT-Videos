class CreateChannels < ActiveRecord::Migration[6.1]
  def change
    create_table :channels do |t|
      t.string   :handle, null: false
      t.string   :name, null: false
      t.string   :url, null: false
      t.string   :youtube_channel_id
      t.string   :category
      t.text     :description
      t.text     :notes
      t.string   :status, null: false, default: 'active'
      t.string   :priority, null: false, default: 'medium'
      t.integer  :subscriber_count
      t.integer  :video_count
      t.datetime :last_synced_at

      t.timestamps
    end

    add_index :channels, 'LOWER(handle)', unique: true, name: 'index_channels_on_lower_handle'
    add_index :channels, :youtube_channel_id, unique: true
    add_index :channels, :status
    add_index :channels, :priority
    add_index :channels, :category
  end
end
