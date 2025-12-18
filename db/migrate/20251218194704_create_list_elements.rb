class CreateListElements < ActiveRecord::Migration[8.0]
  def change
    create_table :list_elements do |t|
      t.references :parent, null: false, foreign_key: { to_table: :lists }
      t.references :element, polymorphic: true, null: false

      t.timestamps
    end
  end
end
