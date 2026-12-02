class RemoveCategoryFromChannels < ActiveRecord::Migration[6.1]
  def change
    remove_index :channels, :category
    remove_column :channels, :category, :string
  end
end
