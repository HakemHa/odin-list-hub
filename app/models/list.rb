class List < ApplicationRecord
  belongs_to :user

  # Child of list association
  has_many :list_elements, foreign_key: :parent_id, dependent: :destroy
  has_many :childs, through: :list_elements, source: :element
  has_many :child_lists, through: :list_elements, source: :element, source_type: "List"
  has_many :child_posts, through: :list_elements, source: :element, source_type: "Post"

  # Likes associtaions
  has_many :likes, as: :element_liked, dependent: :destroy
end
