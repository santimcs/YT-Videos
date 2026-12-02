class RemoveNotesFromChannels < ActiveRecord::Migration[6.1]
  def change
    remove_column :channels, :notes, :text
  end
end
