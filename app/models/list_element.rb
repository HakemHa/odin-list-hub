class ListElement < ApplicationRecord
  belongs_to :parent, class_parent: "List"
  belongs_to :element, polymorphic: true

  validates :parent_id, presence: true
  validates :element_id, presence: true
  validates :element_type, presence: true
end
