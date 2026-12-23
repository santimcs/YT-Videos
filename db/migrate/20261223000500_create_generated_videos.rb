# frozen_string_literal: true

class CreateGeneratedVideos < ActiveRecord::Migration[6.1]
  def change
    create_table :generated_videos do |t|
      t.references :video, null: false, foreign_key: true
      t.string :mp4_filename, null: false
      t.string :skill_filename, null: false
      t.string :prompts_filename
      t.string :title
      t.text :notes

      t.timestamps
    end

    add_index :generated_videos, 'LOWER(mp4_filename)', unique: true, name: 'index_generated_videos_on_lower_mp4_filename'
    add_index :generated_videos, 'LOWER(skill_filename)', name: 'index_generated_videos_on_lower_skill_filename'
    add_index :generated_videos, 'LOWER(prompts_filename)', name: 'index_generated_videos_on_lower_prompts_filename'
  end
end
