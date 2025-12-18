class CreateLikes < ActiveRecord::Migration[8.0]
  def change
    create_table :likes do |t|
      t.references :user, null: false, foreign_key: true
      t.references :element_liked, polymorphic: true, null: false

      t.timestamps
    end
    add_index :likes, [ :element_liked_type, :element_liked_id ]
    add_index :likes, [ :user_id, :element_liked_type, :element_liked_id ], unique: true
  end
end
