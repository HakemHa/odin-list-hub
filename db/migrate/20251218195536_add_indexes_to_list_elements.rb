class AddIndexesToListElements < ActiveRecord::Migration[8.0]
  def change
    add_index :list_elements, [ :element_type, :element_id ]
  end
end
