class Like < ApplicationRecord
  belongs_to :user
  belongs_to :element_liked, polymorphic: true

  validates :user_id, presence: true
  validates :element_liked_id, presence: true
  validates :element_liked_type, presence: true

  after_create :add_to_root_list

  private

  def add_to_root_list
    self.user.liked_elements.list_elements.create!(
      element: self.element_liked,
      system_operation: true
    )
  end
end
