class ListElement < ApplicationRecord
  belongs_to :parent, class_name: "List", dependent: :destroy
  belongs_to :element, polymorphic: true, dependent: :destroy
  belongs_to :list, -> { where(list_elements: { element_type: "List" }) },
  class_name: "List",
  foreign_key: :element_id,
  optional: true
  belongs_to :post, -> { where(list_elements: { element_type: "Post" }) },
  class_name: "Post",
  foreign_key: :element_id,
  optional: true
  belongs_to :user, -> { where(list_elements: { element_type: "User" }) },
  class_name: "User",
  foreign_key: :element_id,
  optional: true

  validates :parent_id, presence: true
  validates :element_id, presence: true
  validates :element_type, presence: true
  validate :prevent_root_addition

  attr_accessor :system_operation

  after_create_commit -> {
    broadcast_append_to [ self.parent_id, :elements ],
                        target: "#{self.parent.id}-contents",
                        partial: "users/element",
                        locals: { l: self.element }
  }

  def self.add_element_to_list(parent_list, element)
    parent_list.list_elements.build(
      element_type: element.class,
      element_id: element.id
    ).save
  end

  private

  def prevent_root_addition
    own_created_lists = (self.parent == self.parent.user.created_lists) && self.element_type == "List"
    own_created_posts = (self.parent == self.parent.user.created_posts) && self.element_type == "Post"
    if self.parent.root? && !system_operation && !own_created_lists && !own_created_posts
      errors.add(:base, "You cannot add items to a root list")
    end
  end
end
