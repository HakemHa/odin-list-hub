class AddIndexToList < ActiveRecord::Migration[8.0]
  def change
    change_table :lists do |t|
      t.index [ :user_id, :title ], unique: true
    end
  end
end
