class List < ApplicationRecord
  belongs_to :user

  after_create :add_to_root_list

  # Child of list association
  has_many :list_elements, foreign_key: :parent_id, dependent: :destroy
  has_many :childs, through: :list_elements, source: :element
  has_many :child_lists, through: :list_elements, source: :element, source_type: "List"
  has_many :child_posts, through: :list_elements, source: :element, source_type: "Post"
  has_many :child_users, through: :list_elements, source: :element, source_type: "User"

  # Likes associtaions
  has_many :likes, as: :element_liked, dependent: :destroy

  def add_element(element)
    ListElement.add_element_to_list(self, element)
  end

  def get_elements
    ListElement.where(parent: self).includes(:element).to_a.sort_by { |c| c.element.updated_at }.reverse.map(&:element)
  end

  def root?
    [ "Created Lists", "Created Posts", "Liked Elements" ].include?(self.title)
  end

  private

  def add_to_root_list
    if !self.user.created_lists.list_elements.where(element: self)
      user.created_lists.list_elements.create!(
        element: self,
        system_operation: true
      )
    end
  end
end
