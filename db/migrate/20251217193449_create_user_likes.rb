class CreateUserLikes < ActiveRecord::Migration[8.0]
  def change
    create_table :user_likes do |t|
      t.references :liking, null: false, foreign_key: { to_table: :users }
      t.references :liked, null: false, foreign_key: { to_table: :users }

      t.timestamps
    end

    add_index :user_likes, [ :liking_id, :liked_id ], unique: true
  end
end
