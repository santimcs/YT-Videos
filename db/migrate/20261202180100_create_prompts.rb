class CreatePrompts < ActiveRecord::Migration[6.1]
  def change
    create_table :prompts do |t|
      t.references :video, null: false, foreign_key: true
      t.integer :position, null: false, default: 1
      t.string  :prompt_type, null: false, default: 'text'
      t.string  :title, null: false
      t.text    :content
      t.string  :image_url
      t.integer :timestamp_seconds
      t.text    :notes

      t.timestamps
    end

    add_index :prompts, %i[video_id position]
    add_index :prompts, :prompt_type
  end
end
