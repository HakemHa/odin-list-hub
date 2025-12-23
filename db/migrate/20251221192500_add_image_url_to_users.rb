class AddImageUrlToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :image_url, :text
  end
end
