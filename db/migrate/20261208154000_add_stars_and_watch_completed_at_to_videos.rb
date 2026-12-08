# frozen_string_literal: true

class AddStarsAndWatchCompletedAtToVideos < ActiveRecord::Migration[6.1]
  def up
    add_column :videos, :stars, :integer
    add_column :videos, :watch_completed_at, :datetime
    add_index :videos, :stars
    add_index :videos, :watch_completed_at

    execute <<~SQL
      UPDATE videos
      SET watch_completed_at = updated_at
      WHERE watch_status = 'completed' AND watch_completed_at IS NULL
    SQL
  end

  def down
    remove_index :videos, :watch_completed_at
    remove_index :videos, :stars
    remove_column :videos, :watch_completed_at
    remove_column :videos, :stars
  end
end
